import 'package:crm_pos/models/refund.dart';
import 'package:crm_pos/utils/refund_message.dart';
import 'package:flutter_test/flutter_test.dart';

const rate = 89500.0;

SaleRefundItem item(
  String name,
  int qty,
  double price, {
  bool restocked = true,
}) => SaleRefundItem(
  id: 'i-$name',
  refundId: 'r1',
  saleItemId: 's-$name',
  productNameSnapshot: name,
  quantity: qty,
  unitPriceUsd: price,
  subtotalUsd: qty * price,
  restocked: restocked,
);

SaleRefund refund({
  String method = RefundMethod.cash,
  double totalUsd = 9,
  double cashUsd = 0,
  double cashLbp = 0,
  String? reason,
  List<SaleRefundItem>? items,
}) => SaleRefund(
  id: 'r1',
  businessId: 'b',
  saleId: 's1',
  totalUsd: totalUsd,
  exchangeRateUsed: rate,
  refundMethod: method,
  cashUsd: cashUsd,
  cashLbp: cashLbp,
  reason: reason,
  // Local times so the test does not depend on the time zone.
  createdAt: DateTime(2026, 12, 9, 15, 42),
  items: items ?? [item('Cola', 2, 4.5)],
);

void main() {
  final soldAt = DateTime(2026, 12, 5, 10, 0);

  test('mixed cash refund with a reason, full text', () {
    final text = buildRefundMessage(
      refund: refund(cashUsd: 5, cashLbp: 358000, reason: 'Damaged / faulty'),
      soldAt: soldAt,
      businessName: 'Shop',
    );
    expect(
      text,
      '↩️ *Refund from Shop*\n'
      '\n'
      '📅 9 Dec 2026 - 3:42 PM\n'
      'For your purchase on 5 Dec 2026\n'
      '\n'
      '2 x Cola  –  \$4.50  =  \$9.00\n'
      '\n'
      '💵 *Refunded: \$9.00*\n'
      '💳 Money back: Cash: \$5.00 + LBP 358,000\n'
      '📝 Reason: Damaged / faulty\n'
      '\n'
      'We hope to see you again! 🙏',
    );
  });

  test('no reason line without a reason', () {
    final text = buildRefundMessage(
      refund: refund(cashUsd: 9),
      soldAt: soldAt,
      businessName: 'Shop',
    );
    expect(text, isNot(contains('Reason')));
    expect(text, contains('💳 Money back: Cash: \$9.00\n'));
  });

  test('LBP only and Whish money back', () {
    expect(
      buildRefundMessage(
        refund: refund(cashLbp: 805500),
        soldAt: soldAt,
        businessName: 'Shop',
      ),
      contains('💳 Money back: Cash: LBP 805,500\n'),
    );
    expect(
      buildRefundMessage(
        refund: refund(method: RefundMethod.whish),
        soldAt: soldAt,
        businessName: 'Shop',
      ),
      contains('💳 Money back: Whish: \$9.00\n'),
    );
  });

  test('one line per returned item', () {
    final text = buildRefundMessage(
      refund: refund(
        totalUsd: 11,
        items: [item('Cola', 2, 4.5), item('Chips', 1, 2, restocked: false)],
      ),
      soldAt: soldAt,
      businessName: 'Shop',
    );
    expect(text, contains('2 x Cola  –  \$4.50  =  \$9.00\n'));
    expect(text, contains('1 x Chips  –  \$2.00  =  \$2.00\n'));
    expect(text, contains('💵 *Refunded: \$11.00*'));
  });
}
