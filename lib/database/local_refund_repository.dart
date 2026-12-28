import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../models/refund.dart';
import 'app_database.dart';
import 'sync_queue_repository.dart';
import '../utils/app_error.dart';

const _uuid = Uuid();

/// One line of a refund request: how many units of a sale item come back,
/// and whether they go back on the shelf.
class RefundLineInput {
  final String saleItemId;
  final int quantity;
  final bool restock;

  const RefundLineInput({
    required this.saleItemId,
    required this.quantity,
    this.restock = true,
  });
}

/// A refund request the app must not record (nothing was written).
/// Its text follows the app's language through `errorText(e)`.
class RefundException extends AppError {
  const RefundException(super.text);

  /// For a check no screen shows: the same English text in every language.
  RefundException.internal(String message) : super((_) => message);

  /// The English text.
  String get message => text(englishLocalizations);

  @override
  String toString() => 'RefundException: $message';
}

/// Refunds (returns) against the local database.
/// Creating a refund also puts restocked items back and enqueues a single
/// 'sale_refund' operation.
class LocalRefundRepository {
  final AppDatabase _db;
  final SyncQueueRepository _syncQueue;

  LocalRefundRepository(this._db, this._syncQueue);

  /// Units of each sale item already refunded, keyed by sale item id.
  Future<Map<String, int>> refundedQuantities(String saleId) async {
    final items = _db.localSaleRefundItems;
    final refunds = _db.localSaleRefunds;
    final total = items.quantity.sum();
    final query =
        _db.selectOnly(items).join([
            innerJoin(refunds, refunds.id.equalsExp(items.refundId)),
          ])
          ..addColumns([items.saleItemId, total])
          ..where(refunds.saleId.equals(saleId))
          ..groupBy([items.saleItemId]);
    final rows = await query.get();
    return {
      for (final r in rows) r.read(items.saleItemId)!: r.read(total) ?? 0,
    };
  }

  /// Refunded USD and whether every unit came back, for each sale of
  /// [businessId] that has refunds.
  Future<Map<String, ({double refundedUsd, bool full})>> refundSummaries(
    String businessId,
  ) async {
    final refunds = _db.localSaleRefunds;
    final refundItems = _db.localSaleRefundItems;
    final saleItems = _db.localSaleItems;

    final usd = refunds.totalUsd.sum();
    final usdRows =
        await (_db.selectOnly(refunds)
              ..addColumns([refunds.saleId, usd])
              ..where(refunds.businessId.equals(businessId))
              ..groupBy([refunds.saleId]))
            .get();
    if (usdRows.isEmpty) return {};
    final saleIds = [for (final r in usdRows) r.read(refunds.saleId)!];

    final returned = refundItems.quantity.sum();
    final returnedRows =
        await (_db.selectOnly(refundItems).join([
                innerJoin(refunds, refunds.id.equalsExp(refundItems.refundId)),
              ])
              ..addColumns([refunds.saleId, returned])
              ..where(refunds.saleId.isIn(saleIds))
              ..groupBy([refunds.saleId]))
            .get();
    final returnedBySale = {
      for (final r in returnedRows)
        r.read(refunds.saleId)!: r.read(returned) ?? 0,
    };

    final sold = saleItems.quantity.sum();
    final soldRows =
        await (_db.selectOnly(saleItems)
              ..addColumns([saleItems.saleId, sold])
              ..where(saleItems.saleId.isIn(saleIds))
              ..groupBy([saleItems.saleId]))
            .get();
    final soldBySale = {
      for (final r in soldRows) r.read(saleItems.saleId)!: r.read(sold) ?? 0,
    };

    return {
      for (final r in usdRows)
        r.read(refunds.saleId)!: (
          refundedUsd: r.read(usd) ?? 0,
          full:
              (returnedBySale[r.read(refunds.saleId)] ?? 0) >=
              (soldBySale[r.read(refunds.saleId)] ?? 0),
        ),
    };
  }

