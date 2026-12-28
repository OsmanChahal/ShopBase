import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/database_provider.dart';
import 'package:crm_pos/database/local_refund_repository.dart';
import 'package:crm_pos/database/local_sale_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/refund.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/screens/receipt_screen.dart';
import 'package:crm_pos/screens/sales_history_screen.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/l10n.dart';

const rate = 89500.0;

void main() {
  late AppDatabase db;
  late LocalSaleRepository sales;
  late LocalRefundRepository refunds;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final queue = SyncQueueRepository(db);
    sales = LocalSaleRepository(db, queue);
    refunds = LocalRefundRepository(db, queue);
  });
  tearDown(() => db.close());

  Future<void> addCustomer(String id, {String? phone}) => db
      .into(db.localCustomers)
      .insert(
        LocalCustomersCompanion.insert(
          id: id,
          businessId: 'b',
          name: 'Rami',
          phone: Value(phone),
          createdAt: DateTime.now(),
        ),
      );

  /// 3 Cola at $4.50 and 1 Chips at $2 ($15.50), no inventory.
  Future<Sale> sellColaAndChips({String? customerId}) async {
    final id = await sales.createSale(
      businessId: 'b',
      totalUsd: 15.5,
      totalLbp: 15.5 * rate,
      exchangeRate: rate,
      paymentType: 'cash',
      customerId: customerId,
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
    final row = await sales.getSale(id);
    return Sale(
      id: id,
      businessId: 'b',
      customerId: customerId,
      totalUsd: 15.5,
      totalLbp: 15.5 * rate,
      exchangeRateUsed: rate,
      paymentType: 'cash',
      createdAt: row!.createdAt,
    );
  }

  Future<String> itemId(Sale sale, String name) async =>
      (await sales.getSaleItems(
        sale.id,
      )).firstWhere((i) => i.productNameSnapshot == name).id;

  Future<String> refundCola(Sale sale, {int qty = 2}) async =>
      refunds.createRefund(
        saleId: sale.id,
        lines: [
          RefundLineInput(
            saleItemId: await itemId(sale, 'Cola'),
            quantity: qty,
            restock: false,
          ),
        ],
        refundMethod: RefundMethod.cash,
        cashUsd: 5,
        cashLbp: 358000,
        reason: 'Damaged / faulty',
      );

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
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

  group('refund receipt', () {
    testWidgets('shows the items, totals, money back and reason', (
      tester,
    ) async {
      final sale = await sellColaAndChips();
      final id = await refundCola(sale);
      await pumpApp(tester, RefundReceiptScreen(sale: sale, refundId: id));

      expect(find.text('Refund Receipt'), findsOneWidget);
      expect(find.text('REFUND RECEIPT'), findsOneWidget);
      expect(find.text('Cola'), findsOneWidget);
      expect(find.text('Not restocked'), findsOneWidget);
      expect(find.text('\$9.00'), findsNWidgets(2)); // line and refund total
      expect(find.text('LBP 805,500'), findsOneWidget);
      expect(find.text('Cash: \$5.00 + LBP 358,000'), findsOneWidget);
      expect(find.text('Reason: Damaged / faulty'), findsOneWidget);
      expect(find.text('Return period overridden'), findsNothing);
      // Not just recorded: back arrow, no Done, no header.
      expect(find.text('Done'), findsNothing);
      expect(find.text('Refund recorded'), findsNothing);
      // No customer: no WhatsApp.
      expect(find.text('Share via WhatsApp'), findsNothing);
    });

    testWidgets('WhatsApp only when the customer has a phone', (tester) async {
      await addCustomer('with', phone: '+961 70 123 456');
      await addCustomer('without');
      final withPhone = await sellColaAndChips(customerId: 'with');
      final withoutPhone = await sellColaAndChips(customerId: 'without');
      final a = await refundCola(withPhone);
      final b = await refundCola(withoutPhone);

      await pumpApp(tester, RefundReceiptScreen(sale: withPhone, refundId: a));
      expect(find.text('Share via WhatsApp'), findsOneWidget);

      await pumpApp(
        tester,
        RefundReceiptScreen(sale: withoutPhone, refundId: b),
      );
      expect(find.text('Share via WhatsApp'), findsNothing);
    });

    testWidgets('a refund that is not on this phone', (tester) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, RefundReceiptScreen(sale: sale, refundId: 'nope'));
      expect(find.text('This refund is not on this phone.'), findsOneWidget);
    });
  });

  group('sale receipt', () {
    testWidgets('no refunds: no REFUNDS section', (tester) async {
      final sale = await sellColaAndChips();
      await pumpApp(tester, ReceiptScreen(sale: sale));
      expect(find.text('REFUNDS'), findsNothing);
      expect(find.text('Net total (USD)'), findsNothing);
    });

    testWidgets('lists each refund and the net total; tap opens it', (
      tester,
    ) async {
      final sale = await sellColaAndChips();
      await refundCola(sale, qty: 1);
      await refunds.createRefund(
        saleId: sale.id,
        lines: [
          RefundLineInput(saleItemId: await itemId(sale, 'Chips'), quantity: 1),
        ],
        refundMethod: RefundMethod.whish,
      );
      await pumpApp(tester, ReceiptScreen(sale: sale));

      expect(find.text('REFUNDS'), findsOneWidget);
      expect(find.text('−\$4.50'), findsOneWidget);
      expect(find.text('−\$2.00'), findsOneWidget);
      expect(find.text('1 × Cola'), findsOneWidget);
      expect(find.text('Whish: \$2.00'), findsOneWidget);
      expect(find.text('\$9.00'), findsOneWidget); // 15.50 − 6.50
      expect(find.text('LBP 805,500'), findsOneWidget);

      await tester.tap(find.text('1 × Cola'));
      await tester.pumpAndSettle();
      expect(find.byType(RefundReceiptScreen), findsOneWidget);
      expect(find.text('Reason: Damaged / faulty'), findsOneWidget);
    });
  });

  group('sales history', () {
    testWidgets('net amount, was and badge for refunded sales only', (
      tester,
    ) async {
      final untouched = await sellColaAndChips();
      final partial = await sellColaAndChips();
      final full = await sellColaAndChips();
      await refundCola(partial);
      await refunds.createRefund(
        saleId: full.id,
        lines: [
          RefundLineInput(saleItemId: await itemId(full, 'Cola'), quantity: 3),
          RefundLineInput(saleItemId: await itemId(full, 'Chips'), quantity: 1),
        ],
        refundMethod: RefundMethod.whish,
      );
      expect(untouched.id, isNotEmpty);

      await pumpApp(tester, const SalesHistoryScreen());

      expect(find.text('\$15.50'), findsOneWidget); // untouched
      expect(find.text('\$6.50'), findsOneWidget); // partial: 15.50 − 9.00
      expect(find.text('LBP 581,750'), findsOneWidget);
      expect(find.text('\$0.00'), findsOneWidget); // full
      expect(find.text('was \$15.50'), findsNWidgets(2));
      expect(find.text('Part refunded'), findsOneWidget);
      expect(find.text('Refunded'), findsOneWidget);
    });
  });
}
