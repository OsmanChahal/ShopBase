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
import 'package:crm_pos/screens/receipt_screen.dart';
import 'package:crm_pos/screens/refund_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/l10n.dart';

const rate = 89500.0;

final business = Business(
  id: 'b',
  ownerId: 'owner',
  name: 'Shop',
  currencyRate: rate,
  createdAt: DateTime(2026),
);
final member = BusinessMember(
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

  Future<void> addProduct(String id, {int? returnDays}) async {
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
    await db
        .into(db.localInventoryStock)
        .insert(
          LocalInventoryStockCompanion.insert(
            productId: id,
            inventoryId: 'inv1',
            quantity: const Value(10),
            sellPriceUsd: 5,
            costPriceUsd: 3,
          ),
        );
  }

  Future<int> stockOf(String productId) async => (await (db.select(
    db.localInventoryStock,
  )..where((t) => t.productId.equals(productId))).getSingle()).quantity;

  /// 3 Cola at $4.50 and 1 Chips at $2, in inventory inv1.
  Future<Sale> sellColaAndChips({
    String paymentType = 'cash',
    int? colaDays,
  }) async {
    await addProduct('cola', returnDays: colaDays);
    await addProduct('chips');
    final id = await sales.createSale(
      businessId: 'b',
      totalUsd: 15.5,
      totalLbp: 15.5 * rate,
      exchangeRate: rate,
      paymentType: paymentType,
      inventoryId: 'inv1',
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
      stockDeltas: [
        {'productId': 'cola', 'delta': -3},
        {'productId': 'chips', 'delta': -1},
      ],
    );
    return Sale(
      id: id,
      businessId: 'b',
      totalUsd: 15.5,
      totalLbp: 15.5 * rate,
      exchangeRateUsed: rate,
      paymentType: paymentType,
      createdAt: now,
    );
  }

  Future<String> itemId(Sale sale, String name) async =>
      (await sales.getSaleItems(
        sale.id,
      )).firstWhere((i) => i.productNameSnapshot == name).id;

  Future<void> pumpApp(
    WidgetTester tester,
    Widget home, {
    bool canRefund = true,
    bool isAdmin = false,
  }) async {
    // Tall enough that taps never land under the bottom bar; small screens
    // are covered by refund_layout_test.dart.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          currentBusinessProvider.overrideWithValue(business),
          currentMemberProvider.overrideWithValue(member),
          hasPermissionProvider.overrideWith((ref, key) => canRefund),
          isAdminProvider.overrideWithValue(isAdmin),
          refundClockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAdd(WidgetTester tester, String id, {int times = 1}) async {
    for (var i = 0; i < times; i++) {
      final button = find.byKey(Key('refund-add-$id'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text);
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  FilledButton filled(WidgetTester tester, String label) => tester.widget(
    find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((w) => w is FilledButton),
    ),
  );

  group('receipt button', () {
    testWidgets('shown for a past sale with the permission', (tester) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, ReceiptScreen(sale: sale));
      expect(find.text('Refund / Return'), findsOneWidget);
    });

    testWidgets('hidden without the permission', (tester) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, ReceiptScreen(sale: sale), canRefund: false);
      expect(find.text('Refund / Return'), findsNothing);
    });

    testWidgets('hidden right after checkout', (tester) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, ReceiptScreen(sale: sale, isFromCheckout: true));
      expect(find.text('Refund / Return'), findsNothing);
    });

    testWidgets('hidden for a sale not on this phone', (tester) async {
      final sale = Sale(
        id: 'remote',
        businessId: 'b',
        totalUsd: 1,
        totalLbp: rate,
        exchangeRateUsed: rate,
        paymentType: 'cash',
        createdAt: now,
      );
      await pumpApp(tester, ReceiptScreen(sale: sale));
      expect(find.text('Refund / Return'), findsNothing);
    });

    testWidgets('hidden once everything is refunded', (tester) async {
      final sale = await sellColaAndChips();
      await refunds.createRefund(
        saleId: sale.id,
        lines: [
          RefundLineInput(saleItemId: await itemId(sale, 'Cola'), quantity: 3),
          RefundLineInput(saleItemId: await itemId(sale, 'Chips'), quantity: 1),
        ],
        refundMethod: RefundMethod.whish,
      );
      await pumpApp(tester, ReceiptScreen(sale: sale));
      expect(find.text('Refund / Return'), findsNothing);
    });
  });

  group('refund screen', () {
    testWidgets('a sale not on this phone shows a message', (tester) async {
      final sale = Sale(
        id: 'remote',
        businessId: 'b',
        totalUsd: 1,
        totalLbp: rate,
        exchangeRateUsed: rate,
        paymentType: 'cash',
        createdAt: now,
      );
      await pumpApp(tester, RefundScreen(sale: sale));
      expect(
        find.text(
          "This sale isn't on this phone yet. Try again after it syncs.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('a fully refunded sale shows a message', (tester) async {
      final sale = await sellColaAndChips();
      await refunds.createRefund(
        saleId: sale.id,
        lines: [
          RefundLineInput(saleItemId: await itemId(sale, 'Cola'), quantity: 3),
          RefundLineInput(saleItemId: await itemId(sale, 'Chips'), quantity: 1),
        ],
        refundMethod: RefundMethod.whish,
      );
      await pumpApp(tester, RefundScreen(sale: sale));
      expect(
        find.text('Everything on this sale has been refunded.'),
        findsOneWidget,
      );
    });

    testWidgets('quantity stops at what is left; Review needs a unit', (
      tester,
    ) async {
      final sale = await sellColaAndChips();
      final cola = await itemId(sale, 'Cola');
      await refunds.createRefund(
        saleId: sale.id,
        lines: [RefundLineInput(saleItemId: cola, quantity: 1)],
        refundMethod: RefundMethod.whish,
      );
      await pumpApp(tester, RefundScreen(sale: sale));

      expect(find.text('1 already returned'), findsOneWidget);
      expect(filled(tester, 'Review refund').onPressed, isNull);

      await tapAdd(tester, cola, times: 3);
      expect(find.text('2 / 2'), findsOneWidget);
      expect(find.text('\$9.00'), findsWidgets);
      expect(filled(tester, 'Review refund').onPressed, isNotNull);
    });

    testWidgets('staff cannot return past the period and see no override', (
      tester,
    ) async {
      final sale = await sellColaAndChips();
      now = now.add(const Duration(days: 20));
      await pumpApp(tester, RefundScreen(sale: sale));

      expect(
        find.text(
          'Some items are past their return period. Ask the owner to '
          'override.',
        ),
        findsOneWidget,
      );
      expect(find.text('Override'), findsNothing);
      final add = tester.widget<IconButton>(
        find.byKey(Key('refund-add-${await itemId(sale, 'Cola')}')),
      );
      expect(add.onPressed, isNull);
    });

    testWidgets('a credit sale shows the warning', (tester) async {
      final sale = await sellColaAndChips(paymentType: 'credit');
      await pumpApp(tester, RefundScreen(sale: sale));
      expect(
        find.text(
          'This sale was on credit. Only give money back if the customer '
          'already paid.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('LBP shows the exact amount at the sale rate', (tester) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, RefundScreen(sale: sale));
      await tapAdd(tester, await itemId(sale, 'Cola'), times: 3);
      await tapText(tester, 'LBP');
      // $13.50 × 89,500
      expect(
        find.text('Give LBP 1,208,250 (at 89,500 LBP/USD)'),
        findsOneWidget,
      );
    });

    testWidgets('mixed: too much USD shows an error and blocks Review', (
      tester,
    ) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, RefundScreen(sale: sale));
      await tapAdd(tester, await itemId(sale, 'Chips'));
      await tapText(tester, 'Mixed');
      expect(filled(tester, 'Review refund').onPressed, isNull);

      await tester.enterText(find.byKey(const Key('refund-mixed-usd')), '3');
      await tester.pump();
      expect(find.text('More than the refund total'), findsOneWidget);
      expect(filled(tester, 'Review refund').onPressed, isNull);

      await tester.enterText(find.byKey(const Key('refund-mixed-usd')), '1');
      await tester.pump();
      expect(find.text('More than the refund total'), findsNothing);
      expect(find.text('+ LBP 89,500 (at 89,500 LBP/USD)'), findsOneWidget);
      expect(filled(tester, 'Review refund').onPressed, isNotNull);
    });

    testWidgets('full flow: mixed cash, reason, not restocked', (tester) async {
      final sale = await sellColaAndChips();
      final cola = await itemId(sale, 'Cola');
      await pumpApp(tester, ReceiptScreen(sale: sale));
      await tapText(tester, 'Refund / Return');

      await tapAdd(tester, cola, times: 2);
      final restock = find.byKey(Key('refund-restock-$cola'));
      await tester.ensureVisible(restock);
      await tester.tap(restock);
      await tester.pump();
      await tapText(tester, 'Damaged / faulty');
      await tapText(tester, 'Mixed');
      await tester.enterText(find.byKey(const Key('refund-mixed-usd')), '5');
      await tester.pump();
      await tapText(tester, 'Review refund');

      expect(find.text('2 × Cola'), findsOneWidget);
      expect(find.text('Not restocked'), findsOneWidget);
      expect(find.text('Cash: \$5.00 + LBP 358,000'), findsOneWidget);
      expect(find.text('Damaged / faulty'), findsWidgets);
      await tapText(tester, 'Confirm refund');

      // The refund screen is replaced by the refund receipt.
      expect(find.byType(RefundScreen), findsNothing);
      expect(find.byType(RefundReceiptScreen), findsOneWidget);
      expect(find.text('Refund recorded'), findsOneWidget);

      // Done goes back to the sale receipt, which now lists the refund.
      await tapText(tester, 'Done');
      expect(find.byType(RefundReceiptScreen), findsNothing);
      expect(find.byType(ReceiptScreen), findsOneWidget);
      expect(find.text('REFUNDS'), findsOneWidget);
      expect(find.text('−\$9.00'), findsOneWidget);
      expect(find.text('\$6.50'), findsOneWidget); // net total

      final refund = (await refunds.getRefundsForSale(sale.id)).single;
      expect(refund.refundMethod, 'cash');
      expect(refund.totalUsd, 9.0);
      expect(refund.cashUsd, 5.0);
      expect(refund.cashLbp, 358000);
      expect(refund.reason, 'Damaged / faulty');
      expect(refund.returnPeriodOverridden, isFalse);
      expect(refund.createdBy, 'u1');
      final item = (await refunds.getRefundItems(refund.id)).single;
      expect(item.quantity, 2);
      expect(item.restocked, isFalse);
      expect(await stockOf('cola'), 7); // 10 − 3 sold, nothing back
    });

    testWidgets('Whish records no cash and restocks', (tester) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, RefundScreen(sale: sale));
      await tapAdd(tester, await itemId(sale, 'Chips'));
      await tapText(tester, 'Whish');
      expect(
        find.text('Send \$2.00 by Whish. The app only records it.'),
        findsOneWidget,
      );
      await tapText(tester, 'Review refund');
      expect(find.text('Whish: \$2.00'), findsOneWidget);
      await tapText(tester, 'Confirm refund');

      final refund = (await refunds.getRefundsForSale(sale.id)).single;
      expect(refund.refundMethod, 'whish');
      expect(refund.cashUsd, 0);
      expect(refund.cashLbp, 0);
      expect(refund.reason, isNull);
      expect(await stockOf('chips'), 10);
    });

    testWidgets('other reason uses the typed text', (tester) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, RefundScreen(sale: sale));
      await tapAdd(tester, await itemId(sale, 'Chips'));
      await tapText(tester, 'Other');
      await tester.enterText(
        find.byKey(const Key('refund-other-reason')),
        'Gift return',
      );
      await tapText(tester, 'Review refund');
      await tapText(tester, 'Confirm refund');
      final refund = (await refunds.getRefundsForSale(sale.id)).single;
      expect(refund.reason, 'Gift return');
    });

    testWidgets('the owner can override a past-period return', (tester) async {
      final sale = await sellColaAndChips(colaDays: 0);
      final cola = await itemId(sale, 'Cola');
      await pumpApp(tester, RefundScreen(sale: sale), isAdmin: true);

      expect(find.text('Not returnable'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.byKey(Key('refund-add-$cola')))
            .onPressed,
        isNull,
      );
      await tapText(tester, 'Override');
      expect(find.text('Allow return after the period?'), findsOneWidget);
      await tapText(tester, 'Allow');

      await tapAdd(tester, cola);
      await tapText(tester, 'Review refund');
      expect(find.text('Return period overridden'), findsOneWidget);
      await tapText(tester, 'Confirm refund');

      final refund = (await refunds.getRefundsForSale(sale.id)).single;
      expect(refund.returnPeriodOverridden, isTrue);
    });

    testWidgets('override is not recorded when only in-period items return', (
      tester,
    ) async {
      final sale = await sellColaAndChips(colaDays: 0);
      await pumpApp(tester, RefundScreen(sale: sale), isAdmin: true);
      await tapText(tester, 'Override');
      await tapText(tester, 'Allow');
      await tapAdd(tester, await itemId(sale, 'Chips'));
      await tapText(tester, 'Review refund');
      expect(find.text('Return period overridden'), findsNothing);
      await tapText(tester, 'Confirm refund');

      final refund = (await refunds.getRefundsForSale(sale.id)).single;
      expect(refund.returnPeriodOverridden, isFalse);
    });
  });
}
