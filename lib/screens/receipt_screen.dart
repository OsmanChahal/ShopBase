import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../constants/permissions.dart';
import '../l10n/app_localizations.dart';
import '../models/refund.dart';
import '../models/sale.dart';
import '../providers/auth_provider.dart';
import '../providers/refund_provider.dart';
import '../services/whatsapp_service.dart';
import '../utils/formatters.dart';
import '../utils/money_text.dart';
import '../utils/payment_labels.dart';
import '../utils/phone.dart';
import '../utils/error_text.dart';
import '../utils/receipt_message.dart';
import '../utils/refund_message.dart';
import '../utils/refund_money.dart';
import '../utils/refund_reasons.dart';
import '../widgets/payment_type_chip.dart';
import 'refund_screen.dart';
import '../widgets/ltr_text.dart';

part 'refund/refund_receipt_screen.dart';

class ReceiptScreen extends ConsumerStatefulWidget {
  final Sale sale;
  final bool isFromCheckout; // true = just completed, show "New Sale" button
  /// Business name — forwarded from checkout for the WhatsApp message header.
  final String? businessName;
  /// Only set from checkout. Controls share button visibility and message.
  final String? customerName;
  final String? customerPhone;

  const ReceiptScreen({
    super.key,
    required this.sale,
    this.isFromCheckout = false,
    this.businessName,
    this.customerName,
    this.customerPhone,
  });

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  bool _isOpening = false;

  /// Show the WhatsApp share button only when:
  /// - This is a fresh checkout (not viewing a historical receipt)
  /// - A customer was connected
  /// - That customer has a phone number on file
  bool get _showShareButton =>
      widget.isFromCheckout &&
      widget.customerPhone != null &&
      widget.customerPhone!.isNotEmpty;

  /// Strips all non-digit characters — produces the digits-only international
  /// number required by wa.me (e.g. "96170123456").
  String get _cleanedPhone =>
      digitsOnly(widget.customerPhone ?? '');

  /// Builds the plain-text WhatsApp receipt message from the sale data.
  String _buildReceiptMessage() {
    final business = ref.read(currentBusinessProvider);
    return buildReceiptMessage(
      l: AppLocalizations.of(context),
      sale: widget.sale,
      businessName: widget.businessName ??
          business?.name ??
          AppLocalizations.of(context).receiptOurStore,
    );
  }

  Future<void> _openWhatsApp() async {
    final phone = _cleanedPhone;
    if (phone.isEmpty) return;

    setState(() => _isOpening = true);

    try {
      final message = _buildReceiptMessage();
      final uri = buildWhatsAppUri(phone, text: message);

      final launched = await launchWhatsApp(uri);

      if (!launched && mounted) {
        _showLaunchFailed();
      }
    } catch (e) {
      if (mounted) {
        _showLaunchFailed();
      }
    } finally {
      if (mounted) setState(() => _isOpening = false);
    }
    // After WhatsApp opens (or fails), owner stays on this screen.
  }