  /// Refunds of a sale, oldest first.
  Future<List<LocalSaleRefund>> getRefundsForSale(String saleId) {
    return (_db.select(_db.localSaleRefunds)
          ..where((t) => t.saleId.equals(saleId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  /// Returned lines of a refund.
  Future<List<LocalSaleRefundItem>> getRefundItems(String refundId) {
    return (_db.select(
      _db.localSaleRefundItems,
    )..where((t) => t.refundId.equals(refundId))).get();
  }

  /// Returned lines of every refund of a sale, in one query.
  Future<List<LocalSaleRefundItem>> getRefundItemsForSale(String saleId) {
    final refunds = _db.localSaleRefunds;
    final items = _db.localSaleRefundItems;
    final query = _db.select(items).join([
      innerJoin(refunds, refunds.id.equalsExp(items.refundId)),
    ])..where(refunds.saleId.equals(saleId));
    return query.map((row) => row.readTable(items)).get();
  }

  /// Removes a refund and its items from this device only (no queue entry).
  /// Used when the server refused the refund; stock is then re-read from the
  /// server by the sync engine.
  Future<void> deleteRefund(String refundId) {
    return _db.transaction(() async {
      await (_db.delete(
        _db.localSaleRefundItems,
      )..where((t) => t.refundId.equals(refundId))).go();
      await (_db.delete(
        _db.localSaleRefunds,
      )..where((t) => t.id.equals(refundId))).go();
    });
  }

  /// Records a refund of [lines] from sale [saleId] in a single transaction:
  /// the refund and its items, stock put back for restocked lines, and the
  /// 'sale_refund' queue entry. Returns the refund id.
  ///
  /// Prices, the exchange rate and cost snapshots come from the sale, never
  /// from the caller. The return period is not checked here: the screen
  /// decides (and records an owner override in [returnPeriodOverridden]).
  ///
  /// Throws [RefundException] (writing nothing) for an invalid request.
  Future<String> createRefund({
    required String saleId,
    required List<RefundLineInput> lines,
    required String refundMethod,
    double cashUsd = 0,
    double cashLbp = 0,
    String? reason,
    bool returnPeriodOverridden = false,
    String? createdBy,
  }) async {
    // Local write + sync_queue enqueue commit together, so a crash can't leave
    // a refund saved locally but never queued for sync.
    return _db.transaction(() async {
      if (!RefundMethod.all.contains(refundMethod)) {
        throw RefundException.internal('Unknown refund method: $refundMethod');
      }
      if (cashUsd < 0 || cashLbp < 0) {
        throw RefundException((l) => l.errorRefundNegativeCash);
      }
      if (refundMethod == RefundMethod.whish && (cashUsd > 0 || cashLbp > 0)) {
        throw RefundException((l) => l.errorRefundWhishNoCash);
      }
      if (lines.isEmpty) {
        throw RefundException((l) => l.errorRefundNothing);
      }

      final sale = await (_db.select(
        _db.localSales,
      )..where((t) => t.id.equals(saleId))).getSingleOrNull();
      if (sale == null) throw RefundException.internal('Unknown sale: $saleId');

      final saleItems = {
        for (final i in await (_db.select(
          _db.localSaleItems,
        )..where((t) => t.saleId.equals(saleId))).get())
          i.id: i,
      };
      final alreadyRefunded = await refundedQuantities(saleId);

      final seen = <String>{};
      for (final line in lines) {
        if (!seen.add(line.saleItemId)) {
          throw RefundException.internal(
            'Item listed twice: ${line.saleItemId}',
          );
        }
        final item = saleItems[line.saleItemId];
        if (item == null) {
          throw RefundException.internal(
            'Item is not in this sale: ${line.saleItemId}',
          );
        }
        if (line.quantity <= 0) {
          throw RefundException(
            (l) => l.errorRefundQuantityMin(item.productNameSnapshot),
          );
        }
        final left = item.quantity - (alreadyRefunded[item.id] ?? 0);
        if (line.quantity > left) {
          throw RefundException(
            (l) => l.errorRefundOnlyLeft(left, item.productNameSnapshot),
          );
        }
      }

      final refundId = _uuid.v4();
      final now = DateTime.now().toUtc();
      final itemRows = <LocalSaleRefundItemsCompanion>[];
      final itemsPayload = <Map<String, dynamic>>[];
      final stockDeltas = <Map<String, dynamic>>[];
      var totalUsd = 0.0;

      for (final line in lines) {
        final item = saleItems[line.saleItemId]!;
        // A product deleted on the server comes back as '' (see remote_mappers).
        final productId = item.productId.isEmpty ? null : item.productId;
        final restocked = line.restock && productId != null;
        final subtotal = _cents(item.unitPriceUsd * line.quantity);
        totalUsd += subtotal;
        final itemId = _uuid.v4();

        itemRows.add(
          LocalSaleRefundItemsCompanion.insert(
            id: itemId,
            refundId: refundId,
            saleItemId: item.id,
            productId: Value(productId),
            productNameSnapshot: item.productNameSnapshot,
            quantity: line.quantity,
            unitPriceUsd: item.unitPriceUsd,
            subtotalUsd: subtotal,
            costPriceUsdSnapshot: Value(item.costPriceUsdSnapshot),
            restocked: Value(restocked),
          ),
        );
        itemsPayload.add({
          'id': itemId,
          'refund_id': refundId,
          'sale_item_id': item.id,
          'product_id': productId,
          'product_name_snapshot': item.productNameSnapshot,
          'quantity': line.quantity,
          'unit_price_usd': item.unitPriceUsd,
          'subtotal_usd': subtotal,
          // null -> the server trigger copies it from sale_items
          'cost_price_usd_snapshot': item.costPriceUsdSnapshot,
          'restocked': restocked,
        });
        if (restocked) {
          stockDeltas.add({
            'product_id': productId,
            if (sale.inventoryId != null) 'inventory_id': sale.inventoryId,
            'delta': line.quantity,
            'operation_id': _uuid.v4(),
            'reason': 'refund',
          });
        }
      }
      totalUsd = _cents(totalUsd);

      await _db
          .into(_db.localSaleRefunds)
          .insert(
            LocalSaleRefundsCompanion.insert(
              id: refundId,
              businessId: sale.businessId,
              saleId: saleId,
              inventoryId: Value(sale.inventoryId),
              totalUsd: totalUsd,
              exchangeRateUsed: sale.exchangeRateUsed,
              refundMethod: refundMethod,
              cashUsd: Value(cashUsd),
              cashLbp: Value(cashLbp),
              reason: Value(reason),
              returnPeriodOverridden: Value(returnPeriodOverridden),
              createdBy: Value(createdBy),
              createdAt: now,
            ),
          );
      for (final row in itemRows) {
        await _db.into(_db.localSaleRefundItems).insert(row);
      }

      for (final delta in stockDeltas) {
        await _restock(
          delta['product_id'] as String,
          sale.inventoryId,
          delta['delta'] as int,
          now,
        );
      }

      await _syncQueue.enqueue(
        operationType: 'sale_refund',
        payloadJson: jsonEncode({
          'refund': {
            'id': refundId,
            'business_id': sale.businessId,
            'sale_id': saleId,
            'inventory_id': sale.inventoryId,
            'total_usd': totalUsd,
            'exchange_rate_used': sale.exchangeRateUsed,
            'refund_method': refundMethod,
            'cash_usd': cashUsd,
            'cash_lbp': cashLbp,
            'reason': reason,
            'return_period_overridden': returnPeriodOverridden,
            'created_at': now.toIso8601String(),
          },
          'items': itemsPayload,
          'stock_deltas': stockDeltas,
        }),
      );

      return refundId;
    });
  }

  /// Puts [qty] units back into the sale's inventory, or into the legacy
  /// product quantity for sales made before multi-inventory (mirrors
  /// [LocalSaleRepository.createSale]).
  Future<void> _restock(
    String productId,
    String? inventoryId,
    int qty,
    DateTime now,
  ) async {
    if (inventoryId != null) {
      final row =
          await (_db.select(_db.localInventoryStock)..where(
                (t) =>
                    t.productId.equals(productId) &
                    t.inventoryId.equals(inventoryId),
              ))
              .getSingleOrNull();
      if (row == null) return;
      await (_db.update(_db.localInventoryStock)..where(
            (t) =>
                t.productId.equals(productId) &
                t.inventoryId.equals(inventoryId),
          ))
          .write(
            LocalInventoryStockCompanion(quantity: Value(row.quantity + qty)),
          );
    } else {
      final product = await (_db.select(
        _db.localProducts,
      )..where((t) => t.id.equals(productId))).getSingleOrNull();
      if (product == null) return;
      await (_db.update(
        _db.localProducts,
      )..where((t) => t.id.equals(productId))).write(
        LocalProductsCompanion(
          quantity: Value(product.quantity + qty),
          updatedAt: Value(now),
        ),
      );
    }
  }

  static double _cents(double usd) => (usd * 100).roundToDouble() / 100;
}
