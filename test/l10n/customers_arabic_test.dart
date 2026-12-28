import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/models/tag.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/crm_overview_provider.dart';
import 'package:crm_pos/providers/customer_detail_provider.dart';
import 'package:crm_pos/providers/customer_provider.dart';
import 'package:crm_pos/providers/tag_provider.dart';
import 'package:crm_pos/screens/customer_detail_screen.dart';
import 'package:crm_pos/screens/customer_form_screen.dart';
import 'package:crm_pos/screens/customer_list_screen.dart';
import 'package:crm_pos/services/crm_analytics_service.dart';
import 'package:crm_pos/services/customer_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/widgets/app_search_bar.dart';
import 'package:crm_pos/widgets/tag_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';
import '../helpers/layout_harness.dart';

const _ar = Locale('ar');
AppLocalizations get _arL => lookupAppLocalizations(_ar);
AppLocalizations get _enL => lookupAppLocalizations(const Locale('en'));

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

final _customers = [
  for (var i = 0; i < 30; i++)
    Customer(
      id: 'c$i',
      businessId: 'b1',
      name: 'Ali $i',
      phone: '+961 70 123 4$i',
      createdAt: DateTime(2026),
    ),
];

final _customer = Customer(
  id: 'c1',
  businessId: 'b1',
  name: 'Sara',
  phone: '+961 3 123 456',
  createdAt: DateTime(2026),
);

Tag _tag(int i) =>
    Tag(id: 't$i', businessId: 'b1', label: 'VIP$i', createdAt: DateTime(2026));

/// Answers the per-row "orders this month" badge without Supabase.
class _FakeCustomerService implements CustomerService {
  @override
  Future<int> getCustomerSalesThisMonth(String customerId) async => 3;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _days = [
  for (var i = 1; i <= 5; i++)
    DateValue(date: DateTime(2026, 11, i), value: 10.0 * i),
];

/// The Customers tab in Arabic, on its list or its Overview.
Future<void> _pumpCustomers(
  WidgetTester tester, {
  required bool overview,
  List<Customer>? customers,
  String query = '',
  bool emptyCharts = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        hasPermissionProvider.overrideWith((ref, key) => true),
        isOnlineProvider.overrideWith((ref) => true),
        isSyncingProvider.overrideWith((ref) => false),
        customerServiceProvider.overrideWithValue(_FakeCustomerService()),
        customerListProvider.overrideWith(
          (ref) async => customers ?? _customers,
        ),
        customerSearchQueryProvider.overrideWith((ref) => query),
        crmRevenueOverTimeProvider.overrideWith(
          (ref) async => emptyCharts ? <DateValue>[] : _days,
        ),
        crmOrdersOverTimeProvider.overrideWith(
          (ref) async => emptyCharts ? <DateValue>[] : _days,
        ),
        crmNewCustomersOverTimeProvider.overrideWith(
          (ref) async => emptyCharts ? <DateValue>[] : _days,
        ),
        crmAverageOrderValueProvider.overrideWith(
          (ref) async => emptyCharts ? 0.0 : 1.0,
        ),
        crmTopSellingProductsProvider.overrideWith(
          (ref) async => emptyCharts
              ? <ProductQuantity>[]
              : const [ProductQuantity(name: 'Cola', quantity: 7)],
        ),
      ],
      child: localizedApp(const CustomerListScreen(), locale: _ar),
    ),
  );
  await tester.pump();
  if (!overview) {
    // The screen opens on Overview: switch to the list.
    await tester.tap(
      find.descendant(
        of: find.byType(AnimatedContainer),
        matching: find.text(_arL.homeTabCustomers),
      ),
    );
  }
  await tester.pump();
  await tester.pump();
  await tester.pump(); // the per-row order badges
}

Future<void> _pumpDetail(
  WidgetTester tester, {
  List<Sale>? sales,
  FavoriteProduct? favorite = const FavoriteProduct(
    productName: 'Cola',
    totalQuantity: 12,
  ),
  int tags = 1,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        customerDetailProvider.overrideWith((ref, id) async => _customer),
        customerMonthlySalesProvider.overrideWith((ref, id) async => 3),
        customerTotalSalesProvider.overrideWith((ref, id) async => 5),
        customerFavoriteProductProvider.overrideWith(
          (ref, id) async => favorite,
        ),
        customerSalesFilteredProvider.overrideWith(
          (ref, key) async =>
              sales ??
              [
                Sale(
                  id: 's1',
                  businessId: 'b1',
                  customerId: 'c1',
                  totalUsd: 10,
                  totalLbp: 895000,
                  exchangeRateUsed: 89500,
                  paymentType: 'cash',
                  createdAt: DateTime(2026, 12, 1, 14, 30),
                ),
              ],
        ),
        customerTagsProvider.overrideWith(
          (ref, id) async => [for (var i = 0; i < tags; i++) _tag(i)],
        ),
      ],
      child: localizedApp(
        const CustomerDetailScreen(customerId: 'c1'),
        locale: _ar,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _pumpForm(WidgetTester tester, {Customer? customer}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: localizedApp(CustomerFormScreen(customer: customer), locale: _ar),
    ),
  );
  await tester.pump();
}

