import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/models/tag.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/dashboard_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/providers/session_provider.dart';
import 'package:crm_pos/providers/tag_provider.dart';
import 'package:crm_pos/screens/dashboard_screen.dart';
import 'package:crm_pos/screens/home_screen.dart';
import 'package:crm_pos/screens/settings/business_profile_screen.dart';
import 'package:crm_pos/screens/settings/exchange_rate_form.dart';
import 'package:crm_pos/screens/settings/lbp_rounding_picker.dart';
import 'package:crm_pos/screens/settings/manage_tags_screen.dart';
import 'package:crm_pos/services/dashboard_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/brand_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';

Business _business({DateTime? rateUpdatedAt}) => Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  businessType: 'Cafe',
  currencyRate: 89500,
  currencyRateUpdatedAt: rateUpdatedAt,
  createdAt: DateTime(2026),
);

final _tags = [
  Tag(
    id: 't1',
    businessId: 'b1',
    label: 'VIP',
    source: 'manual',
    createdAt: DateTime(2026),
  ),
];

/// The first download is done (or fails with [error]).
class _Session implements SessionActions {
  _Session([this.error]);

  final String? error;

  @override
  Future<bool> pullInitialDataIfNeeded(String businessId) async {
    if (error != null) throw Exception(error);
    return false;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

/// Sync that never starts.
class _IdleOrchestrator extends SyncOrchestrator {
  _IdleOrchestrator(super.ref);

  @override
  Future<void> initialize() async {}
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  String language = 'ar',
  Business? business,
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(business ?? _business()),
        isOnlineProvider.overrideWith((ref) => true),
        ...overrides,
      ],
      child: localizedApp(screen, locale: Locale(language)),
    ),
  );
  await tester.pump();
  await tester.pump();
}

List<Override> _dashboard({
  TodaySnapshot today = const TodaySnapshot(totalUsd: 100, count: 3),
  BestSellerSnapshot? bestSeller = const BestSellerSnapshot(
    productName: 'Espresso',
    totalQuantity: 5,
  ),
  bool failing = false,
}) {
  Future<T> load<T>(T value) =>
      failing ? Future.error(Exception('boom')) : Future.value(value);
  return [
    hasPermissionProvider.overrideWith((ref, key) => true),
    todaySnapshotProvider.overrideWith((ref) => load(today)),
    monthRevenueProvider.overrideWith((ref) async => 500),
    recurringExpensesProvider.overrideWith((ref) async => 100),
    oneOffExpensesProvider.overrideWith((ref) async => 50),
    bestSellerProvider.overrideWith((ref) => load(bestSeller)),
    productListProvider.overrideWith((ref) => load(<Product>[])),
    inventorySnapshotProvider.overrideWithValue((
      totalValue: 1234.5,
      lowStockCount: 2,
    )),
    selectedDateRangeProvider.overrideWith(
      (ref) => DateTimeRange(
        start: DateTime(2026, 12, 1),
        end: DateTime(2026, 12, 9),
      ),
    ),
    rangeSnapshotProvider.overrideWith(
      (ref) => load(
        const RangeSnapshot(
          revenueUsd: 400,
          salesCount: 4,
          expensesUsd: 50,
          sales: [],
          refundedUsd: 9,
          refundCount: 1,
        ),
      ),
    ),
  ];
}

