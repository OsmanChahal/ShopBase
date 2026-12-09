import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/local_product_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/sync/sync_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_supabase.dart';

Map<String, dynamic> serverProduct({
  String id = 'p1',
  int? returnDays,
  required String updatedAt,
}) => {
  'id': id,
  'business_id': 'b',
  'name': 'Cola',
  'sku': null,
  'category': null,
  'cost_price_usd': 0.5,
  'sell_price_usd': 1,
  'quantity': 10,
  'low_stock_threshold': 5,
  'return_days': returnDays,
  'updated_at': updatedAt,
};

void main() {
  late AppDatabase db;
  late SyncQueueRepository queue;
  late FakeSupabase server;
  late SyncEngine engine;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    queue = SyncQueueRepository(db);
    server = FakeSupabase();
    engine = SyncEngine(queue, server.client, db);
  });
  tearDown(() => db.close());

  Future<int?> localReturnDays(String id) async => (await (db.select(
    db.localProducts,
  )..where((t) => t.id.equals(id))).getSingle()).returnDays;

  test('a product from the server keeps its return period', () async {
    server.tables['products'] = [
      serverProduct(returnDays: 7, updatedAt: '2026-12-01T10:00:00Z'),
    ];

    await engine.sync('b');

    expect(await localReturnDays('p1'), 7);
  });

  test('a newer edit on another phone updates the period', () async {
    server.tables['products'] = [
      serverProduct(returnDays: 7, updatedAt: '2026-12-01T10:00:00Z'),
    ];
    await engine.sync('b');

    server.tables['products'] = [
      serverProduct(returnDays: 30, updatedAt: '2026-12-02T10:00:00Z'),
    ];
    await engine.sync('b');

    expect(await localReturnDays('p1'), 30);
  });

  test('an older server row does not undo a newer local edit', () async {
    server.tables['products'] = [
      serverProduct(returnDays: 7, updatedAt: '2026-12-01T10:00:00Z'),
    ];
    await engine.sync('b');

    // Edited on this phone now, so newer than the server row.
    await LocalProductRepository(db, queue).updateProduct(
      id: 'p1',
      businessId: 'b',
      name: 'Cola',
      costPriceUsd: 0.5,
      sellPriceUsd: 1,
      lowStockThreshold: 5,
      returnDays: 45,
    );
    await engine.sync('b');

    expect(await localReturnDays('p1'), 45);
  });
}
