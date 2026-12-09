import 'package:crm_pos/models/refund.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SaleRefund JSON round trip uses the server column names', () {
    final json = {
      'id': 'r1',
      'business_id': 'b',
      'sale_id': 's1',
      'inventory_id': 'inv1',
      'total_usd': 13.5,
      'exchange_rate_used': 89500.0,
      'refund_method': 'cash',
      'cash_usd': 10.0,
      'cash_lbp': 313250.0,
      'reason': 'Damaged',
      'return_period_overridden': true,
      'created_by': 'u1',
      'created_at': '2026-12-08T10:00:00.000Z',
    };
    final refund = SaleRefund.fromJson(json);
    expect(refund.refundMethod, RefundMethod.cash);
    expect(refund.returnPeriodOverridden, isTrue);
    expect(refund.createdAt, DateTime.utc(2026, 12, 8, 10));
    expect(refund.toJson(), json);
  });

  test('SaleRefund defaults when optional columns are missing', () {
    final refund = SaleRefund.fromJson({
      'id': 'r1',
      'business_id': 'b',
      'sale_id': 's1',
      'total_usd': 2,
      'exchange_rate_used': 89500,
      'refund_method': 'whish',
      'created_at': '2026-12-08T10:00:00Z',
    });
    expect(refund.inventoryId, isNull);
    expect(refund.cashUsd, 0);
    expect(refund.cashLbp, 0);
    expect(refund.reason, isNull);
    expect(refund.returnPeriodOverridden, isFalse);
  });

  test('SaleRefundItem JSON round trip', () {
    final json = {
      'id': 'ri1',
      'refund_id': 'r1',
      'sale_item_id': 'si1',
      'product_id': 'p1',
      'product_name_snapshot': 'Cola',
      'quantity': 3,
      'unit_price_usd': 4.5,
      'subtotal_usd': 13.5,
      'cost_price_usd_snapshot': 3.0,
      'restocked': false,
    };
    expect(SaleRefundItem.fromJson(json).toJson(), json);
  });

  test('SaleRefundItem allows a deleted product and unknown cost', () {
    final item = SaleRefundItem.fromJson({
      'id': 'ri1',
      'refund_id': 'r1',
      'sale_item_id': 'si1',
      'product_id': null,
      'product_name_snapshot': 'Old item',
      'quantity': 1,
      'unit_price_usd': 2,
      'subtotal_usd': 2,
    });
    expect(item.productId, isNull);
    expect(item.costPriceUsdSnapshot, isNull);
    expect(item.restocked, isTrue);
  });
}
