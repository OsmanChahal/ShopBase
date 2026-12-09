import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../database/local_refund_repository.dart';
import '../models/refund.dart';
import '../models/sale.dart';
import '../utils/refund_rules.dart';
import 'auth_provider.dart';
import 'customer_provider.dart';
import 'product_provider.dart';
import 'sale_provider.dart';

/// Provides the LocalRefundRepository instance.
final localRefundRepositoryProvider = Provider<LocalRefundRepository>((ref) {
  return LocalRefundRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(syncQueueRepositoryProvider),
  );
});

/// The current time for return-period checks. Replaced in tests.
final refundClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// One line of a sale, as seen by the refund screen.
class RefundableLine {
  final SaleItem item;

  /// Units already refunded on earlier refunds.
  final int refunded;

  /// The product's return period: null = [defaultReturnDays], 0 = not
  /// returnable. Also null when the product was deleted.
  final int? returnDays;

  /// Last moment this line can be returned, or null if never returnable.
  final DateTime? deadline;
  final bool withinPeriod;

  const RefundableLine({
    required this.item,
    required this.refunded,
    required this.returnDays,
    required this.deadline,
    required this.withinPeriod,
  });

  /// Units that can still be refunded.
  int get left => item.quantity - refunded;
}

/// Everything the refund screens need to know about one sale.
class SaleRefundState {
  final String saleId;
  final DateTime soldAt;

  /// The sale's exchange rate: LBP refunds use it.
  final double rate;
  final String? customerId;
  final List<RefundableLine> lines;

  /// Earlier refunds with their items, oldest first.
  final List<SaleRefund> refunds;

  const SaleRefundState({
    required this.saleId,
    required this.soldAt,
    required this.rate,
    required this.customerId,
    required this.lines,
    required this.refunds,
  });

  double get refundedUsd => refunds.fold(0.0, (sum, r) => sum + r.totalUsd);

  /// Nothing left to refund on any line.
  bool get fullyRefunded => lines.every((l) => l.left <= 0);

  /// Some line still has units left but is past its return period.
  bool get anyBlockedByPeriod =>
      lines.any((l) => l.left > 0 && !l.withinPeriod);
}

/// Refund state of a sale, or null when the sale isn't on this phone (for
/// example a receipt opened from the online customer history before the sale
/// was downloaded).
final saleRefundStateProvider = FutureProvider.family<SaleRefundState?, String>(
  (ref, saleId) async {
    final sales = ref.watch(localSaleRepositoryProvider);
    final refunds = ref.watch(localRefundRepositoryProvider);
    final products = ref.watch(localProductRepositoryProvider);
    final now = ref.watch(refundClockProvider)();

    final sale = await sales.getSale(saleId);
    if (sale == null) return null;

    final items = await sales.getSaleItems(saleId);
    final refunded = await refunds.refundedQuantities(saleId);

    final lines = <RefundableLine>[];
    for (final item in items) {
      final product = item.productId.isEmpty
          ? null
          : await products.getProductById(item.productId);
      final days = product?.returnDays;
      lines.add(
        RefundableLine(
          item: localSaleItemToModel(item),
          refunded: refunded[item.id] ?? 0,
          returnDays: days,
          deadline: returnDeadline(sale.createdAt, days),
          withinPeriod: isWithinReturnPeriod(
            soldAt: sale.createdAt,
            returnDays: days,
            now: now,
          ),
        ),
      );
    }

    final itemsByRefund = <String, List<SaleRefundItem>>{};
    for (final i in await refunds.getRefundItemsForSale(saleId)) {
      itemsByRefund.putIfAbsent(i.refundId, () => []).add(_itemToModel(i));
    }
    final refundModels = [
      for (final r in await refunds.getRefundsForSale(saleId))
        _refundToModel(r, itemsByRefund[r.id] ?? const []),
    ];

    return SaleRefundState(
      saleId: saleId,
      soldAt: sale.createdAt,
      rate: sale.exchangeRateUsed,
      customerId: sale.customerId,
      lines: lines,
      refunds: refundModels,
    );
  },
);

