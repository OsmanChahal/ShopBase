import '../l10n/app_localizations.dart';
import '../models/refund.dart';
import 'formatters.dart';
import 'money_text.dart';
import 'refund_money.dart';
import 'refund_reasons.dart';

/// Plain-text refund receipt sent over WhatsApp.
///
/// Times are shown in the device's local time zone. [soldAt] is when the
/// original sale was made. The words are in [l]'s language.
String buildRefundMessage({
  required AppLocalizations l,
  required SaleRefund refund,
  required DateTime soldAt,
  required String businessName,
}) {
  final at = refund.createdAt.toLocal();
  final cash = CashSplit(usd: refund.cashUsd, lbp: refund.cashLbp);

  final buffer = StringBuffer();
  buffer.writeln(l.whatsappRefundFrom(businessName));
  buffer.writeln();
  buffer.writeln('📅 ${formatDateDayMonYear(l, at)} - ${formatTime12h(l, at)}');
  buffer.writeln(
    l.whatsappForPurchase(formatDateDayMonYear(l, soldAt.toLocal())),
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
  buffer.writeln(
    l.whatsappRefunded(
      isolateAmount(l, '\$${refund.totalUsd.toStringAsFixed(2)}'),
    ),
  );
  buffer.writeln(
    l.whatsappMoneyBack(
      refundMoneyLabel(l, refund.refundMethod, refund.totalUsd, cash),
    ),
  );
  final reason = refund.reason;
  if (reason != null) {
    buffer.writeln(l.whatsappReason(refundReasonLabel(l, reason)));
  }
  buffer.writeln();
  buffer.write(l.whatsappSeeYou);

  return buffer.toString();
}
