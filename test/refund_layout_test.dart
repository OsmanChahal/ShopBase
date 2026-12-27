import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/database_provider.dart';
import 'package:crm_pos/database/local_refund_repository.dart';
import 'package:crm_pos/database/local_sale_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/refund.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/refund_provider.dart';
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

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

const rate = 89500.0;
const longName = 'Extra large family pack of sparkling orange soda, 24 cans';

void main() {
  late AppDatabase db;
  late DateTime now;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    now = DateTime.now();
  });
  tearDown(() => db.close());

  List<Override> overrides() => [
    appDatabaseProvider.overrideWithValue(db),
    currentBusinessProvider.overrideWithValue(
      Business(
        id: 'b',
        ownerId: 'o',
        name: 'Shop',
        currencyRate: rate,
        createdAt: DateTime(2026),
      ),
    ),
    currentMemberProvider.overrideWithValue(null),
    hasPermissionProvider.overrideWith((ref, key) => true),
    isAdminProvider.overrideWithValue(true),
    refundClockProvider.overrideWithValue(() => now),
  ];

  /// A credit sale of a long-named product (past its period) and a short one
  /// (within it), with one unit already returned. The customer has a phone.
  Future<Sale> seed({String paymentType = 'credit'}) async {
    await db
        .into(db.localCustomers)
        .insert(
          LocalCustomersCompanion.insert(
            id: 'c1',
            businessId: 'b',
            name: 'Rami',
            phone: const Value('+961 70 123 456'),
            createdAt: DateTime.now(),
          ),
        );
    for (final (id, days) in [('long', 0), ('chips', null)]) {
      await db
          .into(db.localProducts)
          .insert(
            LocalProductsCompanion.insert(
              id: id,
              businessId: 'b',
              name: id,
              costPriceUsd: 1,
              sellPriceUsd: 2,
              quantity: 10,
              returnDays: Value(days),
            ),
          );
    }
    final queue = SyncQueueRepository(db);
    final sales = LocalSaleRepository(db, queue);
    final id = await sales.createSale(
      businessId: 'b',
      totalUsd: 123456.78,
      totalLbp: 123456.78 * rate,
      exchangeRate: rate,
      paymentType: paymentType,
      customerId: 'c1',
      items: [
        {
          'productId': 'long',
          'productName': longName,
          'quantity': 999,
          'unitPriceUsd': 123.45,
          'subtotalUsd': 123326.55,
        },
        {
          'productId': 'chips',
          'productName': 'Chips',
          'quantity': 3,
          'unitPriceUsd': 2.0,
          'subtotalUsd': 6.0,
        },
      ],
      stockDeltas: const [],
    );
    final chips = (await sales.getSaleItems(
      id,
    )).firstWhere((i) => i.productNameSnapshot == 'Chips');
    await LocalRefundRepository(db, queue).createRefund(
      saleId: id,
      lines: [RefundLineInput(saleItemId: chips.id, quantity: 1)],
      refundMethod: RefundMethod.whish,
    );
    return Sale(
      id: id,
      businessId: 'b',
      customerId: 'c1',
      totalUsd: 123456.78,
      totalLbp: 123456.78 * rate,
      exchangeRateUsed: rate,
      paymentType: paymentType,
      createdAt: now,
    );
  }

  testWidgets('refund screen: banners, items selected, mixed cash, Other', (
    tester,
  ) async {
    final sale = await seed();
    Future<void> pump() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(),
          child: MaterialApp(
            localizationsDelegates: l10nDelegates,
            supportedLocales: l10nLocales,
            home: RefundScreen(sale: sale),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Fill the screen once on a large view, then check every size.
    setLayout(tester, size: const Size(800, 2400));
    await pump();
    await tester.tap(find.text('Override'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    for (final key
        in find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key as ValueKey<String>).value.startsWith('refund-add-'),
            )
            .evaluate()
            .map((e) => e.widget.key!)
            .toList()) {
      await tester.tap(find.byKey(key));
      await tester.pump();
    }
    await tester.tap(find.text('Other'));
    await tester.pump();
    await tester.tap(find.text('Mixed'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('refund-mixed-usd')), '99999');
    await tester.pump();

    await expectNoOverflow(tester, pump);
  });

  testWidgets('review sheet with long lines', (tester) async {
    final draft = RefundDraft(
      saleId: 's',
      lines: const [],
      display: [
        for (var i = 0; i < 6; i++)
          (
            name: longName,
            quantity: 999,
            subtotalUsd: 123326.55,
            restock: i.isEven,
          ),
      ],
      totalUsd: 739959.30,
      method: RefundMethod.cash,
      cash: cashSplit(
        totalUsd: 739959.30,
        rate: rate,
        currency: CashCurrency.mixed,
        mixedUsd: 1000,
      ),
      reason: 'Damaged / faulty',
      overridden: true,
    );
    await expectNoOverflow(tester, () async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(),
          child: MaterialApp(
            localizationsDelegates: l10nDelegates,
            supportedLocales: l10nLocales,
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: RefundReviewSheet(draft: draft),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });
  });

  /// A big mixed-cash refund of the long-named item, overridden, with a long
  /// reason and not restocked. Returns its id.
  Future<String> bigRefund(Sale sale) async {
    final queue = SyncQueueRepository(db);
    final item = (await LocalSaleRepository(db, queue).getSaleItems(
      sale.id,
    )).firstWhere((i) => i.productNameSnapshot == longName);
    return LocalRefundRepository(db, queue).createRefund(
      saleId: sale.id,
      lines: [
        RefundLineInput(saleItemId: item.id, quantity: 998, restock: false),
      ],
      refundMethod: RefundMethod.cash,
      cashUsd: 100000,
      cashLbp: 2075100000,
      reason: 'The customer said the cans were dented and leaking in the box',
      returnPeriodOverridden: true,
    );
  }

  Future<void> pumpHome(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp(
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('refund receipt just recorded, with WhatsApp', (tester) async {
    final sale = await seed();
    final id = await bigRefund(sale);
    await expectNoOverflow(
      tester,
      () => pumpHome(
        tester,
        RefundReceiptScreen(sale: sale, refundId: id, justRecorded: true),
      ),
    );
    expect(find.text(l10nOf(tester).whatsappShare), findsOneWidget);
  });

  testWidgets('sale receipt with refunds', (tester) async {
    final sale = await seed();
    await bigRefund(sale);
    await expectNoOverflow(
      tester,
      () => pumpHome(tester, ReceiptScreen(sale: sale)),
    );
    expect(find.text(l10nOf(tester).receiptRefundsHeader), findsOneWidget);
  });

  testWidgets('sales history with refunded rows', (tester) async {
    // Cash: a Credit row already overflows at 320 px and 2x text without
    // refunds (existing issue, reported separately).
    final sale = await seed(paymentType: 'cash');
    await bigRefund(sale);
    await expectNoOverflow(
      tester,
      () => pumpHome(tester, const SalesHistoryScreen()),
    );
    expect(find.text(l10nOf(tester).salesHistoryPartRefunded), findsOneWidget);
  });
}
