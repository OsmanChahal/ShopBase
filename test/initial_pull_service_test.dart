import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/initial_pull_service.dart';
import 'package:crm_pos/database/local_customer_repository.dart';
import 'package:crm_pos/database/local_product_repository.dart';
import 'package:crm_pos/database/local_sale_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/sync/remote_mappers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final syncedAt = DateTime.utc(2026, 12, 6);

Map<String, dynamic> remoteCustomer(String id, String name) => {
  'id': id,
  'business_id': 'b',
  'name': name,
  'phone': '+96181441551',
  'created_at': '2026-11-30T10:00:00Z',
};

Map<String, dynamic> remoteProduct(String id, String name) => {
  'id': id,
  'business_id': 'b',
  'name': name,
  'sku': null,
  'category': null,
  'cost_price_usd': 1,
  'sell_price_usd': 2,
  'quantity': 5,
  'low_stock_threshold': 3,
  'updated_at': '2026-11-01T00:00:00Z',
};

Map<String, dynamic> remoteSale(String id, {String businessId = 'b'}) => {
  'id': id,
  'business_id': businessId,
  'customer_id': null,
  'total_usd': 10,
  'total_lbp': 895000,
  'exchange_rate_used': 89500,
  'payment_type': 'cash',
  'created_at': '2026-11-20T10:00:00Z',
  'inventory_id': 'inv1',
};

Map<String, dynamic> remoteItem(String id, String saleId) => {
  'id': id,
  'sale_id': saleId,
  'product_id': 'p1',
  'product_name_snapshot': 'Cola',
  'quantity': 2,
  'unit_price_usd': 5,
  'subtotal_usd': 10,
  'cost_price_usd_snapshot': 3,
};

void main() {
  late AppDatabase db;
  late LocalCustomerRepository customers;
  late LocalProductRepository products;
  late LocalSaleRepository sales;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final queue = SyncQueueRepository(db);
    customers = LocalCustomerRepository(db, queue);
    products = LocalProductRepository(db, queue);
    sales = LocalSaleRepository(db, queue);
  });
  tearDown(() => db.close());

  group('repeated pull does not crash on rows already on the device', () {
    test('customers: existing row keeps its local data', () async {
      await customers.bulkInsertCustomers([
        customerFromRemote(remoteCustomer('c1', 'osman'), syncedAt: syncedAt),
      ]);
      // Edited locally, not synced yet.
      await (db.update(db.localCustomers)..where((t) => t.id.equals('c1')))
          .write(const LocalCustomersCompanion(name: Value('Osman (local)')));

      await customers.bulkInsertCustomers([
        customerFromRemote(remoteCustomer('c1', 'osman'), syncedAt: syncedAt),
        customerFromRemote(remoteCustomer('c2', 'rami'), syncedAt: syncedAt),
      ]);

      final rows = await db.select(db.localCustomers).get();
      expect(rows.map((r) => r.id), unorderedEquals(['c1', 'c2']));
      expect(rows.firstWhere((r) => r.id == 'c1').name, 'Osman (local)');
    });

    test('products: existing row kept, new row added', () async {
      await products.bulkInsertProducts([
        productFromRemote(remoteProduct('p1', 'Cola'), syncedAt: syncedAt),
      ]);

      await products.bulkInsertProducts([
        productFromRemote(remoteProduct('p1', 'Cola v2'), syncedAt: syncedAt),
        productFromRemote(remoteProduct('p2', 'Chips'), syncedAt: syncedAt),
      ]);

      final rows = await db.select(db.localProducts).get();
      expect(rows.map((r) => r.id), unorderedEquals(['p1', 'p2']));
      expect(rows.firstWhere((r) => r.id == 'p1').name, 'Cola');
    });

    test('sales and sale items: existing rows kept, new rows added', () async {
      await sales.bulkInsertSales([saleFromRemote(remoteSale('s1'))]);
      await sales.bulkInsertSaleItems([
        saleItemFromRemote(remoteItem('i1', 's1')),
      ]);

      await sales.bulkInsertSales([
        saleFromRemote(remoteSale('s1')),
        saleFromRemote(remoteSale('s2')),
      ]);
      await sales.bulkInsertSaleItems([
        saleItemFromRemote(remoteItem('i1', 's1')),
        saleItemFromRemote(remoteItem('i2', 's2')),
      ]);

      final saleRows = await db.select(db.localSales).get();
      final itemRows = await db.select(db.localSaleItems).get();
      expect(saleRows.map((r) => r.id), unorderedEquals(['s1', 's2']));
      expect(itemRows.map((r) => r.id), unorderedEquals(['i1', 'i2']));
      // The cost price at sale time survives the pull.
      expect(itemRows.map((r) => r.costPriceUsdSnapshot), everyElement(3));
    });
  });

  test('hasSales counts only the given business', () async {
    expect(await sales.hasSales('b'), isFalse);

    await sales.bulkInsertSales([
      saleFromRemote(remoteSale('s9', businessId: 'other')),
    ]);
    expect(await sales.hasSales('b'), isFalse);

    await sales.bulkInsertSales([saleFromRemote(remoteSale('s1'))]);
    expect(await sales.hasSales('b'), isTrue);
  });

  group('pullIfNeeded skips when the device was set up before', () {
    // Points nowhere: these cases must return before any request is made,
    // and would fail loudly if one were sent.
    late InitialPullService service;
    setUp(() {
      service = InitialPullService(
        supabase: SupabaseClient('http://127.0.0.1:9', 'test-key'),
        productRepo: products,
        customerRepo: customers,
        saleRepo: sales,
      );
    });

    test('customers but no products (the reported crash)', () async {
      await customers.bulkInsertCustomers([
        customerFromRemote(remoteCustomer('c1', 'osman'), syncedAt: syncedAt),
      ]);

      expect(await service.pullIfNeeded('b'), isFalse);
    });

    test('sales only', () async {
      await sales.bulkInsertSales([saleFromRemote(remoteSale('s1'))]);

      expect(await service.pullIfNeeded('b'), isFalse);
    });
  });
}