/// The `−` of the refunded amount is drawn left of its last digit, also
/// inside an Arabic sentence.
void _expectMinusInFront(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  final text = paragraph.text.toPlainText();
  Rect box(int i) => paragraph
      .getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1))
      .first
      .toRect();
  final minus = text.indexOf('−');
  final lastDigit = text.lastIndexOf(RegExp(r'\d'));
  expect(box(minus).left, lessThan(box(lastDigit).left), reason: text);
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('in Arabic, with no English left', () {
    testWidgets('Dashboard with data', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, const DashboardScreen(), overrides: _dashboard());

      expect(find.text('لوحة التحكم'), findsOneWidget);
      expect(find.text('8,950,000 ل.ل.'), findsOneWidget);
      // The product name in the test data is the only Latin text.
      expectNoEnglishText(tester, allowed: ['Espresso']);
    });

    testWidgets('Dashboard when loading fails, no best seller yet', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        const DashboardScreen(),
        overrides: _dashboard(failing: true),
      );

      expect(find.text('تعذّر تحميل بيانات اليوم'), findsOneWidget);
      expect(find.text('تعذّر تحميل المخزون'), findsOneWidget);
      expectNoEnglishText(tester);
    });

    testWidgets('Dashboard with no sales this month', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        const DashboardScreen(),
        overrides: _dashboard(bestSeller: null),
      );

      expect(find.text('لا مبيعات مسجّلة هذا الشهر بعد'), findsOneWidget);
      expectNoEnglishText(tester);
    });

    testWidgets('business profile', (tester) async {
      await _pump(tester, const BusinessProfileScreen());
      expect(find.text('ملف المتجر'), findsOneWidget);
      expect(find.text('مقهى'), findsOneWidget);
      // The shop's own name, typed by the owner, is in the name field.
      expectNoEnglishText(tester, allowed: ['Acme']);
    });

    testWidgets('exchange rate', (tester) async {
      await _pump(
        tester,
        const Scaffold(body: SingleChildScrollView(child: ExchangeRateForm())),
      );
      expect(find.text('سعر الصرف (ليرة لكل دولار)'), findsOneWidget);
      expect(find.text('آخر تحديث: لم يُحدَّث بعد'), findsOneWidget);
      expect(find.text('ل.ل. '), findsOneWidget);
      expect(find.text('= 1 دولار'), findsOneWidget);
      expectNoEnglishText(tester);
    });

    testWidgets('change rounding', (tester) async {
      await _pump(
        tester,
        const Scaffold(body: SingleChildScrollView(child: LbpRoundingPicker())),
      );
      expect(find.text('تقريب الباقي (بالليرة)'), findsOneWidget);
      expect(find.text('بدون'), findsOneWidget);
      expectNoEnglishText(tester);
    });

    testWidgets('Manage tags, with tags', (tester) async {
      await _pump(
        tester,
        const ManageTagsScreen(),
        overrides: [tagListProvider.overrideWith((ref) async => _tags)],
      );
      expect(find.text('إدارة الوسوم'), findsOneWidget);
      expect(find.text('إضافة'), findsOneWidget);
      expectNoEnglishText(tester, allowed: ['VIP']);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(
        find.text('حذف "VIP"؟ ستتم إزالته من كل الزبائن الذين يحملونه.'),
        findsOneWidget,
      );
      expectNoEnglishText(tester, allowed: ['VIP']);
    });

    testWidgets('Manage tags, empty', (tester) async {
      await _pump(
        tester,
        const ManageTagsScreen(),
        overrides: [tagListProvider.overrideWith((ref) async => <Tag>[])],
      );
      expect(find.text('لا وسوم بعد — أضف أول وسم'), findsOneWidget);
      expectNoEnglishText(tester);
    });

    final home = [
      sessionActionsProvider.overrideWith((ref) => _Session()),
      syncOrchestratorProvider.overrideWith((ref) => _IdleOrchestrator(ref)),
      isSyncingProvider.overrideWith((ref) => false),
      hasPermissionProvider.overrideWith((ref, key) => false),
      isAdminProvider.overrideWithValue(false),
    ];

    testWidgets('Home with no permissions', (tester) async {
      await _pump(tester, const HomeScreen(), overrides: home);
      // The startup loader stays up for its minimum time first.
      await tester.pump(brandLoaderMinimumShow);
      await tester.pump();
      expect(find.text('لا توجد صلاحيات'), findsOneWidget);
      expectNoEnglishText(tester, allowed: ['Acme']);
    });

    testWidgets('Home when the first download fails', (tester) async {
      await _pump(
        tester,
        const HomeScreen(),
        overrides: [
          ...home,
          sessionActionsProvider.overrideWith((ref) => _Session('boom')),
        ],
      );
      expect(find.text('تعذّر تجهيز البيانات على الهاتف'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      // The server's own error message stays as it came (subtask 8).
      expectNoEnglishText(tester, allowed: ['boom']);
    });
  });

  group("today's sales sentence", () {
    for (final (count, arabic, english) in [
      (0, 'لا مبيعات اليوم', '0 sales completed today'),
      (1, 'عملية بيع واحدة اليوم', '1 sale completed today'),
      (2, 'عمليتا بيع اليوم', '2 sales completed today'),
      (11, '11 عملية بيع اليوم', '11 sales completed today'),
    ]) {
      test('$count sales', () {
        expect(ar.dashboardSalesToday(count), arabic);
        expect(en.dashboardSalesToday(count), english);
      });
    }

    testWidgets('with refunds, the amount keeps its minus in front', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        const DashboardScreen(),
        overrides: _dashboard(
          today: const TodaySnapshot(
            totalUsd: 100,
            count: 2,
            refundedUsd: 9,
            refundCount: 1,
          ),
        ),
      );

      final sentence = find.textContaining('عمليتا بيع اليوم · استرجاع واحد');
      expect(sentence, findsOneWidget);
      _expectMinusInFront(tester, sentence);
    });

    testWidgets('English is unchanged', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(
        tester,
        const DashboardScreen(),
        language: 'en',
        overrides: _dashboard(
          today: const TodaySnapshot(
            totalUsd: 100,
            count: 2,
            refundedUsd: 9,
            refundCount: 1,
          ),
        ),
      );

      expect(
        find.text('2 sales completed today · 1 refund −\$9.00'),
        findsOneWidget,
      );
      expect(find.text('LBP 8,144,500'), findsOneWidget);
    });
  });

  group('exchange rate "last updated"', () {
    for (final (ago, arabic, english) in [
      (const Duration(minutes: 5), 'قبل 5 دقائق', '5 min ago'),
      (const Duration(hours: 1, minutes: 5), 'قبل ساعة', '1 hour ago'),
      (const Duration(hours: 3, minutes: 5), 'قبل 3 ساعات', '3 hours ago'),
      (const Duration(days: 2, hours: 1), 'قبل يومين', '2 days ago'),
    ]) {
      testWidgets(english, (tester) async {
        final business = _business(rateUpdatedAt: DateTime.now().subtract(ago));
        for (final (language, words) in [('ar', arabic), ('en', english)]) {
          await _pump(
            tester,
            const Scaffold(
              body: SingleChildScrollView(child: ExchangeRateForm()),
            ),
            language: language,
            business: business,
          );
          expect(find.textContaining(words), findsOneWidget, reason: language);
        }
      });
    }
  });

  test('rounding labels', () {
    expect(lbpRoundingLabel(ar, 1), 'بدون');
    expect(lbpRoundingLabel(en, 1), 'None');
    expect(lbpRoundingLabel(ar, 5000), '5,000');
  });
}