/// What has been refunded on one sale, for lists.
class SaleRefundSummary {
  final double refundedUsd;

  /// Every unit of the sale came back.
  final bool full;

  const SaleRefundSummary({required this.refundedUsd, required this.full});
}

/// Refund summaries of the current business's sales, keyed by sale id.
/// Sales without refunds are absent.
final refundSummariesProvider = FutureProvider<Map<String, SaleRefundSummary>>((
  ref,
) async {
  final business = ref.watch(currentBusinessProvider);
  if (business == null) return {};
  final rows = await ref
      .watch(localRefundRepositoryProvider)
      .refundSummaries(business.id);
  return {
    for (final e in rows.entries)
      e.key: SaleRefundSummary(
        refundedUsd: e.value.refundedUsd,
        full: e.value.full,
      ),
  };
});

/// Phone number of a sale's customer from this phone's database, or null
/// when there is no customer or no phone.
final saleCustomerPhoneProvider = FutureProvider.family<String?, String?>((
  ref,
  customerId,
) async {
  if (customerId == null) return null;
  final customer = await ref
      .watch(localCustomerRepositoryProvider)
      .getCustomerById(customerId);
  final phone = customer?.phone?.trim();
  return phone == null || phone.isEmpty ? null : phone;
});

/// Refund actions used by the refund screens.
class RefundActions {
  final Ref ref;

  RefundActions(this.ref);

  /// Records a refund on this phone (it syncs later), then refreshes the
  /// sale's refund state, the sales list and product stock.
  /// Throws [RefundException] for an invalid request.
  Future<String> createRefund({
    required String saleId,
    required List<RefundLineInput> lines,
    required String refundMethod,
    double cashUsd = 0,
    double cashLbp = 0,
    String? reason,
    bool returnPeriodOverridden = false,
  }) async {
    final id = await ref
        .read(localRefundRepositoryProvider)
        .createRefund(
          saleId: saleId,
          lines: lines,
          refundMethod: refundMethod,
          cashUsd: cashUsd,
          cashLbp: cashLbp,
          reason: reason,
          returnPeriodOverridden: returnPeriodOverridden,
          createdBy: ref.read(currentMemberProvider)?.userId,
        );
    ref.invalidate(saleRefundStateProvider(saleId));
    ref.invalidate(refundSummariesProvider);
    ref.invalidate(salesListProvider);
    ref.invalidate(productListProvider);
    return id;
  }
}

/// Provider for refund actions.
final refundActionsProvider = Provider<RefundActions>((ref) {
  return RefundActions(ref);
});

SaleRefund _refundToModel(LocalSaleRefund r, List<SaleRefundItem> items) {
  return SaleRefund(
    id: r.id,
    businessId: r.businessId,
    saleId: r.saleId,
    inventoryId: r.inventoryId,
    totalUsd: r.totalUsd,
    exchangeRateUsed: r.exchangeRateUsed,
    refundMethod: r.refundMethod,
    cashUsd: r.cashUsd,
    cashLbp: r.cashLbp,
    reason: r.reason,
    returnPeriodOverridden: r.returnPeriodOverridden,
    createdBy: r.createdBy,
    createdAt: r.createdAt,
    items: items,
  );
}

SaleRefundItem _itemToModel(LocalSaleRefundItem i) {
  return SaleRefundItem(
    id: i.id,
    refundId: i.refundId,
    saleItemId: i.saleItemId,
    productId: i.productId,
    productNameSnapshot: i.productNameSnapshot,
    quantity: i.quantity,
    unitPriceUsd: i.unitPriceUsd,
    subtotalUsd: i.subtotalUsd,
    costPriceUsdSnapshot: i.costPriceUsdSnapshot,
    restocked: i.restocked,
  );
}
