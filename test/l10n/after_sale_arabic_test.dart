import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/database_provider.dart';
import 'package:crm_pos/database/local_refund_repository.dart';
import 'package:crm_pos/database/local_sale_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/business_member.dart';
import 'package:crm_pos/models/refund.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/refund_provider.dart';
import 'package:crm_pos/providers/sale_provider.dart';
import 'package:crm_pos/screens/receipt_screen.dart';
import 'package:crm_pos/screens/refund/refund_review_sheet.dart';
import 'package:crm_pos/screens/refund_screen.dart';
import 'package:crm_pos/screens/sales_history_screen.dart';
import 'package:crm_pos/utils/refund_money.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';

const _rate = 89500.0;

/// Names typed by the shop, and Whish (a payment app), which stay as they
/// are in every language.
const _data = ['Shop', 'Cola', 'Chips', 'Whish'];

final _business = Business(
  id: 'b',
  ownerId: 'owner',
  name: 'Shop',
  currencyRate: _rate,
  createdAt: DateTime(2026),
);

final _member = BusinessMember(
  id: 'm1',
  businessId: 'b',
  userId: 'u1',
  role: 'staff',
  permissions: const {'process_refunds': true},
  status: 'active',
);

void main() {
  late AppDatabase db;
  late LocalSaleRepository sales;
  late LocalRefundRepository refunds;
  late DateTime now;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final queue = SyncQueueRepository(db);
    sales = LocalSaleRepository(db, queue);
    refunds = LocalRefundRepository(db, queue);
    now = DateTime.now();
  });
  tearDown(() => db.close());

  Future<void> addProduct(String id, int returnDays) async {
    await db
        .into(db.localProducts)
        .insert(
          LocalProductsCompanion.insert(
            id: id,
            businessId: 'b',
            name: id,
            costPriceUsd: 3,
            sellPriceUsd: 5,
            quantity: 10,
            returnDays: Value(returnDays),
          ),
        );
  }

  /// 3 Cola (1-day return period) and 1 Chips (30 days) for $15.50,
  /// made on 5 March 2026 at 2:07 PM as far as the receipt shows.
  Future<Sale> sell({String paymentType = 'cash'}) async {
    await addProduct('cola', 1);
    await addProduct('chips', 30);
    final id = await sales.createSale(
      businessId: 'b',
      totalUsd: 15.5,
      totalLbp: 15.5 * _rate,
      exchangeRate: _rate,
      paymentType: paymentType,
      items: [
        {
          'productId': 'cola',
          'productName': 'Cola',
          'quantity': 3,
          'unitPriceUsd': 4.5,
          'subtotalUsd': 13.5,
        },
        {
          'productId': 'chips',
          'productName': 'Chips',
          'quantity': 1,
          'unitPriceUsd': 2.0,
          'subtotalUsd': 2.0,
        },
      ],
      stockDeltas: const [],
    );
    return Sale(
      id: id,
      businessId: 'b',
      totalUsd: 15.5,
      totalLbp: 15.5 * _rate,
      exchangeRateUsed: _rate,
      paymentType: paymentType,
      createdAt: DateTime(2026, 3, 5, 14, 7),
      items: [
        for (final i in await sales.getSaleItems(id))
          SaleItem(
            id: i.id,
            saleId: id,
            productId: i.productId,
            productNameSnapshot: i.productNameSnapshot,
            quantity: i.quantity,
            unitPriceUsd: i.unitPriceUsd,
            subtotalUsd: i.subtotalUsd,
          ),
      ],
    );
  }

  Future<String> itemId(Sale sale, String name) async =>
      (await sales.getSaleItems(
        sale.id,
      )).firstWhere((i) => i.productNameSnapshot == name).id;

  Future<String> refundChips(Sale sale) async => refunds.createRefund(
    saleId: sale.id,
    lines: [
      RefundLineInput(saleItemId: await itemId(sale, 'Chips'), quantity: 1),
    ],
    refundMethod: RefundMethod.cash,
    cashUsd: 0,
    cashLbp: 179000,
    reason: 'Changed mind',
  );

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    String language = 'ar',
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          currentBusinessProvider.overrideWithValue(_business),
          currentMemberProvider.overrideWithValue(_member),
          hasPermissionProvider.overrideWith((ref, key) => true),
          isAdminProvider.overrideWithValue(false),
          refundClockProvider.overrideWithValue(() => now),
          ...overrides,
        ],
        child: localizedApp(home, locale: Locale(language)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('receipt in Arabic', () {
    testWidgets('right after checkout', (tester) async {
      final sale = await sell();
      await pump(tester, ReceiptScreen(sale: sale, isFromCheckout: true));

      expect(find.text('تمّ البيع'), findsOneWidget);
      expect(find.text('إيصال بيع'), findsOneWidget);
      expect(find.text('5 مارس 2026 الساعة 2:07 م'), findsOneWidget);
      expect(find.text('1,387,250 ل.ل.'), findsOneWidget);
      expect(find.text('نقداً'), findsOneWidget);
      expect(find.text('بيع جديد'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('from history, with a refund', (tester) async {
      final sale = await sell();
      await refundChips(sale);
      await pump(tester, ReceiptScreen(sale: sale));

      expect(find.text('المرتجعات'), findsOneWidget);
      expect(find.textContaining('مرتجع · '), findsOneWidget);
      expect(find.text('نقداً: 179,000 ل.ل.'), findsOneWidget);
      expect(find.text('الصافي (دولار)'), findsOneWidget);
      expect(find.text('إرجاع / استرداد'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });
  });

  group('sales history in Arabic', () {
    final sale = Sale(
      id: 's1',
      businessId: 'b',
      totalUsd: 15.5,
      totalLbp: 15.5 * _rate,
      exchangeRateUsed: _rate,
      paymentType: 'credit',
      createdAt: DateTime(2026, 12, 31, 23, 59),
    );

    testWidgets('a part-refunded sale', (tester) async {
      await pump(
        tester,
        const SalesHistoryScreen(),
        overrides: [
          salesListProvider.overrideWith((ref) async => [sale]),
          refundSummariesProvider.overrideWith(
            (ref) async => {
              's1': const SaleRefundSummary(refundedUsd: 2, full: false),
            },
          ),
        ],
      );

      expect(find.text('سجل المبيعات'), findsOneWidget);
      expect(find.text('ديسمبر'), findsOneWidget);
      expect(find.text('11:59 م'), findsOneWidget);
      expect(find.text('دين'), findsOneWidget);
      expect(find.text('مسترد جزئياً'), findsOneWidget);
      expect(find.text(r'كان $15.50'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('empty', (tester) async {
      await pump(
        tester,
        const SalesHistoryScreen(),
        overrides: [salesListProvider.overrideWith((ref) async => [])],
      );
      expect(find.text('لا مبيعات بعد'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('failing to load', (tester) async {
      await pump(
        tester,
        const SalesHistoryScreen(),
        overrides: [
          salesListProvider.overrideWith(
            (ref) => Future<List<Sale>>.error(Exception('boom')),
          ),
        ],
      );
      expect(find.text('تعذّر تحميل سجل المبيعات'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      // The error's own detail is shown under the title as it came.
      expectNoEnglishText(tester, allowed: [..._data, 'boom']);
    });
  });

  testWidgets('refund in Arabic: warnings, reason chip saved in English, '
      'review and refund receipt', (tester) async {
    final sale = await sell(paymentType: 'credit');
    // Three days later: Cola's period is over, Chips' is not.
    now = now.add(const Duration(days: 3));
    await pump(tester, RefundScreen(sale: sale));

    expect(find.text('إرجاع / استرداد'), findsOneWidget);
    expect(find.textContaining('هذا البيع بالدين'), findsOneWidget);
    expect(find.textContaining('اطلب من صاحب المتجر'), findsOneWidget);
    expect(find.textContaining('الإرجاع حتى'), findsOneWidget);
    expect(find.textContaining('انتهت مدة الإرجاع'), findsOneWidget);
    for (final reason in [
      'غيّر رأيه',
      'تالف / معطّل',
      'صنف خاطئ',
      'منتهي الصلاحية',
      'أخرى',
    ]) {
      expect(find.text(reason), findsOneWidget);
    }
    expectNoEnglishText(tester, allowed: _data);

    final chips = await itemId(sale, 'Chips');
    await tap(tester, find.byKey(Key('refund-add-$chips')));
    await tap(tester, find.text('غيّر رأيه'));
    await tap(tester, find.text('ليرة'));
    await tap(tester, find.text('مراجعة الاسترداد').last);

    expect(find.text('1 × Chips'), findsOneWidget);
    expect(find.text('نقداً: 179,000 ل.ل.'), findsOneWidget);
    expect(find.text('غيّر رأيه'), findsWidgets);
    expectNoEnglishText(tester, allowed: _data);
    await tap(tester, find.text('تأكيد الاسترداد'));

    // The refund receipt replaces the refund screen.
    expect(find.text('تم تسجيل الاسترداد'), findsWidgets);
    expect(find.text('إيصال استرداد'), findsOneWidget);
    expect(find.text('السبب: غيّر رأيه'), findsOneWidget);
    expect(find.text('عن بيع 5 مارس 2026'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);

    // Saved in English, whatever the language.
    final refund = (await refunds.getRefundsForSale(sale.id)).single;
    expect(refund.reason, 'Changed mind');
  });

  testWidgets('review sheet in Arabic with a mixed cash refund', (
    tester,
  ) async {
    final draft = RefundDraft(
      saleId: 's',
      lines: const [],
      display: const [
        (name: 'Cola', quantity: 2, subtotalUsd: 9, restock: false),
      ],
      totalUsd: 9,
      method: RefundMethod.cash,
      cash: cashSplit(
        totalUsd: 9,
        rate: _rate,
        currency: CashCurrency.mixed,
        mixedUsd: 5,
      ),
      reason: 'Damaged / faulty',
      overridden: true,
    );
    await pump(tester, Scaffold(body: RefundReviewSheet(draft: draft)));

    expect(find.text('لم يُعَد إلى المخزون'), findsOneWidget);
    expect(find.text(r'نقداً: $5.00 + 358,000 ل.ل.'), findsOneWidget);
    expect(find.text('تالف / معطّل'), findsOneWidget);
    expect(find.text('تم تجاوز مدة الإرجاع باستثناء'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);
  });

  testWidgets('English stays word for word', (tester) async {
    final sale = await sell();
    await refundChips(sale);
    await pump(tester, ReceiptScreen(sale: sale), language: 'en');

    expect(find.text('SALE RECEIPT'), findsOneWidget);
    expect(find.text('5 Mar 2026 at 2:07 PM'), findsOneWidget);
    expect(find.text('REFUNDS'), findsOneWidget);
    expect(find.text('Cash: LBP 179,000'), findsOneWidget);
  });
}
