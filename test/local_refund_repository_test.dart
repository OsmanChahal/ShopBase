import 'dart:convert';

import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/local_refund_repository.dart';
import 'package:crm_pos/database/local_sale_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/models/refund.dart';
import 'package:drift/drift.dart' show TableInfo, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const rate = 89500.0;

void main() {
  late AppDatabase db;
  late SyncQueueRepository queue;
  late LocalSaleRepository sales;
  late LocalRefundRepository refunds;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    queue = SyncQueueRepository(db);
    sales = LocalSaleRepository(db, queue);
    refunds = LocalRefundRepository(db, queue);
  });
  tearDown(() => db.close());

  Future<void> addStock(String productId, int qty, {double cost = 3}) => db
      .into(db.localInventoryStock)
      .insert(
        LocalInventoryStockCompanion.insert(
          productId: productId,
          inventoryId: 'inv1',
          quantity: Value(qty),
          sellPriceUsd: 5,
          costPriceUsd: cost,
        ),
      );

  Future<void> addProduct(String id, int qty) => db
      .into(db.localProducts)
      .insert(
        LocalProductsCompanion.insert(
          id: id,
          businessId: 'b',
          name: id,
          costPriceUsd: 3,
          sellPriceUsd: 5,
          quantity: qty,
        ),
      );

  Future<int> stockOf(String productId) async => (await (db.select(
    db.localInventoryStock,
  )..where((t) => t.productId.equals(productId))).getSingle()).quantity;

  /// A sale of 3 Cola sold at a discounted $4.50 and 1 Chips at $2.
  Future<String> sellColaAndChips({String? inventoryId = 'inv1'}) async {
    return sales.createSale(
      businessId: 'b',
      totalUsd: 15.5,
      totalLbp: 15.5 * rate,
      exchangeRate: rate,
      paymentType: 'card',
      inventoryId: inventoryId,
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
  }

  Future<Map<String, LocalSaleItem>> itemsByName(String saleId) async => {
    for (final i in await sales.getSaleItems(saleId)) i.productNameSnapshot: i,
  };

  Future<List<Map<String, dynamic>>> refundPayloads() async {
    final rows = await (db.select(
      db.syncQueueEntries,
    )..where((t) => t.operationType.equals('sale_refund'))).get();
    return [
      for (final r in rows) jsonDecode(r.payloadJson) as Map<String, dynamic>,
    ];
  }

  Future<int> count(TableInfo table) async =>
      (await db.select(table).get()).length;

  group('with a sale from an inventory', () {
    late String saleId;
    late Map<String, LocalSaleItem> items;

    setUp(() async {
      await addStock('cola', 10);
      await addStock('chips', 10, cost: 1);
      saleId = await sellColaAndChips();
      items = await itemsByName(saleId);
    });

    test(
      'a full refund saves the refund, its items and one queue entry',
      () async {
        final id = await refunds.createRefund(
          saleId: saleId,
          lines: [
            RefundLineInput(saleItemId: items['Cola']!.id, quantity: 3),
            RefundLineInput(saleItemId: items['Chips']!.id, quantity: 1),
          ],
          refundMethod: RefundMethod.cash,
          cashUsd: 15.5,
          reason: 'Damaged',
          createdBy: 'u1',
        );

        final refund = (await refunds.getRefundsForSale(saleId)).single;
        expect(refund.id, id);
        expect(refund.businessId, 'b');
        expect(refund.inventoryId, 'inv1');
        expect(refund.totalUsd, 15.5);
        expect(refund.refundMethod, 'cash');
        expect(refund.cashUsd, 15.5);
        expect(refund.reason, 'Damaged');
        expect(refund.createdBy, 'u1');
        expect(refund.returnPeriodOverridden, isFalse);
        expect(await refunds.getRefundItems(id), hasLength(2));

        final payload = (await refundPayloads()).single;
        expect(payload['refund'], {
          'id': id,
          'business_id': 'b',
          'sale_id': saleId,
          'inventory_id': 'inv1',
          'total_usd': 15.5,
          'exchange_rate_used': rate,
          'refund_method': 'cash',
          'cash_usd': 15.5,
          'cash_lbp': 0.0,
          'reason': 'Damaged',
          'return_period_overridden': false,
          'created_at': isA<String>(),
        });
        // Drift keeps whole seconds; the payload has the exact time.
        final sentAt = DateTime.parse(
          payload['refund']['created_at'] as String,
        );
        expect(sentAt.difference(refund.createdAt).inSeconds, 0);
        final cola = (payload['items'] as List).firstWhere(
          (i) => i['product_name_snapshot'] == 'Cola',
        );
        expect(cola, {
          'id': isA<String>(),
          'refund_id': id,
          'sale_item_id': items['Cola']!.id,
          'product_id': 'cola',
          'product_name_snapshot': 'Cola',
          'quantity': 3,
          'unit_price_usd': 4.5,
          'subtotal_usd': 13.5,
          'cost_price_usd_snapshot': 3.0,
          'restocked': true,
        });
        final deltas = payload['stock_deltas'] as List;
        expect(deltas, hasLength(2));
        expect(deltas.first, {
          'product_id': 'cola',
          'inventory_id': 'inv1',
          'delta': 3,
          'operation_id': isA<String>(),
          'reason': 'refund',
        });
      },
    );

    test(
      'amounts come from the sale: discounted price and sale rate',
      () async {
        final id = await refunds.createRefund(
          saleId: saleId,
          lines: [RefundLineInput(saleItemId: items['Cola']!.id, quantity: 2)],
          refundMethod: RefundMethod.whish,
        );
        final refund = (await refunds.getRefundsForSale(saleId)).single;
        final item = (await refunds.getRefundItems(id)).single;
        expect(item.unitPriceUsd, 4.5); // discounted, not the $5 list price
        expect(item.subtotalUsd, 9.0);
        expect(item.costPriceUsdSnapshot, 3.0);
        expect(refund.totalUsd, 9.0);
        expect(refund.exchangeRateUsed, rate);
      },
    );

    test('restocked lines go back into the sale\'s inventory', () async {
      expect(await stockOf('cola'), 7);
      await refunds.createRefund(
        saleId: saleId,
        lines: [RefundLineInput(saleItemId: items['Cola']!.id, quantity: 2)],
        refundMethod: RefundMethod.cash,
      );
      expect(await stockOf('cola'), 9);
    });

    test(
      'a line not restocked leaves stock alone and sends no delta',
      () async {
        final id = await refunds.createRefund(
          saleId: saleId,
          lines: [
            RefundLineInput(
              saleItemId: items['Cola']!.id,
              quantity: 1,
              restock: false,
            ),
          ],
          refundMethod: RefundMethod.cash,
        );
        expect(await stockOf('cola'), 7);
        expect((await refunds.getRefundItems(id)).single.restocked, isFalse);
        expect((await refundPayloads()).single['stock_deltas'], isEmpty);
      },
    );

    test('partial refunds add up, and no more than was sold', () async {
      final colaId = items['Cola']!.id;
      await refunds.createRefund(
        saleId: saleId,
        lines: [RefundLineInput(saleItemId: colaId, quantity: 1)],
        refundMethod: RefundMethod.cash,
      );
      expect(await refunds.refundedQuantities(saleId), {colaId: 1});

      await refunds.createRefund(
        saleId: saleId,
        lines: [RefundLineInput(saleItemId: colaId, quantity: 2)],
        refundMethod: RefundMethod.cash,
      );
      expect(await refunds.refundedQuantities(saleId), {colaId: 3});

      await expectLater(
        refunds.createRefund(
          saleId: saleId,
          lines: [RefundLineInput(saleItemId: colaId, quantity: 1)],
          refundMethod: RefundMethod.cash,
        ),
        throwsA(isA<RefundException>()),
      );
      expect(await count(db.localSaleRefunds), 2);
      expect(await stockOf('cola'), 10);
      expect(await refundPayloads(), hasLength(2));
    });

    test('mixed cash keeps the USD and LBP amounts as given', () async {
      await refunds.createRefund(
        saleId: saleId,
        lines: [RefundLineInput(saleItemId: items['Cola']!.id, quantity: 3)],
        refundMethod: RefundMethod.cash,
        cashUsd: 10,
        cashLbp: 313250,
      );
      final refund = (await refunds.getRefundsForSale(saleId)).single;
      expect(refund.cashUsd, 10);
      expect(refund.cashLbp, 313250);
    });

    test('an owner override is recorded', () async {
      await refunds.createRefund(
        saleId: saleId,
        lines: [RefundLineInput(saleItemId: items['Chips']!.id, quantity: 1)],
        refundMethod: RefundMethod.cash,
        returnPeriodOverridden: true,
      );
      final refund = (await refunds.getRefundsForSale(saleId)).single;
      expect(refund.returnPeriodOverridden, isTrue);
    });

    group('invalid requests write nothing', () {
      Future<void> expectRejected(
        Future<String> Function() call, {
        int colaStock = 7,
      }) async {
        await expectLater(call(), throwsA(isA<RefundException>()));
        expect(await count(db.localSaleRefunds), 0);
        expect(await count(db.localSaleRefundItems), 0);
        expect(await refundPayloads(), isEmpty);
        expect(await stockOf('cola'), colaStock);
      }

      RefundLineInput cola([int qty = 1]) =>
          RefundLineInput(saleItemId: items['Cola']!.id, quantity: qty);

      test('unknown sale', () async {
        await expectRejected(
          () => refunds.createRefund(
            saleId: 'nope',
            lines: [cola()],
            refundMethod: RefundMethod.cash,
          ),
        );
      });

      test('no lines', () async {
        await expectRejected(
          () => refunds.createRefund(
            saleId: saleId,
            lines: const [],
            refundMethod: RefundMethod.cash,
          ),
        );
      });

      test('quantity 0', () async {
        await expectRejected(
          () => refunds.createRefund(
            saleId: saleId,
            lines: [cola(0)],
            refundMethod: RefundMethod.cash,
          ),
        );
      });

      test('more than was sold', () async {
        await expectRejected(
          () => refunds.createRefund(
            saleId: saleId,
            lines: [cola(4)],
            refundMethod: RefundMethod.cash,
          ),
        );
      });

      test('the same item twice', () async {
        await expectRejected(
          () => refunds.createRefund(
            saleId: saleId,
            lines: [cola(), cola()],
            refundMethod: RefundMethod.cash,
          ),
        );
      });

      test('an item from another sale', () async {
        final other = await sellColaAndChips(); // cola stock 7 -> 4
        final otherCola = (await itemsByName(other))['Cola']!.id;
        await expectRejected(
          () => refunds.createRefund(
            saleId: saleId,
            lines: [RefundLineInput(saleItemId: otherCola, quantity: 1)],
            refundMethod: RefundMethod.cash,
          ),
          colaStock: 4,
        );
      });

      test('an unknown method', () async {
        await expectRejected(
          () => refunds.createRefund(
            saleId: saleId,
            lines: [cola()],
            refundMethod: 'card',
          ),
        );
      });

      test('Whish with cash amounts', () async {
        await expectRejected(
          () => refunds.createRefund(
            saleId: saleId,
            lines: [cola()],
            refundMethod: RefundMethod.whish,
            cashUsd: 4.5,
          ),
        );
      });

      test('negative cash', () async {
        await expectRejected(
          () => refunds.createRefund(
            saleId: saleId,
            lines: [cola()],
            refundMethod: RefundMethod.cash,
            cashLbp: -1,
          ),
        );
      });
    });
  });

  test('deleteRefund removes only that refund and its items', () async {
    await addStock('cola', 10);
    await addStock('chips', 10);
    final saleId = await sellColaAndChips();
    final items = await itemsByName(saleId);
    final first = await refunds.createRefund(
      saleId: saleId,
      lines: [RefundLineInput(saleItemId: items['Cola']!.id, quantity: 1)],
      refundMethod: RefundMethod.cash,
    );
    final second = await refunds.createRefund(
      saleId: saleId,
      lines: [RefundLineInput(saleItemId: items['Chips']!.id, quantity: 1)],
      refundMethod: RefundMethod.whish,
    );

    await refunds.deleteRefund(first);

    expect((await refunds.getRefundsForSale(saleId)).map((r) => r.id), [
      second,
    ]);
    expect(await refunds.getRefundItems(first), isEmpty);
    expect(await refunds.getRefundItems(second), hasLength(1));
  });

  test('a sale without an inventory restocks the product quantity', () async {
    await addProduct('cola', 10);
    await addProduct('chips', 10);
    final saleId = await sellColaAndChips(inventoryId: null);
    final items = await itemsByName(saleId);

    await refunds.createRefund(
      saleId: saleId,
      lines: [RefundLineInput(saleItemId: items['Cola']!.id, quantity: 3)],
      refundMethod: RefundMethod.cash,
    );

    final cola = await (db.select(
      db.localProducts,
    )..where((t) => t.id.equals('cola'))).getSingle();
    expect(cola.quantity, 10);
    final delta =
        ((await refundPayloads()).single['stock_deltas'] as List).single;
    expect(delta.containsKey('inventory_id'), isFalse);
    expect(delta['reason'], 'refund');
  });

  group('refundSummaries', () {
    setUp(() async {
      await addProduct('cola', 10);
      await addProduct('chips', 10);
    });

    test('no refunds gives an empty map', () async {
      await sellColaAndChips(inventoryId: null);
      expect(await refunds.refundSummaries('b'), isEmpty);
    });

    test('a partial refund: USD refunded, not full', () async {
      final saleId = await sellColaAndChips(inventoryId: null);
      final items = await itemsByName(saleId);
      await refunds.createRefund(
        saleId: saleId,
        lines: [RefundLineInput(saleItemId: items['Cola']!.id, quantity: 2)],
        refundMethod: RefundMethod.cash,
      );

      final summaries = await refunds.refundSummaries('b');
      expect(summaries.keys, [saleId]);
      expect(summaries[saleId]!.refundedUsd, 9.0);
      expect(summaries[saleId]!.full, isFalse);
    });

    test('two refunds that return everything add up and are full', () async {
      final saleId = await sellColaAndChips(inventoryId: null);
      final items = await itemsByName(saleId);
      await refunds.createRefund(
        saleId: saleId,
        lines: [RefundLineInput(saleItemId: items['Cola']!.id, quantity: 3)],
        refundMethod: RefundMethod.cash,
      );
      await refunds.createRefund(
        saleId: saleId,
        lines: [RefundLineInput(saleItemId: items['Chips']!.id, quantity: 1)],
        refundMethod: RefundMethod.whish,
      );

      final summary = (await refunds.refundSummaries('b'))[saleId]!;
      expect(summary.refundedUsd, 15.5);
      expect(summary.full, isTrue);
    });

    test('only sales with refunds, only for the business', () async {
      final refunded = await sellColaAndChips(inventoryId: null);
      await sellColaAndChips(inventoryId: null); // never refunded
      final items = await itemsByName(refunded);
      await refunds.createRefund(
        saleId: refunded,
        lines: [RefundLineInput(saleItemId: items['Chips']!.id, quantity: 1)],
        refundMethod: RefundMethod.whish,
      );
      await db
          .into(db.localSaleRefunds)
          .insert(
            LocalSaleRefundsCompanion.insert(
              id: 'other-refund',
              businessId: 'other',
              saleId: 'other-sale',
              totalUsd: 1,
              exchangeRateUsed: rate,
              refundMethod: 'cash',
              createdAt: DateTime.now(),
            ),
          );

      final summaries = await refunds.refundSummaries('b');
      expect(summaries.keys, [refunded]);
      expect(summaries[refunded]!.refundedUsd, 2.0);
      expect(await refunds.refundSummaries('nobody'), isEmpty);
    });
  });
}
