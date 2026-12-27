import '../l10n/app_localizations.dart';
import '../models/sale.dart';
import 'formatters.dart';
import 'payment_labels.dart';

/// Plain-text receipt sent over WhatsApp after checkout.
///
/// Times are shown in the device's local time zone. Items come from
/// [Sale.items]; a sale without loaded items produces a receipt with no lines.
/// The payment detail lines are in [l]'s language (the rest of the message
/// is translated with the receipt screen).
String buildReceiptMessage({
  required AppLocalizations l,
  required Sale sale,
  required String businessName,
}) {
  final items = sale.items ?? [];
  final localTime = sale.createdAt.toLocal();

  final dateStr = formatDateDayMonYear(localTime);
  final timeStr = formatTime12h(localTime);
  final paymentLabel = paymentTypeLabel(sale.paymentType);

  final buffer = StringBuffer();
  buffer.writeln('🧾 *Receipt from $businessName*');
  buffer.writeln();
  buffer.writeln('📅 $dateStr - $timeStr');
  buffer.writeln();

  for (final item in items) {
    final unitPrice = item.unitPriceUsd.toStringAsFixed(2);
    final lineTotal = item.subtotalUsd.toStringAsFixed(2);
    buffer.writeln(
        '${item.quantity} x ${item.productNameSnapshot}  –  \$$unitPrice  =  \$$lineTotal');
  }

  buffer.writeln();
  buffer.writeln(
      '💵 *Total: \$${sale.totalUsd.toStringAsFixed(2)}*  (LBP ${formatLbpFull(sale.totalLbp)})');
  buffer.writeln('💳 Payment: $paymentLabel');
  // Card/cash parts, then received/change, two per line.
  final details = paymentDetailLines(l, sale);
  for (var i = 0; i < details.length; i += 2) {
    buffer.writeln(
      '   ${details.skip(i).take(2).map((d) => '${d.label}: ${d.value}').join(' · ')}',
    );
  }
  buffer.writeln();
  buffer.write('Thank you for your purchase! 🙏');

  return buffer.toString();
}
