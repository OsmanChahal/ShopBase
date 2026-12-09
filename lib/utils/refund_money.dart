import '../models/refund.dart';
import 'formatters.dart';

/// How cash is handed back for a refund.
enum CashCurrency { usd, lbp, mixed }

/// The cash given back: a USD part and an LBP part.
class CashSplit {
  final double usd;
  final double lbp;

  const CashSplit({required this.usd, required this.lbp});

  @override
  bool operator ==(Object other) =>
      other is CashSplit && other.usd == usd && other.lbp == lbp;

  @override
  int get hashCode => Object.hash(usd, lbp);

  @override
  String toString() => 'CashSplit(usd: $usd, lbp: $lbp)';
}

/// Splits a refund of [totalUsd] into the cash to hand back.
///
/// LBP uses [rate] (the sale's rate) and is rounded to the whole pound only,
/// never to notes. For [CashCurrency.mixed], [mixedUsd] is the USD part
/// (kept between 0 and the total) and the rest is given in LBP.
CashSplit cashSplit({
  required double totalUsd,
  required double rate,
  required CashCurrency currency,
  double mixedUsd = 0,
}) {
  switch (currency) {
    case CashCurrency.usd:
      return CashSplit(usd: totalUsd, lbp: 0);
    case CashCurrency.lbp:
      return CashSplit(usd: 0, lbp: (totalUsd * rate).roundToDouble());
    case CashCurrency.mixed:
      final usd = mixedUsd.clamp(0.0, totalUsd);
      final restUsd = _cents(totalUsd - usd);
      return CashSplit(usd: usd, lbp: (restUsd * rate).roundToDouble());
  }
}

/// Error text for the USD part of a mixed refund, or null when it's valid.
String? mixedUsdError(double? mixedUsd, double totalUsd) {
  if (mixedUsd == null || mixedUsd < 0) return 'Enter an amount';
  if (_cents(mixedUsd) > _cents(totalUsd)) return 'More than the refund total';
  return null;
}

/// Refund total for the chosen lines: each line rounded to the cent, as the
/// refund is stored.
double refundLinesTotal(Iterable<({double unitPriceUsd, int quantity})> lines) {
  var total = 0.0;
  for (final l in lines) {
    total += _cents(l.unitPriceUsd * l.quantity);
  }
  return _cents(total);
}

/// Money back as one line, e.g. "Cash: $10.00 + LBP 492,250".
String refundMoneyLabel(String method, double totalUsd, CashSplit cash) {
  if (method == RefundMethod.whish) {
    return 'Whish: \$${totalUsd.toStringAsFixed(2)}';
  }
  final parts = [
    if (cash.usd > 0 || cash.lbp == 0) '\$${cash.usd.toStringAsFixed(2)}',
    if (cash.lbp > 0) 'LBP ${formatLbpFull(cash.lbp)}',
  ];
  return 'Cash: ${parts.join(' + ')}';
}

double _cents(double usd) => (usd * 100).roundToDouble() / 100;
