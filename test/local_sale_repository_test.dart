import 'dart:convert';

import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/local_sale_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late LocalSaleRepository sales;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sales = LocalSaleRepository(db, SyncQueueRepository(db));
  });
  tearDown(() => db.close());

  Future<void> addSale(String id) => db
      .into(db.localSales)
      .insert(
        LocalSalesCompanion.insert(
          id: id,
          businessId: 'b',
          totalUsd: 10,
          totalLbp: 895000,
          exchangeRateUsed: 89500,
          paymentType: 'cash',
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      );

  Future<void> addSaleEntry(String saleId, String status) => db
      .into(db.syncQueueEntries)
      .insert(
        SyncQueueEntriesCompanion.insert(
          id: 'q_$saleId',
          operationType: 'sale',
          payloadJson: jsonEncode({
            'sale': {'id': saleId},
            'items': [],
            'stock_deltas': [],
          }),
          createdAt: DateTime.utc(2026, 12, 1),
          status: Value(status),
        ),
      );

  Future<Map<String, bool>> syncedById() async => {
    for (final s in await db.select(db.localSales).get()) s.id: s.synced,
  };

  test('a sale made on the phone starts as not synced', () async {
    final id = await sales.createSale(
      businessId: 'b',
      totalUsd: 0,
      totalLbp: 0,
      exchangeRate: 89500,
      paymentType: 'cash',
      items: const [],
      stockDeltas: const [],
    );
    expect((await syncedById())[id], isFalse);
  });

  test('markSaleSynced marks only that sale', () async {
    await addSale('s1');
    await addSale('s2');

    await sales.markSaleSynced('s1');

    expect(await syncedById(), {'s1': true, 's2': false});
  });

  group('markPushedSalesSynced (v4 upgrade backfill)', () {
    test(
      'sales already pushed become synced; unsent ones stay unsynced',
      () async {
        await addSale('no_entry'); // queue entry already cleaned up
        await addSale('pushed');
        await addSaleEntry('pushed', 'synced');
        await addSale('pending');
        await addSaleEntry('pending', 'pending');
        await addSale('failed');
        await addSaleEntry('failed', 'failed');
        await addSale('rejected');
        await addSaleEntry('rejected', 'rejected');

        await db.markPushedSalesSynced();

        expect(await syncedById(), {
          'no_entry': true,
          'pushed': true,
          'pending': false,
          'failed': false,
          'rejected': false,
        });
      },
    );

    test('other queued operations do not block the backfill', () async {
      await addSale('s1');
      await db
          .into(db.syncQueueEntries)
          .insert(
            SyncQueueEntriesCompanion.insert(
              id: 'q_customer',
              operationType: 'customer_upsert',
              payloadJson: jsonEncode({'id': 'c1'}),
              createdAt: DateTime.utc(2026, 12, 1),
            ),
          );

      await db.markPushedSalesSynced();

      expect(await syncedById(), {'s1': true});
    });
  });
}