  void _showLaunchFailed() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).whatsappOpenFailed),
      ),
    );
  }

  /// Show "Refund / Return" only for a past sale on this phone that still
  /// has something to return, to users allowed to refund.
  bool _showRefundButton() {
    if (widget.isFromCheckout) return false;
    if (!ref.watch(hasPermissionProvider(Permissions.processRefunds))) {
      return false;
    }
    final state = ref.watch(saleRefundStateProvider(widget.sale.id)).valueOrNull;
    return state != null && !state.fullyRefunded;
  }

  /// Opens the refund screen; it shows its own refund receipt when done.
  void _openRefund() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RefundScreen(sale: widget.sale)),
    );
  }

  void _openRefundReceipt(String refundId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            RefundReceiptScreen(sale: widget.sale, refundId: refundId),
      ),
    );
  }

  /// Refunds of this sale and the net total, inside the receipt card.
  /// Nothing when the sale has no refunds.
  List<Widget> _refundsSection(ThemeData theme) {
    // A sale that was just made has no refunds.
    if (widget.isFromCheckout) return const [];
    final state =
        ref.watch(saleRefundStateProvider(widget.sale.id)).valueOrNull;
    if (state == null || state.refunds.isEmpty) return const [];
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
    );
    final l = AppLocalizations.of(context);
    final netUsd = widget.sale.totalUsd - state.refundedUsd;
    final netLbp =
        widget.sale.totalLbp - state.refundedUsd * widget.sale.exchangeRateUsed;

    return [
      const SizedBox(height: 16),
      _DashedDivider(color: theme.colorScheme.outlineVariant),
      const SizedBox(height: 12),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          l.receiptRefundsHeader,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            letterSpacing: 2,
          ),
        ),
      ),
      const SizedBox(height: 4),
      for (final r in state.refunds)
        InkWell(
          onTap: () => _openRefundReceipt(r.id),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.receiptRefundLine(
                          formatDateDayMonYear(l, r.createdAt.toLocal()),
                          formatTime12h(l, r.createdAt.toLocal()),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        [
                          for (final i in r.items ?? const <SaleRefundItem>[])
                            '${i.quantity} × ${i.productNameSnapshot}',
                        ].join(', '),
                        style: muted,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        refundMoneyLabel(
                          l,
                          r.refundMethod,
                          r.totalUsd,
                          CashSplit(usd: r.cashUsd, lbp: r.cashLbp),
                        ),
                        style: muted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: LtrText(
                      '−\$${r.totalUsd.toStringAsFixed(2)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 8),
      _TotalLine(
        label: l.receiptNetUsd,
        labelStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        value: '\$${netUsd.toStringAsFixed(2)}',
        valueStyle: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.primary,
        ),
      ),
      const SizedBox(height: 4),
      _TotalLine(
        label: l.receiptNetLbp,
        labelStyle: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        value: lbpText(l, netLbp),
        valueStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final business = ref.watch(currentBusinessProvider);
    final items = widget.sale.items ?? [];
    final localTime = widget.sale.createdAt.toLocal();
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isFromCheckout ? l.receiptTitleComplete : l.receiptTitle,
        ),
        automaticallyImplyLeading: !widget.isFromCheckout,
        leading: widget.isFromCheckout
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Success icon (only on fresh checkout)
            if (widget.isFromCheckout) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFF0FDF4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 56,
                  color: Color(0xFF16A34A),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.receiptSaleCompleted,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF16A34A),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Receipt card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant
                      .withValues(alpha: 0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Business name
                  Text(
                    widget.businessName ??
                        business?.name ??
                        l.receiptBusinessFallback,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.receiptSaleHeader,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.4),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Timestamp
                  Text(
                    l.receiptDateAt(
                      formatDateDayMonYear(l, localTime),
                      formatTime12h(l, localTime),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _DashedDivider(color: theme.colorScheme.outlineVariant),
                  const SizedBox(height: 12),

                  // Column headers
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(l.receiptItem,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.5),
                            )),
                      ),
                      _numberCell(l.receiptQty, 36, theme, header: true,
                          align: TextAlign.center),
                      _numberCell(l.receiptPrice, 60, theme, header: true),
                      _numberCell(l.receiptTotal, 70, theme, header: true),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Line items
                  ...items.map((item) => Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                item.productNameSnapshot,
                                style: theme.textTheme.bodySmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            _numberCell('${item.quantity}', 36, theme,
                                align: TextAlign.center),
                            _numberCell(
                                '\$${item.unitPriceUsd.toStringAsFixed(2)}',
                                60,
                                theme),
                            _numberCell(
                                '\$${item.subtotalUsd.toStringAsFixed(2)}',
                                70,
                                theme,
                                bold: true),
                          ],
                        ),
                      )),

                  const SizedBox(height: 12),
                  _DashedDivider(color: theme.colorScheme.outlineVariant),
                  const SizedBox(height: 12),

                  // Totals
                  _TotalLine(
                    label: l.cartTotalUsd,
                    labelStyle: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    value: '\$${widget.sale.totalUsd.toStringAsFixed(2)}',
                    valueStyle: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _TotalLine(
                    label: l.cartTotalLbp,
                    labelStyle: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.6),
                    ),
                    value: lbpText(l, widget.sale.totalLbp),
                    valueStyle: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                    ),
                  ),

                  // Refunds and net total (only when refunded)
                  ..._refundsSection(theme),

                  const SizedBox(height: 16),
                  _DashedDivider(color: theme.colorScheme.outlineVariant),
                  const SizedBox(height: 12),

                  // Payment type + rate
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            paymentTypeIcon(widget.sale.paymentType),
                            size: 18,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            paymentTypeLabel(l, widget.sale.paymentType),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                        l.cartRate(
                            widget.sale.exchangeRateUsed.toStringAsFixed(0)),
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.4),
                        ),
                      ),
                      ),
                    ],
                  ),

                  // How it was paid: card/cash parts, received and change
                  for (final line in paymentDetailLines(l, widget.sale)) ...[
                    const SizedBox(height: 6),
                    _TotalLine(
                      label: line.label,
                      labelStyle: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      value: line.value,
                      valueStyle: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Refund / Return (past sales only, with permission)
            if (_showRefundButton()) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _openRefund,
                  icon: const Icon(Icons.assignment_return_outlined),
                  label: Text(l.refundTitle),
                ),
              ),
              const SizedBox(height: 8),
            ],

            // ── WhatsApp Share button ──────────────────────────────────
            // Shown only when: fresh checkout + customer connected + has phone
            if (_showShareButton)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isOpening ? null : _openWhatsApp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF25D366).withValues(alpha: 0.6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _isOpening
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : SvgPicture.asset(
                          'asset/whatsapp-color-svgrepo-com.svg',
                          width: 20,
                          height: 20,
                          colorFilter: const ColorFilter.mode(
                              Colors.white, BlendMode.srcIn),
                        ),
                  label: Text(
                    _isOpening ? l.whatsappOpening : l.whatsappShare,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

            if (_showShareButton) const SizedBox(height: 8),

            // New Sale button (only from checkout)
            if (widget.isFromCheckout)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(l.receiptNewSale,
                      style: const TextStyle(fontSize: 16)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A fixed-width receipt column cell (Qty / Price / Total). The text stays
/// on one line and shrinks to fit with large text instead of wrapping.
Widget _numberCell(
  String text,
  double width,
  ThemeData theme, {
  bool header = false,
  bool bold = false,
  TextAlign align = TextAlign.end,
}) {
  final style = header
      ? theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
        )
      : bold
          ? theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)
          : theme.textTheme.bodySmall;
  return SizedBox(
    width: width,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: align == TextAlign.center
          ? Alignment.center
          : AlignmentDirectional.centerEnd,
      child: Text(text, textAlign: align, style: style),
    ),
  );
}

/// A simple dashed divider line.
class _DashedDivider extends StatelessWidget {
  final Color color;
  const _DashedDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 5.0;
        final dashCount =
            (constraints.maxWidth / (dashWidth * 2)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}

/// A totals line: the label keeps at most 45% of the width (wrapping past
/// it), and the amount gets the rest, shrinking to fit so very large totals
/// and large text never overflow.
class _TotalLine extends StatelessWidget {
  final String label;
  final TextStyle? labelStyle;
  final String value;
  final TextStyle? valueStyle;

  const _TotalLine({
    required this.label,
    required this.labelStyle,
    required this.value,
    required this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.45),
            child: Text(label, style: labelStyle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(value, style: valueStyle),
            ),
          ),
        ],
      ),
    );
  }
}
