import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/local_refund_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/refund.dart';
import '../models/sale.dart';
import '../providers/auth_provider.dart';
import '../providers/refund_provider.dart';
import '../utils/error_text.dart';
import '../utils/formatters.dart';
import '../utils/money_text.dart';
import '../utils/refund_money.dart';
import '../utils/refund_reasons.dart';
import 'receipt_screen.dart';
import 'refund/refund_review_sheet.dart';

/// Return items of a sale and give money back. Once recorded, it is replaced
/// by the refund receipt.
class RefundScreen extends ConsumerStatefulWidget {
  final Sale sale;

  const RefundScreen({super.key, required this.sale});

  @override
  ConsumerState<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends ConsumerState<RefundScreen> {
  final Map<String, int> _qty = {};
  final Map<String, bool> _restock = {};
  bool _overridden = false;
  String? _reasonChip;
  final _otherReason = TextEditingController();
  String _method = RefundMethod.cash;
  CashCurrency _currency = CashCurrency.usd;
  final _mixedUsd = TextEditingController();

  @override
  void dispose() {
    _otherReason.dispose();
    _mixedUsd.dispose();
    super.dispose();
  }

  bool _canChange(RefundableLine l) => l.withinPeriod || _overridden;

  List<RefundableLine> _selected(SaleRefundState s) =>
      s.lines.where((l) => (_qty[l.item.id] ?? 0) > 0).toList();

  double _total(SaleRefundState s) => refundLinesTotal([
    for (final l in _selected(s))
      (unitPriceUsd: l.item.unitPriceUsd, quantity: _qty[l.item.id]!),
  ]);

  AppLocalizations get _l => AppLocalizations.of(context);

  double? get _mixedValue => double.tryParse(_mixedUsd.text.trim());

  String? _mixedErrorText(double total) {
    final error = mixedUsdError(_mixedValue, total);
    return error == null ? null : mixedUsdErrorText(_l, error);
  }

  CashSplit _cash(SaleRefundState s, double total) => cashSplit(
    totalUsd: total,
    rate: s.rate,
    currency: _currency,
    mixedUsd: _mixedValue ?? 0,
  );

  String? get _reason {
    if (_reasonChip == null) return null;
    if (_reasonChip != refundReasonOther) return _reasonChip;
    final text = _otherReason.text.trim();
    return text.isEmpty ? null : text;
  }

  bool _canReview(SaleRefundState s, double total) {
    if (_selected(s).isEmpty) return false;
    if (_method == RefundMethod.cash && _currency == CashCurrency.mixed) {
      return mixedUsdError(_mixedValue, total) == null;
    }
    return true;
  }

  Future<void> _confirmOverride() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(_l.refundOverrideTitle),
        content: Text(_l.refundOverrideBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(_l.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(_l.refundAllow),
          ),
        ],
      ),
    );
    if (ok == true && mounted) setState(() => _overridden = true);
  }

  Future<void> _review(SaleRefundState s) async {
    final total = _total(s);
    final selected = _selected(s);
    bool restock(RefundableLine l) =>
        l.item.productId.isNotEmpty && (_restock[l.item.id] ?? true);
    final draft = RefundDraft(
      saleId: s.saleId,
      lines: [
        for (final l in selected)
          RefundLineInput(
            saleItemId: l.item.id,
            quantity: _qty[l.item.id]!,
            restock: restock(l),
          ),
      ],
      display: [
        for (final l in selected)
          (
            name: l.item.productNameSnapshot,
            quantity: _qty[l.item.id]!,
            subtotalUsd: refundLinesTotal([
              (unitPriceUsd: l.item.unitPriceUsd, quantity: _qty[l.item.id]!),
            ]),
            restock: restock(l),
          ),
      ],
      totalUsd: total,
      method: _method,
      cash: _method == RefundMethod.cash
          ? _cash(s, total)
          : const CashSplit(usd: 0, lbp: 0),
      reason: _reason,
      overridden: selected.any((l) => !l.withinPeriod),
    );
    final id = await showRefundReviewSheet(context, draft);
    if (id == null || !mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RefundReceiptScreen(
          sale: widget.sale,
          refundId: id,
          justRecorded: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(saleRefundStateProvider(widget.sale.id));
    return Scaffold(
      appBar: AppBar(title: Text(_l.refundTitle)),
      body: async.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (e, _) => _Message(
          text: errorText(e),
          action: TextButton(
            onPressed: () =>
                ref.invalidate(saleRefundStateProvider(widget.sale.id)),
            child: Text(_l.commonRetry),
          ),
        ),
        data: (s) {
          if (s == null) {
            return _Message(text: _l.refundSaleNotOnPhone);
          }
          if (s.fullyRefunded) {
            return _Message(text: _l.refundAllRefunded);
          }
          return _content(s);
        },
      ),
    );
  }

  Widget _content(SaleRefundState s) {
    final theme = Theme.of(context);
    final isAdmin = ref.watch(isAdminProvider);
    final total = _total(s);
    // With the keyboard open there's little room: the total and Review
    // button scroll with the list instead of staying pinned.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 16),
            children: [
              if (widget.sale.paymentType == 'credit')
                _Banner(
                  icon: Icons.info_outline,
                  text: _l.refundCreditWarning,
                  color: theme.colorScheme.secondaryContainer,
                  onColor: theme.colorScheme.onSecondaryContainer,
                ),
              if (s.anyBlockedByPeriod)
                _Banner(
                  icon: Icons.event_busy_outlined,
                  text: _overridden
                      ? _l.refundOverrideOn
                      : isAdmin
                      ? _l.refundPastPeriod
                      : _l.refundPastPeriodAskOwner,
                  color: theme.colorScheme.errorContainer,
                  onColor: theme.colorScheme.onErrorContainer,
                  action: isAdmin && !_overridden
                      ? TextButton(
                          onPressed: _confirmOverride,
                          child: Text(_l.refundOverride),
                        )
                      : null,
                ),
              _sectionTitle(_l.refundItems),
              for (final l in s.lines) _itemRow(l),
              const SizedBox(height: 8),
              _sectionTitle(_l.refundReasonOptional),
              _reasonChips(),
              const SizedBox(height: 8),
              _sectionTitle(_l.refundMoneyBack),
              _moneyBack(s, total),
              if (keyboardOpen) ...[
                const SizedBox(height: 16),
                _bottomBar(s, total, pinned: false),
              ],
            ],
          ),
        ),
        if (!keyboardOpen) _bottomBar(s, total),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 12, bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _periodText(RefundableLine l) {
    final deadline = l.deadline;
    if (deadline == null) return _l.refundNotReturnable;
    final date = formatDateDayMonYear(_l, deadline);
    return l.withinPeriod
        ? _l.refundReturnBy(date)
        : _l.refundPeriodEnded(date);
  }

  Widget _itemRow(RefundableLine l) {
    final theme = Theme.of(context);
    final id = l.item.id;
    final qty = _qty[id] ?? 0;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final enabled = l.left > 0 && _canChange(l);
    final productDeleted = l.item.productId.isEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.item.productNameSnapshot,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: l.left > 0 ? null : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              _l.refundSold(
                '\$${l.item.unitPriceUsd.toStringAsFixed(2)}',
                l.item.quantity,
              ),
              style: muted,
            ),
            if (l.refunded > 0)
              Text(
                l.left > 0
                    ? _l.refundAlreadyReturned(l.refunded)
                    : _l.refundAllReturned,
                style: muted,
              ),
            if (l.left > 0)
              Text(
                _periodText(l),
                style: muted?.copyWith(
                  color: l.withinPeriod ? null : theme.colorScheme.error,
                ),
              ),
            if (l.left > 0)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: Key('refund-remove-$id'),
                        tooltip: _l.refundRemoveOne,
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: enabled && qty > 0
                            ? () => setState(() => _qty[id] = qty - 1)
                            : null,
                      ),
                      Text(
                        '$qty / ${l.left}',
                        key: Key('refund-qty-$id'),
                        style: theme.textTheme.titleMedium,
                      ),
                      IconButton(
                        key: Key('refund-add-$id'),
                        tooltip: _l.refundAddOne,
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: enabled && qty < l.left
                            ? () => setState(() => _qty[id] = qty + 1)
                            : null,
                      ),
                    ],
                  ),
                  if (qty > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            productDeleted
                                ? _l.refundProductDeleted
                                : _l.refundBackToStock,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Switch.adaptive(
                          key: Key('refund-restock-$id'),
                          value: !productDeleted && (_restock[id] ?? true),
                          onChanged: productDeleted
                              ? null
                              : (v) => setState(() => _restock[id] = v),
                        ),
                      ],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _reasonChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final r in refundReasons)
              ChoiceChip(
                label: Text(refundReasonLabel(_l, r)),
                selected: _reasonChip == r,
                onSelected: (on) => setState(() => _reasonChip = on ? r : null),
              ),
          ],
        ),
        if (_reasonChip == refundReasonOther)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextField(
              key: const Key('refund-other-reason'),
              controller: _otherReason,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _l.refundReason,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
      ],
    );
  }

  Widget _moneyBack(SaleRefundState s, double total) {
    final theme = Theme.of(context);
    final segmentStyle = SegmentedButton.styleFrom(
      selectedBackgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
      selectedForegroundColor: theme.colorScheme.primary,
    );
    final cash = _cash(s, total);
    final info = theme.textTheme.bodyMedium;
    final rateText = _l.refundRateAt(formatLbpFull(s.rate));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<String>(
          segments: [
            ButtonSegment(
              value: RefundMethod.cash,
              label: Text(_l.paymentCash),
              icon: const Icon(Icons.payments_outlined, size: 18),
            ),
            // Whish is a payment app; its name stays as it is.
            const ButtonSegment(
              value: RefundMethod.whish,
              label: Text('Whish'),
              icon: Icon(Icons.phone_iphone, size: 18),
            ),
          ],
          selected: {_method},
          onSelectionChanged: (v) => setState(() => _method = v.first),
          style: segmentStyle,
        ),
        const SizedBox(height: 12),
        if (_method == RefundMethod.whish)
          Text(_l.refundWhishInfo('\$${total.toStringAsFixed(2)}'), style: info)
        else ...[
          SegmentedButton<CashCurrency>(
            segments: [
              ButtonSegment(
                value: CashCurrency.usd,
                label: Text(_l.currencyUsd),
              ),
              ButtonSegment(
                value: CashCurrency.lbp,
                label: Text(_l.currencyLbp),
              ),
              ButtonSegment(
                value: CashCurrency.mixed,
                label: Text(_l.checkoutMixed),
              ),
            ],
            selected: {_currency},
            onSelectionChanged: (v) => setState(() => _currency = v.first),
            style: segmentStyle,
          ),
          const SizedBox(height: 12),
          if (_currency == CashCurrency.usd)
            Text(
              _l.refundGive('\$${cash.usd.toStringAsFixed(2)}'),
              style: info,
            ),
          if (_currency == CashCurrency.lbp)
            Text(
              _l.refundGiveAtRate(lbpText(_l, cash.lbp), rateText),
              style: info,
            ),
          if (_currency == CashCurrency.mixed) ...[
            TextField(
              key: const Key('refund-mixed-usd'),
              controller: _mixedUsd,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _l.refundUsdPart,
                prefixText: '\$ ',
                border: const OutlineInputBorder(),
                errorText: _mixedUsd.text.isEmpty
                    ? null
                    : _mixedErrorText(total),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _l.refundPlusAtRate(lbpText(_l, cash.lbp), rateText),
              style: info,
            ),
          ],
        ],
      ],
    );
  }

  Widget _bottomBar(SaleRefundState s, double total, {bool pinned = true}) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      elevation: pinned ? 8 : 0,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: pinned
              ? const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12)
              : EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(_l.refundTotal, style: theme.textTheme.titleMedium),
                  Text(
                    '\$${total.toStringAsFixed(2)}',
                    key: const Key('refund-total'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _canReview(s, total) ? () => _review(s) : null,
                child: Text(_l.refundReview),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A centred message with an optional action (empty / error states).
class _Message extends StatelessWidget {
  final String text;
  final Widget? action;

  const _Message({required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}

/// A coloured notice above the items, with an optional button.
class _Banner extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color onColor;
  final Widget? action;

  const _Banner({
    required this.icon,
    required this.text,
    required this.color,
    required this.onColor,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: onColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(color: onColor),
                ),
              ),
            ],
          ),
          if (action != null)
            Align(alignment: AlignmentDirectional.centerEnd, child: action),
        ],
      ),
    );
  }
}
