import '../models/refund.dart';
import 'formatters.dart';
import 'refund_money.dart';

/// Plain-text refund receipt sent over WhatsApp.
///
/// Times are shown in the device's local time zone. [soldAt] is when the
/// original sale was made.
String buildRefundMessage({
  required SaleRefund refund,
  required DateTime soldAt,
  required String businessName,
}) {
  final at = refund.createdAt.toLocal();
  final cash = CashSplit(usd: refund.cashUsd, lbp: refund.cashLbp);

  final buffer = StringBuffer();
  buffer.writeln('↩️ *Refund from $businessName*');
  buffer.writeln();
  buffer.writeln('📅 ${formatDateDayMonYear(at)} - ${formatTime12h(at)}');
  buffer.writeln(
    'For your purchase on ${formatDateDayMonYear(soldAt.toLocal())}',
  );
  buffer.writeln();

  for (final item in refund.items ?? const <SaleRefundItem>[]) {
    final unitPrice = item.unitPriceUsd.toStringAsFixed(2);
    final lineTotal = item.subtotalUsd.toStringAsFixed(2);
    buffer.writeln(
      '${item.quantity} x ${item.productNameSnapshot}  –  \$$unitPrice  =  '
      '\$$lineTotal',
    );
  }

  buffer.writeln();
  buffer.writeln('💵 *Refunded: \$${refund.totalUsd.toStringAsFixed(2)}*');
  buffer.writeln(
    '💳 Money back: ${refundMoneyLabel(refund.refundMethod, refund.totalUsd, cash)}',
  );
  if (refund.reason != null) buffer.writeln('📝 Reason: ${refund.reason}');
  buffer.writeln();
  buffer.write('We hope to see you again! 🙏');

  return buffer.toString();
}
