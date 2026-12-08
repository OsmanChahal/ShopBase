import 'dart:convert';
import 'dart:io';

import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/local_refund_repository.dart';
import 'package:crm_pos/database/local_sale_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/models/refund.dart';
import 'package:crm_pos/sync/sync_engine.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A stand-in Supabase server. GET returns the rows set in [tables] (filters
/// are ignored) or `[]`; writes succeed with no body; RPCs can be scripted in
/// [rpcs]. Every request is recorded in [requests].
class FakeSupabase {
  final tables = <String, List<Map<String, dynamic>>>{};
  final rpcs = <String, http.Response Function(Map<String, dynamic> body)>{};
  final requests = <http.Request>[];
  Object? throwOnRpc; // e.g. a SocketException: the phone is offline

  late final SupabaseClient client = SupabaseClient(
    'http://fake.supabase.local',
    'test-key',
    httpClient: MockClient((request) async {
      final response = await _answer(request);
      // postgrest reads the request back from the response.
      return http.Response(
        response.body,
        response.statusCode,
        headers: response.headers,
        request: request,
      );
    }),
  );

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final path = request.url.pathSegments;
    final isRpc = path.length >= 4 && path[2] == 'rpc';
    if (isRpc) {
      if (throwOnRpc != null) throw throwOnRpc!;
      final name = path[3];
      final handler = rpcs[name];
      if (handler != null) {
        return handler(
          request.body.isEmpty
              ? {}
              : jsonDecode(request.body) as Map<String, dynamic>,
        );
      }
      return http.Response('', 204);
    }
    if (request.method == 'GET') {
      return http.Response(
        jsonEncode(tables[path.last] ?? const []),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    return http.Response('', 204);
  }

  List<http.Request> rpcCalls(String name) => requests
      .where((r) => r.url.path.endsWith('/rpc/$name'))
      .toList(growable: false);

  static http.Response postgresError(String code, String message) =>
      http.Response(
        jsonEncode({
          'code': code,
          'message': message,
          'details': null,
          'hint': null,
        }),
        400,
        headers: {'content-type': 'application/json'},
      );
}

void main() {
  late AppDatabase db;
  late SyncQueueRepository queue;
  late LocalRefundRepository refunds;
  late FakeSupabase server;
  late SyncEngine engine;
  late String saleId;
  late String colaItemId;

  Future<int> colaStock() async => (await (db.select(
    db.localInventoryStock,
  )..where((t) => t.productId.equals('cola'))).getSingle()).quantity;

  Future<List<SyncQueueEntry>> refundEntries() => (db.select(
    db.syncQueueEntries,
  )..where((t) => t.operationType.equals('sale_refund'))).get();

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    queue = SyncQueueRepository(db);
    refunds = LocalRefundRepository(db, queue);
    server = FakeSupabase();
    engine = SyncEngine(queue, server.client, db);

    await db
        .into(db.localInventories)
        .insert(
          LocalInventoriesCompanion.insert(
            id: 'inv1',
            businessId: 'b',
            name: 'Main',
            createdAt: DateTime.utc(2026),
          ),
        );
    await db
        .into(db.localInventoryStock)
        .insert(
          LocalInventoryStockCompanion.insert(
            productId: 'cola',
            inventoryId: 'inv1',
            quantity: const Value(10),
            sellPriceUsd: 5,
            costPriceUsd: 3,
          ),
        );
    saleId = await LocalSaleRepository(db, queue).createSale(
      businessId: 'b',
      totalUsd: 15,
      totalLbp: 15 * 89500,
      exchangeRate: 89500,
      paymentType: 'cash',
      inventoryId: 'inv1',
      items: [
        {
          'productId': 'cola',
          'productName': 'Cola',
          'quantity': 3,
          'unitPriceUsd': 5.0,
          'subtotalUsd': 15.0,
        },
      ],
      stockDeltas: [
        {'productId': 'cola', 'delta': -3},
      ],
    );
    colaItemId = (await db.select(db.localSaleItems).getSingle()).id;

    // First sync: pushes the sale and records a pull time.
    await engine.sync('b');
    server.requests.clear();
  });
  tearDown(() => db.close());

  Future<String> refundTwoColas() => refunds.createRefund(
    saleId: saleId,
    lines: [RefundLineInput(saleItemId: colaItemId, quantity: 2)],
    refundMethod: RefundMethod.cash,
    cashUsd: 10,
  );

  group('push', () {
    test('sends the refund to create_sale_refund once', () async {
      final id = await refundTwoColas();
      final payload =
          jsonDecode((await refundEntries()).single.payloadJson)
              as Map<String, dynamic>;

      await engine.sync('b');

      final calls = server.rpcCalls('create_sale_refund');
      expect(calls, hasLength(1));
      expect(jsonDecode(calls.single.body), {
        'p_refund': payload['refund'],
        'p_items': payload['items'],
      });
      expect((await refundEntries()).single.status, 'synced');
      expect((await refunds.getRefundsForSale(saleId)).single.id, id);
      // Stock goes back through create_sale_refund, never adjust_stock.
      expect(server.rpcCalls('adjust_stock'), isEmpty);
    });

    test('a refused refund is removed and stock is re-read', () async {
      server.rpcs['create_sale_refund'] = (_) =>
          FakeSupabase.postgresError('P0001', 'Refund is more than was sold');
      server.tables['inventory_stock'] = [
        {
          'product_id': 'cola',
          'inventory_id': 'inv1',
          'quantity': 7,
          'sell_price_usd': 5,
          'cost_price_usd': 3,
          'low_stock_threshold': 5,
          'updated_at': '2026-12-08T10:00:00Z',
        },
      ];
      final id = await refundTwoColas();
      expect(await colaStock(), 9); // restocked on the phone

      await engine.sync('b');

      expect((await refundEntries()).single.status, 'rejected');
      expect(engine.takeRejections(), ['Refund is more than was sold']);
      expect(await refunds.getRefundsForSale(saleId), isEmpty);
      expect(await refunds.getRefundItems(id), isEmpty);
      // A full stock re-read (no "changed since" filter) put the server
      // quantity back.
      final stockReads = server.requests.where(
        (r) => r.method == 'GET' && r.url.path.endsWith('/inventory_stock'),
      );
      expect(stockReads, isNotEmpty);
      expect(stockReads.last.url.query, isNot(contains('updated_at')));
      expect(await colaStock(), 7);
    });

    test('no permission: friendly message and the refund is removed', () async {
      server.rpcs['create_sale_refund'] = (_) => FakeSupabase.postgresError(
        '42501',
        'Not allowed to refund this sale',
      );
      await refundTwoColas();

      await engine.sync('b');

      expect(engine.takeRejections(), [
        "You don't have permission for this change",
      ]);
      expect(await refunds.getRefundsForSale(saleId), isEmpty);
    });

    test('offline: the refund waits and is kept', () async {
      server.throwOnRpc = const SocketException('offline');
      final id = await refundTwoColas();

      await engine.sync('b');

      expect((await refundEntries()).single.status, 'pending');
      expect((await refunds.getRefundsForSale(saleId)).single.id, id);
      expect(await colaStock(), 9);
    });
  });

  group('pull', () {
    Map<String, dynamic> serverRefund(String id, {double usd = 5}) => {
      'id': id,
      'business_id': 'b',
      'sale_id': saleId,
      'inventory_id': 'inv1',
      'total_usd': usd,
      'exchange_rate_used': 89500,
      'refund_method': 'whish',
      'cash_usd': 0,
      'cash_lbp': 0,
      'reason': 'Wrong size',
      'return_period_overridden': false,
      'created_by': 'u2',
      'created_at': '2026-12-08T09:00:00Z',
    };

    Map<String, dynamic> serverItem(String id, String refundId, int qty) => {
      'id': id,
      'refund_id': refundId,
      'sale_item_id': colaItemId,
      'product_id': 'cola',
      'product_name_snapshot': 'Cola',
      'quantity': qty,
      'unit_price_usd': 5,
      'subtotal_usd': 5 * qty,
      'cost_price_usd_snapshot': 3,
      'restocked': true,
    };

    test('downloads refunds made on other phones', () async {
      server.tables['sale_refunds'] = [serverRefund('r_other')];
      server.tables['sale_refund_items'] = [
        serverItem('ri_other', 'r_other', 1),
      ];

      // A fresh engine runs the full refund check on its first sync, as
      // after an app start or on a newly set-up phone.
      await SyncEngine(queue, server.client, db).sync('b');

      final pulled = (await refunds.getRefundsForSale(saleId)).single;
      expect(pulled.id, 'r_other');
      expect(pulled.refundMethod, 'whish');
      expect(pulled.reason, 'Wrong size');
      expect(pulled.createdBy, 'u2');
      final item = (await refunds.getRefundItems('r_other')).single;
      expect(item.quantity, 1);
      expect(item.subtotalUsd, 5.0);
    });

    test('keeps the phone\'s own refunds and skips unknown items', () async {
      final mine = await refundTwoColas();
      server.tables['sale_refunds'] = [
        serverRefund(mine, usd: 999),
        serverRefund('r_other'),
      ];
      server.tables['sale_refund_items'] = [
        serverItem('ri_mine_server', mine, 3),
        serverItem('ri_other', 'r_other', 1),
        serverItem('ri_orphan', 'r_unknown', 1),
      ];

      await SyncEngine(queue, server.client, db).sync('b');

      final local = {
        for (final r in await refunds.getRefundsForSale(saleId)) r.id: r,
      };
      expect(local.keys.toSet(), {mine, 'r_other'});
      expect(local[mine]!.totalUsd, 10.0); // not the server's 999
      expect((await refunds.getRefundItems(mine)).map((i) => i.quantity), [2]);
      expect(
        (await db.select(db.localSaleRefundItems).get()).map((i) => i.id),
        isNot(contains('ri_orphan')),
      );
    });
  });
}
