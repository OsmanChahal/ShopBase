part of '../cart_panel.dart';

/// Formats an LBP field with thousands separators as the cashier types
/// ("1500000" -> "1,500,000"). Digits only.
class _LbpThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final text = formatLbpFull(double.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

double? _parseUsd(String text) =>
    text.trim().isEmpty ? null : double.tryParse(text.trim());

double? _parseLbp(String text) {
  final digits = text.replaceAll(',', '').trim();
  return digits.isEmpty ? null : double.tryParse(digits);
}

/// Sheet for the cash part of a sale (and the card part of a split): what the
/// customer handed over, in USD and/or LBP, and the change. Values go to the
/// cart's providers as the cashier types; "Done" just closes the sheet.
class _CashPaymentSheet extends ConsumerStatefulWidget {
  const _CashPaymentSheet();

  @override
  ConsumerState<_CashPaymentSheet> createState() => _CashPaymentSheetState();
}

class _CashPaymentSheetState extends ConsumerState<_CashPaymentSheet> {
  late final TextEditingController _card;
  late final TextEditingController _usd;
  late final TextEditingController _lbp;

  @override
  void initState() {
    super.initState();
    final card = ref.read(cardAmountProvider);
    final tender = ref.read(cashTenderProvider);
    _card = TextEditingController(text: card?.toStringAsFixed(2) ?? '');
    _usd = TextEditingController(
      text: tender != null && tender.usd > 0
          ? tender.usd.toStringAsFixed(2)
          : '',
    );
    _lbp = TextEditingController(
      text: tender != null && tender.lbp > 0 ? formatLbpFull(tender.lbp) : '',
    );
  }

  @override
  void dispose() {
    _card.dispose();
    _usd.dispose();
    _lbp.dispose();
    super.dispose();
  }

  void _onCardChanged(String text) {
    ref.read(cardAmountProvider.notifier).state = _parseUsd(text);
  }

  /// Both fields empty = "Exact".
  void _onTenderChanged() {
    final usd = _parseUsd(_usd.text);
    final lbp = _parseLbp(_lbp.text);
    ref.read(cashTenderProvider.notifier).state = usd == null && lbp == null
        ? null
        : CashTender(usd: usd ?? 0, lbp: lbp ?? 0);
  }

  void _clearTender() {
    _usd.clear();
    _lbp.clear();
    ref.read(cashTenderProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = ref.watch(cartPaymentProvider);
    final tender = ref.watch(cashTenderProvider);
    final mode = ref.watch(changeModeProvider);
    final display = ref.watch(currencyDisplayProvider);
    final l = AppLocalizations.of(context);
    final isSplit = p.paymentType == 'split';
    final showCash = !isSplit || p.splitError == null;
    final hasOverpaid =
        tender != null &&
        !p.cash.isShort &&
        (p.cash.changeUsd > 0 || p.cash.changeLbp > 0 || p.cash.keptLbp > 0);
    final segmentStyle = SegmentedButton.styleFrom(
      selectedBackgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
      selectedForegroundColor: theme.colorScheme.primary,
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isSplit ? l.checkoutSplitTitle : l.checkoutCashTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),

              if (isSplit) ...[
                TextField(
                  key: const Key('payment-card-amount'),
                  controller: _card,
                  autofocus: _card.text.isEmpty,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  onChanged: _onCardChanged,
                  decoration: InputDecoration(
                    labelText: l.checkoutCardAmount,
                    prefixText: '\$ ',
                    border: const OutlineInputBorder(),
                    errorText: _card.text.isEmpty || p.splitError == null
                        ? null
                        : splitCardErrorText(l, p.splitError!),
                    errorMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (showCash) ...[
                Text(
                  l.checkoutCashDue(
                    _usdLabel(p.cashDueUsd),
                    lbpText(l, p.cash.cashDueLbp),
                  ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.checkoutCustomerPaid,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    if (tender != null)
                      TextButton(
                        onPressed: _clearTender,
                        child: Text(l.cartClear),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                TextField(
                  key: const Key('payment-usd'),
                  controller: _usd,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  onChanged: (_) => _onTenderChanged(),
                  decoration: InputDecoration(
                    labelText: l.currencyUsd,
                    prefixText: '\$ ',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('payment-lbp'),
                  controller: _lbp,
                  keyboardType: TextInputType.number,
                  inputFormatters: [_LbpThousandsFormatter()],
                  onChanged: (_) => _onTenderChanged(),
                  decoration: InputDecoration(
                    labelText: l.currencyLbp,
                    prefixText: l.checkoutLbpPrefix,
                    border: const OutlineInputBorder(),
                  ),
                ),

                if (hasOverpaid) ...[
                  const SizedBox(height: 16),
                  Text(
                    l.checkoutGiveChangeIn,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ChangeMode>(
                    segments: [
                      ButtonSegment(
                        value: ChangeMode.usd,
                        label: Text(l.currencyUsd),
                      ),
                      ButtonSegment(
                        value: ChangeMode.lbp,
                        label: Text(l.currencyLbp),
                      ),
                      ButtonSegment(
                        value: ChangeMode.mixed,
                        label: Text(l.checkoutMixed),
                      ),
                    ],
                    selected: {mode},
                    onSelectionChanged: (v) =>
                        ref.read(changeModeProvider.notifier).state = v.first,
                    style: segmentStyle,
                  ),
                ],

                const SizedBox(height: 16),
                _ResultBox(payment: p, tender: tender, display: display),
              ],

              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(l.checkoutDone),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Change / still due / exact, in a tinted box.
class _ResultBox extends StatelessWidget {
  final CartPayment payment;
  final CashTender? tender;
  final String display;

  const _ResultBox({
    required this.payment,
    required this.tender,
    required this.display,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final cash = payment.cash;
    final String text;
    final Color color;
    if (tender == null) {
      text = l.checkoutExact(currencyWord(l, display));
      color = theme.colorScheme.primary;
    } else if (cash.isShort) {
      text = _stillDueLabel(l, payment);
      color = theme.colorScheme.error;
    } else {
      final change = _changeLabel(l, cash);
      text = change.isEmpty ? l.checkoutNoChange : l.checkoutChangeIs(change);
      // Darker than AppColors.statusSuccess so the text keeps 4.5:1
      // contrast on its light tint (WCAG AA).
      color = const Color(0xFF15803D);
    }

    return Container(
      key: const Key('payment-result'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (tender != null && !cash.isShort && cash.keptLbp > 0) ...[
            const SizedBox(height: 4),
            Text(
              l.checkoutKeptFromRounding(lbpText(l, cash.keptLbp)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