Future<void> _pumpTagPicker(
  WidgetTester tester, {
  required List<Tag> all,
  required List<Tag> attached,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [tagListProvider.overrideWith((ref) async => all)],
      child: localizedApp(
        Scaffold(
          body: TagPickerSheet(customerId: 'c1', currentTags: attached),
        ),
        locale: _ar,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  group('Customers list in Arabic', () {
    testWidgets('count, order badges, search hint and title', (tester) async {
      await _pumpCustomers(tester, overview: false);

      expect(find.text('30 زبونًا في المجموع'), findsOneWidget);
      expect(find.text('3 طلبات'), findsWidgets);
      expect(find.text('ابحث بالاسم أو الهاتف...'), findsOneWidget);
      expect(find.text('نظرة عامة'), findsOneWidget);
      expectNoEnglishText(tester, allowed: const ['Ali']);
    });

    testWidgets('empty list', (tester) async {
      await _pumpCustomers(tester, overview: false, customers: const []);

      expect(find.text('لا يوجد زبائن بعد'), findsOneWidget);
      expect(find.text('اضغط + لإضافة أول زبون'), findsOneWidget);
      expectNoEnglishText(tester);
    });

    testWidgets('no search match', (tester) async {
      await _pumpCustomers(
        tester,
        overview: false,
        customers: const [],
        query: 'zz',
      );

      expect(find.text('لا يوجد زبائن يطابقون "zz"'), findsOneWidget);
    });
  });

  group('Overview in Arabic', () {
    testWidgets('chart titles, period chips and the LBP average', (
      tester,
    ) async {
      setLayout(tester, size: const Size(400, 2000));
      await _pumpCustomers(tester, overview: true);

      for (final text in ['هذا الأسبوع', 'هذا الشهر', 'الشهر الماضي', 'مخصص']) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      // MetricCard shows titles upper-cased, a no-op in Arabic.
      expect(find.text('الإيرادات عبر الوقت'), findsOneWidget);
      expect(find.text('المنتجات الأكثر مبيعاً'), findsOneWidget);
      expect(find.text('متوسط قيمة الطلب'), findsOneWidget);
      expect(find.text('89,500 ل.ل.'), findsOneWidget);
      expectNoEnglishText(tester, allowed: const ['Cola']);
    });

    testWidgets('empty charts', (tester) async {
      setLayout(tester, size: const Size(400, 2000));
      await _pumpCustomers(tester, overview: true, emptyCharts: true);

      expect(find.text('لا مبيعات في هذه الفترة'), findsNWidgets(2));
      expect(find.text('لم يُبَع أي منتج في هذه الفترة'), findsOneWidget);
      expect(find.text('لا طلبات في هذه الفترة'), findsOneWidget);
      expect(find.text('لا زبائن جدد في هذه الفترة'), findsOneWidget);
      expectNoEnglishText(tester);
    });
  });

  group('Customer detail in Arabic', () {
    testWidgets('stats, favorite, history, tags and the phone', (tester) async {
      setLayout(tester, size: const Size(400, 2000));
      await _pumpDetail(tester);

      expect(find.text('الزبون'), findsOneWidget);
      expect(find.text('تعديل الملف'), findsOneWidget);
      expect(find.text('3 طلبات'), findsOneWidget);
      expect(find.text('كل الطلبات'), findsOneWidget);
      expect(find.text('5 في المجموع'), findsOneWidget);
      expect(find.text('المنتج المفضل'), findsOneWidget);
      expect(find.text('تم شراء 12 وحدة في المجموع'), findsOneWidget);
      expect(find.text('سجل الطلبات'), findsOneWidget);
      expect(find.text('كل الوقت'), findsOneWidget);
      expect(find.text('الوسوم'), findsOneWidget);
      expect(find.text('إضافة وسم'), findsOneWidget);
      expect(find.text('895,000 ل.ل.'), findsOneWidget);
      // The phone keeps its country code first.
      expectDrawnLeftToRight(tester, find.text('+961 3 123 456'));
      expectNoEnglishText(
        tester,
        allowed: const ['Sara', 'Cola', 'VIP', 'WhatsApp'],
      );
    });

    testWidgets('no orders yet', (tester) async {
      setLayout(tester, size: const Size(400, 2000));
      await _pumpDetail(tester, sales: const [], favorite: null);

      expect(find.text('لا طلبات مسجلة بعد'), findsOneWidget);
      expect(find.text('لا توجد طلبات سابقة'), findsOneWidget);
    });

    testWidgets('the tag limit', (tester) async {
      setLayout(tester, size: const Size(400, 2000));
      await _pumpDetail(tester, tags: kMaxTagsPerCustomer);

      expect(find.text('4 وسوم كحد أقصى'), findsOneWidget);
      expect(find.text('إضافة وسم'), findsNothing);
    });
  });

  group('Customer form in Arabic', () {
    testWidgets('add: title, fields and the required error', (tester) async {
      await _pumpForm(tester);

      expect(find.text('إضافة زبون'), findsNWidgets(2)); // title and button
      expect(find.text('اسم الزبون *'), findsOneWidget);
      expect(find.text('الهاتف (اختياري)'), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(find.text('هذا الحقل مطلوب'), findsOneWidget);
    });

    testWidgets('edit: title, button and the delete dialog', (tester) async {
      await _pumpForm(tester, customer: _customer);

      expect(find.text('تعديل الزبون'), findsOneWidget);
      expect(find.text('تحديث الزبون'), findsOneWidget);

      await tester.tap(find.byTooltip('حذف الزبون'));
      await tester.pumpAndSettle();
      expect(find.text('حذف الزبون'), findsWidgets);
      expect(
        find.text('حذف "Sara"؟ لا يمكن التراجع عن هذا الإجراء.'),
        findsOneWidget,
      );
      expect(find.text('إلغاء'), findsOneWidget);
      expect(find.text('حذف'), findsOneWidget);
    });
  });

  group('Tag picker in Arabic', () {
    testWidgets('no tags yet', (tester) async {
      await _pumpTagPicker(tester, all: const [], attached: const []);

      expect(find.text('إضافة وسم'), findsOneWidget);
      expect(find.text('لا وسوم بعد'), findsOneWidget);
      expect(
        find.text('أنشئ أول وسم في الأسفل، أو أدِر الوسوم من الإعدادات'),
        findsOneWidget,
      );
      expect(find.text('أو أنشئ وسماً جديداً'), findsOneWidget);
      expect(find.text('إنشاء وإضافة'), findsOneWidget);
      expectNoEnglishText(tester, allowed: const ['VIP']);
    });

    testWidgets('every tag already attached, and the empty-name error', (
      tester,
    ) async {
      final tags = [_tag(0)];
      await _pumpTagPicker(tester, all: tags, attached: tags);

      expect(find.text('كل الوسوم مضافة لهذا الزبون مسبقاً'), findsOneWidget);

      await tester.tap(find.text('إنشاء وإضافة'));
      await tester.pump();
      expect(find.text('لا يمكن ترك اسم الوسم فارغاً'), findsOneWidget);
    });
  });

  test('Arabic plurals at 1, 2, 3 and 11', () {
    expect(
      [
        for (final n in [1, 2, 3, 11]) _arL.customersTotal(n),
      ],
      [
        'زبون واحد في المجموع',
        'زبونان في المجموع',
        '3 زبائن في المجموع',
        '11 زبونًا في المجموع',
      ],
    );
    expect(
      [
        for (final n in [1, 2, 3, 11]) _arL.customersOrders(n),
      ],
      ['طلب واحد', 'طلبان', '3 طلبات', '11 طلبًا'],
    );
    expect(
      [
        for (final n in [1, 2, 3, 11]) _arL.crmOrders(n),
      ],
      ['طلب واحد', 'طلبان', '3 طلبات', '11 طلبًا'],
    );
    expect(
      [
        for (final n in [1, 2, 3, 11]) _arL.crmCustomers(n),
      ],
      ['زبون واحد', 'زبونان', '3 زبائن', '11 زبونًا'],
    );
    expect(
      [
        for (final n in [1, 2, 3, 11]) _arL.customerDetailUnitsBought(n),
      ],
      [
        'تم شراء وحدة واحدة في المجموع',
        'تم شراء وحدتين في المجموع',
        'تم شراء 3 وحدات في المجموع',
        'تم شراء 11 وحدة في المجموع',
      ],
    );
  });

  test('English wording is unchanged', () {
    expect(_enL.customersTotal(30), '30 total customers');
    expect(_enL.customersTotal(1), '1 total customer');
    expect(_enL.customersOrders(1), '1 order');
    expect(_enL.customersOrders(4), '4 orders');
    expect(_enL.crmOrders(1), '1 orders'); // as before: no singular here
    expect(_enL.crmCustomers(1), '1 customer');
    expect(_enL.customerDetailUnitsBought(12), '12 units bought in total');
    expect(_enL.customerDetailMaxTags(4), 'Max 4 tags');
    expect(_enL.customersNoMatch('zz'), 'No customers match "zz"');
  });

  testWidgets('The search bar hint defaults to the app language', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    for (final (locale, hint) in [
      (const Locale('en'), 'Search...'),
      (_ar, 'بحث...'),
    ]) {
      await tester.pumpWidget(
        localizedApp(
          Scaffold(
            body: AppSearchBar(controller: controller, onChanged: (_) {}),
          ),
          locale: locale,
        ),
      );
      expect(find.text(hint), findsOneWidget);
    }
  });
}
