import 'dart:convert';

import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/database_provider.dart';
import 'package:crm_pos/models/cart_item.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/sale_provider.dart';
import 'package:crm_pos/utils/cash_payment.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const rate = 89500.0;

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        // No inventories: checkout uses the legacy product-level stock.
        currentInventoryIdProvider.overrideWith((ref) async => null),
      ],
    );
    await db
        .into(db.localProducts)
        .insert(
          LocalProductsCompanion.insert(
            id: 'p1',
            businessId: 'b',
            name: 'Shirt',
            costPriceUsd: 5,
            sellPriceUsd: 13.5,
            quantity: 10,
          ),
        );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  const cart = [
    CartItem(
      productId: 'p1',
      productName: 'Shirt',
      unitPriceUsd: 13.5,
      costPriceUsd: 5,
      quantity: 1,
      availableStock: 10,
    ),
  ];

  Future<void> checkout(String paymentType, [CheckoutPayment? payment]) =>
      container
          .read(saleActionsProvider)
          .checkout(
            cartItems: cart,
            exchangeRate: rate,
            paymentType: paymentType,
            businessId: 'b',
            payment: payment,
          );

  Future<LocalSale> savedSale() => db.select(db.localSales).getSingle();

  Future<Map<String, dynamic>> queuedSale() async {
    final entry = await db.select(db.syncQueueEntries).getSingle();
    final payload = jsonDecode(entry.payloadJson) as Map<String, dynamic>;
    return payload['sale'] as Map<String, dynamic>;
  }

  test('no payment: the fields stay null, as before', () async {
    await checkout('cash');
    final s = await savedSale();
    expect(s.cardUsd, isNull);
    expect(s.cashReceivedUsd, isNull);
    expect(s.changeLbp, isNull);
  });

  test('cash with an amount received: received and change saved', () async {
    await checkout(
      'cash',
      const CheckoutPayment(
        tender: CashTender(usd: 20),
        changeMode: ChangeMode.lbp,
        lbpStep: 5000,
      ),
    );
    final s = await savedSale();
    expect(s.cardUsd, 0);
    expect(s.cashReceivedUsd, 20);
    expect(s.cashReceivedLbp, 0);
    expect(s.changeUsd, 0);
    expect(s.changeLbp, 580000);

    final sent = await queuedSale();
    expect(sent['cash_received_usd'], 20);
    expect(sent['change_lbp'], 580000);
  });

  test('cash, Exact in LBP', () async {
    await checkout('cash', const CheckoutPayment(exactInLbp: true));
    final s = await savedSale();
    expect(s.cashReceivedUsd, 0);
    expect(s.cashReceivedLbp, 1208250);
    expect(s.changeLbp, 0);
  });

  test('card: card part is the total, no cash fields', () async {
    await checkout('card', const CheckoutPayment());
    final s = await savedSale();
    expect(s.cardUsd, 13.5);
    expect(s.cashReceivedUsd, isNull);
    expect(s.cashReceivedLbp, isNull);
    expect(s.changeUsd, isNull);
    expect(s.changeLbp, isNull);
  });

  test('split: card part plus cash change', () async {
    await checkout(
      'split',
      const CheckoutPayment(
        cardUsd: 10,
        tender: CashTender(usd: 5),
        changeMode: ChangeMode.usd,
      ),
    );
    final s = await savedSale();
    expect(s.paymentType, 'split');
    expect(s.cardUsd, 10);
    expect(s.cashReceivedUsd, 5);
    expect(s.changeUsd, 1.5);
    expect(s.changeLbp, 0);
  });

  test('short cash throws and saves nothing', () async {
    await expectLater(
      checkout('cash', const CheckoutPayment(tender: CashTender(usd: 10))),
      throwsA(
        isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('short by \$3.50'),
        ),
      ),
    );
    expect(await db.select(db.localSales).get(), isEmpty);
    expect(await db.select(db.syncQueueEntries).get(), isEmpty);
    final product = await db.select(db.localProducts).getSingle();
    expect(product.quantity, 10);
  });

  test('invalid split card part throws and saves nothing', () async {
    await expectLater(
      checkout('split', const CheckoutPayment(cardUsd: 13.5)),
      throwsA(
        isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('Must be less than the total'),
        ),
      ),
    );
    expect(await db.select(db.localSales).get(), isEmpty);
    expect(await db.select(db.syncQueueEntries).get(), isEmpty);
  });
}
