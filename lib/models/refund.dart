/// How the money of a refund was given back.
abstract final class RefundMethod {
  /// Cash from the drawer: USD, LBP or both.
  static const cash = 'cash';

  /// Sent through the Whish app; only recorded here.
  static const whish = 'whish';

  static const all = [cash, whish];
}

/// A refund (return) against a sale. Mirrors the `sale_refunds` table.
class SaleRefund {
  final String id;
  final String businessId;
  final String saleId;
  final String? inventoryId;
  final double totalUsd;
  final double exchangeRateUsed; // the sale's rate
  final String refundMethod; // see [RefundMethod]
  final double cashUsd;
  final double cashLbp;
  final String? reason;
  final bool returnPeriodOverridden;
  final String? createdBy;
  final DateTime createdAt;
  final List<SaleRefundItem>? items; // loaded separately

  const SaleRefund({
    required this.id,
    required this.businessId,
    required this.saleId,
    this.inventoryId,
    required this.totalUsd,
    required this.exchangeRateUsed,
    required this.refundMethod,
    this.cashUsd = 0,
    this.cashLbp = 0,
    this.reason,
    this.returnPeriodOverridden = false,
    this.createdBy,
    required this.createdAt,
    this.items,
  });

  factory SaleRefund.fromJson(Map<String, dynamic> json) {
    return SaleRefund(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      saleId: json['sale_id'] as String,
      inventoryId: json['inventory_id'] as String?,
      totalUsd: (json['total_usd'] as num).toDouble(),
      exchangeRateUsed: (json['exchange_rate_used'] as num).toDouble(),
      refundMethod: json['refund_method'] as String,
      cashUsd: (json['cash_usd'] as num?)?.toDouble() ?? 0,
      cashLbp: (json['cash_lbp'] as num?)?.toDouble() ?? 0,
      reason: json['reason'] as String?,
      returnPeriodOverridden:
          json['return_period_overridden'] as bool? ?? false,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_id': businessId,
      'sale_id': saleId,
      'inventory_id': inventoryId,
      'total_usd': totalUsd,
      'exchange_rate_used': exchangeRateUsed,
      'refund_method': refundMethod,
      'cash_usd': cashUsd,
      'cash_lbp': cashLbp,
      'reason': reason,
      'return_period_overridden': returnPeriodOverridden,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// One returned line of a refund. Mirrors the `sale_refund_items` table.
class SaleRefundItem {
  final String id;
  final String refundId;
  final String saleItemId;
  final String? productId;
  final String productNameSnapshot;
  final int quantity;
  final double unitPriceUsd;
  final double subtotalUsd;
  final double? costPriceUsdSnapshot;
  final bool restocked;

  const SaleRefundItem({
    required this.id,
    required this.refundId,
    required this.saleItemId,
    this.productId,
    required this.productNameSnapshot,
    required this.quantity,
    required this.unitPriceUsd,
    required this.subtotalUsd,
    this.costPriceUsdSnapshot,
    this.restocked = true,
  });

  factory SaleRefundItem.fromJson(Map<String, dynamic> json) {
    return SaleRefundItem(
      id: json['id'] as String,
      refundId: json['refund_id'] as String,
      saleItemId: json['sale_item_id'] as String,
      productId: json['product_id'] as String?,
      productNameSnapshot: json['product_name_snapshot'] as String,
      quantity: json['quantity'] as int,
      unitPriceUsd: (json['unit_price_usd'] as num).toDouble(),
      subtotalUsd: (json['subtotal_usd'] as num).toDouble(),
      costPriceUsdSnapshot: (json['cost_price_usd_snapshot'] as num?)
          ?.toDouble(),
      restocked: json['restocked'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'refund_id': refundId,
      'sale_item_id': saleItemId,
      'product_id': productId,
      'product_name_snapshot': productNameSnapshot,
      'quantity': quantity,
      'unit_price_usd': unitPriceUsd,
      'subtotal_usd': subtotalUsd,
      'cost_price_usd_snapshot': costPriceUsdSnapshot,
      'restocked': restocked,
    };
  }
}
