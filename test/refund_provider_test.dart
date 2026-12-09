import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/database_provider.dart';
import 'package:crm_pos/database/local_refund_repository.dart';
import 'package:crm_pos/database/local_sale_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/business_member.dart';
import 'package:crm_pos/models/refund.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/refund_provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const rate = 89500.0;

void main() {
  late AppDatabase db;
  late LocalSaleRepository sales;
  late DateTime now;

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

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sales = LocalSaleRepository(db, SyncQueueRepository(db));
    now = DateTime.now();
  });
  tearDown(() => db.close());

  ProviderContainer makeContainer() {
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        currentBusinessProvider.overrideWithValue(business),
        currentMemberProvider.overrideWithValue(member),
        refundClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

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

  /// 3 Cola at $4.50 and 1 Chips at $2.
  Future<String> sellColaAndChips() => sales.createSale(
    businessId: 'b',
    totalUsd: 15.5,
    totalLbp: 15.5 * rate,
    exchangeRate: rate,
    paymentType: 'card',
    inventoryId: 'inv1',
    customerId: 'c1',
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

  RefundableLine line(SaleRefundState s, String name) =>
      s.lines.firstWhere((l) => l.item.productNameSnapshot == name);

  Future<String> saleItemId(String saleId, String name) async =>
      (await sales.getSaleItems(
        saleId,
      )).firstWhere((i) => i.productNameSnapshot == name).id;

  test('a sale that is not on this phone gives null', () async {
    final c = makeContainer();
    expect(await c.read(saleRefundStateProvider('missing').future), isNull);
  });

  test('a fresh sale: everything left and within 14 days', () async {
    await addProduct('cola');
    await addProduct('chips');
    final saleId = await sellColaAndChips();

    final s = (await makeContainer().read(
      saleRefundStateProvider(saleId).future,
    ))!;
    expect(s.saleId, saleId);
    expect(s.rate, rate);
    expect(s.customerId, 'c1');
    expect(s.lines, hasLength(2));
    expect(line(s, 'Cola').left, 3);
    expect(line(s, 'Chips').left, 1);
    expect(s.lines.every((l) => l.withinPeriod), isTrue);
    expect(line(s, 'Cola').returnDays, isNull);
    expect(line(s, 'Cola').deadline, isNotNull);
    expect(s.refunds, isEmpty);
    expect(s.refundedUsd, 0);
    expect(s.fullyRefunded, isFalse);
    expect(s.anyBlockedByPeriod, isFalse);
  });

  test('earlier refunds reduce what is left and are listed', () async {
    await addProduct('cola');
    await addProduct('chips');
    final saleId = await sellColaAndChips();
    final c = makeContainer();
    await c
        .read(localRefundRepositoryProvider)
        .createRefund(
          saleId: saleId,
          lines: [
            RefundLineInput(
              saleItemId: await saleItemId(saleId, 'Cola'),
              quantity: 2,
            ),
          ],
          refundMethod: RefundMethod.cash,
          cashUsd: 9,
        );

    final s = (await c.read(saleRefundStateProvider(saleId).future))!;
    expect(line(s, 'Cola').refunded, 2);
    expect(line(s, 'Cola').left, 1);
    expect(line(s, 'Chips').left, 1);
    expect(s.refunds, hasLength(1));
    expect(s.refunds.single.items!.single.quantity, 2);
    expect(s.refundedUsd, 9);
    expect(s.fullyRefunded, isFalse);
  });

  test('a product with 0 days cannot be returned', () async {
    await addProduct('cola', returnDays: 0);
    await addProduct('chips');
    final saleId = await sellColaAndChips();

    final s = (await makeContainer().read(
      saleRefundStateProvider(saleId).future,
    ))!;
    expect(line(s, 'Cola').withinPeriod, isFalse);
    expect(line(s, 'Cola').deadline, isNull);
    expect(line(s, 'Chips').withinPeriod, isTrue);
    expect(s.anyBlockedByPeriod, isTrue);
  });

  test(
    '20 days later: 30-day product within, default product blocked',
    () async {
      await addProduct('cola', returnDays: 30);
      await addProduct('chips');
      final saleId = await sellColaAndChips();
      now = now.add(const Duration(days: 20));

      final s = (await makeContainer().read(
        saleRefundStateProvider(saleId).future,
      ))!;
      expect(line(s, 'Cola').returnDays, 30);
      expect(line(s, 'Cola').withinPeriod, isTrue);
      expect(line(s, 'Chips').withinPeriod, isFalse);
      expect(s.anyBlockedByPeriod, isTrue);
    },
  );

  test('a deleted product uses the default period', () async {
    await addProduct('chips');
    // Cola is not in the local catalog (deleted).
    final saleId = await sellColaAndChips();

    final c = makeContainer();
    var s = (await c.read(saleRefundStateProvider(saleId).future))!;
    expect(line(s, 'Cola').returnDays, isNull);
    expect(line(s, 'Cola').withinPeriod, isTrue);

    now = now.add(const Duration(days: 20));
    c.invalidate(saleRefundStateProvider(saleId));
    s = (await c.read(saleRefundStateProvider(saleId).future))!;
    expect(line(s, 'Cola').withinPeriod, isFalse);
  });

  test('a past-period line with nothing left does not block', () async {
    await addProduct('cola', returnDays: 0);
    await addProduct('chips');
    final saleId = await sellColaAndChips();
    final c = makeContainer();
    await c
        .read(localRefundRepositoryProvider)
        .createRefund(
          saleId: saleId,
          lines: [
            RefundLineInput(
              saleItemId: await saleItemId(saleId, 'Cola'),
              quantity: 3,
            ),
          ],
          refundMethod: RefundMethod.whish,
          returnPeriodOverridden: true,
        );

    final s = (await c.read(saleRefundStateProvider(saleId).future))!;
    expect(line(s, 'Cola').left, 0);
    expect(s.anyBlockedByPeriod, isFalse);
  });

  test('everything refunded means fully refunded', () async {
    await addProduct('cola');
    await addProduct('chips');
    final saleId = await sellColaAndChips();
    final c = makeContainer();
    await c
        .read(refundActionsProvider)
        .createRefund(
          saleId: saleId,
          lines: [
            RefundLineInput(
              saleItemId: await saleItemId(saleId, 'Cola'),
              quantity: 3,
            ),
            RefundLineInput(
              saleItemId: await saleItemId(saleId, 'Chips'),
              quantity: 1,
            ),
          ],
          refundMethod: RefundMethod.cash,
          cashUsd: 15.5,
        );

    final s = (await c.read(saleRefundStateProvider(saleId).future))!;
    expect(s.fullyRefunded, isTrue);
    expect(s.refundedUsd, 15.5);
  });

  test('RefundActions records the member and refreshes the state', () async {
    await addProduct('cola');
    await addProduct('chips');
    final saleId = await sellColaAndChips();
    final c = makeContainer();
    final sub = c.listen(saleRefundStateProvider(saleId), (_, _) {});
    addTearDown(sub.close);
    expect(
      (await c.read(saleRefundStateProvider(saleId).future))!.refunds,
      isEmpty,
    );

    final id = await c
        .read(refundActionsProvider)
        .createRefund(
          saleId: saleId,
          lines: [
            RefundLineInput(
              saleItemId: await saleItemId(saleId, 'Chips'),
              quantity: 1,
            ),
          ],
          refundMethod: RefundMethod.cash,
          cashLbp: 2 * rate,
          reason: 'Wrong item',
        );

    final s = (await c.read(saleRefundStateProvider(saleId).future))!;
    expect(s.refunds.single.id, id);
    expect(s.refunds.single.createdBy, 'u1');
    expect(s.refunds.single.reason, 'Wrong item');
    expect(s.refunds.single.cashLbp, 2 * rate);
    expect(line(s, 'Chips').left, 0);
  });
}
