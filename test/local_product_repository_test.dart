import 'dart:convert';

import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/local_product_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LocalProductRepository products;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    products = LocalProductRepository(db, SyncQueueRepository(db));
  });
  tearDown(() => db.close());

  Future<int?> localReturnDays(String id) async => (await (db.select(
    db.localProducts,
  )..where((t) => t.id.equals(id))).getSingle()).returnDays;

  /// Payload of the latest queued operation of [type].
  Future<Map<String, dynamic>> lastPayload(String type) async {
    final rows = await (db.select(
      db.syncQueueEntries,
    )..where((t) => t.operationType.equals(type))).get();
    return jsonDecode(rows.last.payloadJson) as Map<String, dynamic>;
  }

  Future<String> addCola({int? returnDays, String? inventoryId}) =>
      products.addProduct(
        businessId: 'b',
        name: 'Cola',
        costPriceUsd: 0.5,
        sellPriceUsd: 1,
        quantity: 0,
        returnDays: returnDays,
        inventoryId: inventoryId,
      );

  Future<void> updateCola(String id, {int? returnDays, String? inventoryId}) =>
      products.updateProduct(
        id: id,
        businessId: 'b',
        name: 'Cola',
        costPriceUsd: 0.5,
        sellPriceUsd: 1,
        lowStockThreshold: 5,
        returnDays: returnDays,
        inventoryId: inventoryId,
      );

  group('adding a product', () {
    test('stores the return period and sends it to the server', () async {
      final id = await addCola(returnDays: 30);
      expect(await localReturnDays(id), 30);
      expect((await lastPayload('product_upsert'))['return_days'], 30);
    });

    test('no period stays empty (14 days by default)', () async {
      final id = await addCola();
      expect(await localReturnDays(id), isNull);
      final payload = await lastPayload('product_upsert');
      expect(payload.containsKey('return_days'), isTrue);
      expect(payload['return_days'], isNull);
    });

    test('0 days (not returnable) is kept as 0', () async {
      final id = await addCola(returnDays: 0, inventoryId: 'inv1');
      expect(await localReturnDays(id), 0);
      expect((await lastPayload('product_upsert'))['return_days'], 0);
    });
  });

  group('editing a product', () {
    test('with a location: sent as a catalog change', () async {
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
      final id = await addCola(inventoryId: 'inv1');

      await updateCola(id, returnDays: 7, inventoryId: 'inv1');

      expect(await localReturnDays(id), 7);
      final payload = await lastPayload('product_catalog_update');
      expect(payload['id'], id);
      expect(payload['return_days'], 7);
    });

    test('without locations (legacy): sent in product_upsert', () async {
      final id = await addCola();

      await updateCola(id, returnDays: 21);

      expect(await localReturnDays(id), 21);
      expect((await lastPayload('product_upsert'))['return_days'], 21);
    });

    test('clearing the field goes back to the default', () async {
      final id = await addCola(returnDays: 30);

      await updateCola(id);

      expect(await localReturnDays(id), isNull);
      expect((await lastPayload('product_upsert'))['return_days'], isNull);
    });
  });

  test('rows created before return periods existed read as empty', () async {
    await db
        .into(db.localProducts)
        .insert(
          LocalProductsCompanion.insert(
            id: 'old',
            businessId: 'b',
            name: 'Old product',
            costPriceUsd: 1,
            sellPriceUsd: 2,
            quantity: 1,
            updatedAt: Value(DateTime.utc(2026)),
          ),
        );
    expect(await localReturnDays('old'), isNull);
  });
}
