import '../models/sale.dart';
import 'formatters.dart';

// How a sale's payment is worded, shared by checkout and receipts.

String _usd(double usd, {bool whole = false}) =>
    whole && usd == usd.roundToDouble()
    ? '\$${usd.toStringAsFixed(0)}'
    : '\$${usd.toStringAsFixed(2)}';

double _cents(double usd) => (usd * 100).roundToDouble() / 100;

/// Notes handed over, e.g. "$10.00 + LBP 400,000". USD shows when there is
/// any, or when nothing was received in LBP.
String receivedLabel(double usd, double lbp) => [
  if (usd > 0 || lbp <= 0) _usd(usd),
  if (lbp > 0) 'LBP ${formatLbpFull(lbp)}',
].join(' + ');

/// Change given, e.g. "LBP 580,000", "$6.50" or "$6 + LBP 44,000". Whole
/// dollars drop the cents when LBP is also given (Mixed change). Empty when
/// there is no change.
String changeLabel(double usd, double lbp) => [
  if (usd > 0) _usd(usd, whole: lbp > 0),
  if (lbp > 0) 'LBP ${formatLbpFull(lbp)}',
].join(' + ');

/// Extra receipt lines describing how [sale] was paid: the card and cash
/// parts of a split sale, and what was received and given back when there
/// was change. Empty when there's nothing to add (older sales, card sales,
/// exact cash).
List<({String label, String value})> paymentDetailLines(Sale sale) {
  final lines = <({String label, String value})>[];
  final card = sale.cardUsd;
  if (sale.paymentType == 'split' && card != null) {
    lines.add((label: 'Card', value: _usd(card)));
    lines.add((label: 'Cash', value: _usd(_cents(sale.totalUsd - card))));
  }
  final changeUsd = sale.changeUsd ?? 0;
  final changeLbp = sale.changeLbp ?? 0;
  if (changeUsd > 0 || changeLbp > 0) {
    lines.add((
      label: 'Received',
      value: receivedLabel(
        sale.cashReceivedUsd ?? 0,
        sale.cashReceivedLbp ?? 0,
      ),
    ));
    lines.add((label: 'Change', value: changeLabel(changeUsd, changeLbp)));
  }
  return lines;
}
