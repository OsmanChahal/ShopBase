import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../l10n/app_localizations.dart';
import '../models/cart_item.dart';
import '../models/customer.dart';
import '../models/sale.dart';
import '../models/tag.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/customer_provider.dart';
import '../providers/sale_provider.dart';
import '../providers/tag_provider.dart';
import '../sync/sync_provider.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/tag_picker_sheet.dart';
import 'receipt_screen.dart';
import '../utils/cash_payment.dart';
import '../utils/formatters.dart';
import '../utils/error_text.dart';
import '../utils/payment_labels.dart';
import '../utils/money_text.dart';

part 'cart_panel/cart_item_row.dart';
part 'cart_panel/cash_payment_sheet.dart';
part 'cart_panel/customer_picker.dart';
part 'cart_panel/inline_customer_tags.dart';
part 'cart_panel/payment_summary.dart';

class CartPanel extends ConsumerStatefulWidget {
  const CartPanel({super.key});

  @override
  ConsumerState<CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends ConsumerState<CartPanel> {
  /// Most of the body the checkout panel may take, so the items keep a part.
  static const _maxPanelFraction = 0.6;

  /// Width the "Payment:" label and the Cash/Card/Split buttons need side by
  /// side at normal text size.
  static const _paymentRowMinWidth = 340.0;

  bool _isCheckingOut = false;

  Future<void> _checkout() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) return;

    final business = ref.read(currentBusinessProvider);
    if (business == null) return;

    final paymentType = ref.read(paymentTypeProvider);
    final customerId = ref.read(selectedCustomerIdProvider);
    final customerName = ref.read(selectedCustomerNameProvider);

    // Validate customer for credit sales
    if (paymentType == 'credit' && (customerId == null || customerId.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).cartCreditNeedsCustomer),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() => _isCheckingOut = true);

    try {
      final sale = await ref.read(saleActionsProvider).checkout(
            cartItems: cart,
            exchangeRate: business.currencyRate,
            paymentType: paymentType,
            businessId: business.id,
            customerId: customerId,
            payment: CheckoutPayment(
              cardUsd: ref.read(cardAmountProvider),
              tender: ref.read(cashTenderProvider),
              exactInLbp: ref.read(currencyDisplayProvider) == 'LBP',
              changeMode: ref.read(changeModeProvider),
              lbpStep: business.lbpChangeRounding,
            ),
          );

      // Clear cart on success (this also resets the amount received and the
      // card part, see cart_provider.dart).
      ref.read(cartProvider.notifier).clear();
      ref.read(paymentTypeProvider.notifier).state = 'cash';
      ref.read(selectedCustomerIdProvider.notifier).state = null;
      ref.read(selectedCustomerNameProvider.notifier).state = null;

      if (!mounted) return;

      // Resolve customer phone for the share button on the receipt screen.
      // Only look it up if a customer was actually connected.
      String? customerPhone;
      if (customerId != null && customerId.isNotEmpty) {
        try {
          final customers = ref.read(customerListProvider).valueOrNull ?? [];
          final match = customers.where((c) => c.id == customerId).firstOrNull;
          customerPhone =
              (match?.phone != null && match!.phone!.isNotEmpty)
                  ? match.phone
                  : null;
        } catch (_) {
          customerPhone = null;
        }
      }

      _goToReceipt(
        sale: sale,
        businessName: business.name,
        customerName: customerName,
        customerPhone: customerPhone,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isCheckingOut = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorText(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _goToReceipt({
    required Sale sale,
    required String businessName,
    String? customerName,
    String? customerPhone,
  }) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ReceiptScreen(
          sale: sale,
          isFromCheckout: true,
          businessName: businessName,
          customerName: customerName,
          customerPhone: customerPhone,
        ),
      ),
    );
  }

  void _openPaymentSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => const _CashPaymentSheet(),
    );
  }

  void _showPriceOverrideDialog(CartItem item) {
    showDialog(
      context: context,
      builder: (_) => _PriceOverrideDialog(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final cart = ref.watch(cartProvider);
    final totalUsd = ref.watch(cartTotalUsdProvider);
    final totalLbp = ref.watch(cartTotalLbpProvider);
    final currencyDisplay = ref.watch(currencyDisplayProvider);
    final paymentType = ref.watch(paymentTypeProvider);
    final canCheckout = ref.watch(
      cartPaymentProvider.select((p) => p.canCheckout),
    );
    final business = ref.watch(currentBusinessProvider);
    final rate = business?.currencyRate ?? 0;

    return LoadingOverlay(
      isLoading: _isCheckingOut,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.cartTitle),
          actions: [
            if (cart.isNotEmpty)
              TextButton.icon(
                onPressed: () {
                  ref.read(cartProvider.notifier).clear();
                },
                icon: const Icon(Icons.delete_outline),
                label: Text(l.cartClear),
              ),
          ],
        ),
        // The Cart screen has no text field of its own: the keyboard only
        // opens inside its dialogs and sheet, which make room for it
        // themselves. Revisit if a field is ever added to this screen.
        resizeToAvoidBottomInset: false,
        body: cart.isEmpty
            ? LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 48)
                          .clamp(0.0, double.infinity),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 72,
                          color: theme.colorScheme.primary
                              .withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.cartEmpty,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l.cartEmptyHint,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) => Column(
                  children: [
                    // Cart items list
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 8),
                        itemCount: cart.length,
                        itemBuilder: (context, index) {
                          final item = cart[index];
                          return _CartItemRow(
                            item: item,
                            currencyRate: rate,
                            onIncrement: () {
                              try {
                                ref
                                    .read(cartProvider.notifier)
                                    .incrementQuantity(item.productId);
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(errorText(e)),
                                    backgroundColor: theme.colorScheme.error,
                                  ),
                                );
                              }
                            },
                            onDecrement: () {
                              ref
                                  .read(cartProvider.notifier)
                                  .decrementQuantity(item.productId);
                            },
                            onRemove: () {
                              ref
                                  .read(cartProvider.notifier)
                                  .removeFromCart(item.productId);
                            },
                            onEditPrice: () =>
                                _showPriceOverrideDialog(item),
                          );
                        },
                      ),
                    ),

                    // Bottom checkout section. Capped so the items keep part
                    // of the screen; when it doesn't fit (small phone, large
                    // text) everything above Checkout scrolls inside it.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: constraints.maxHeight * _maxPanelFraction,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, -2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Currency toggle
                                    SegmentedButton<String>(
                                      segments: [
                                        ButtonSegment(
                                          value: 'USD',
                                          label: Text(l.currencyUsd),
                                          icon: const Icon(Icons.attach_money,
                                              size: 18),
                                        ),
                                        ButtonSegment(
                                          value: 'LBP',
                                          label: Text(l.currencyLbp),
                                          icon: const Icon(
                                              Icons.currency_exchange,
                                              size: 18),
                                        ),
                                      ],
                                      selected: {currencyDisplay},
                                      onSelectionChanged: (val) {
                                        ref
                                            .read(currencyDisplayProvider
                                                .notifier)
                                            .state = val.first;
                                      },
                                      style: SegmentedButton.styleFrom(
                                        selectedBackgroundColor: theme
                                            .colorScheme.primary
                                            .withValues(alpha: 0.1),
                                        selectedForegroundColor:
                                            theme.colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),

                                    // Totals
                                    _TotalRow(
                                      label: l.cartTotalUsd,
                                      value:
                                          '\$${totalUsd.toStringAsFixed(2)}',
                                      isPrimary: currencyDisplay == 'USD',
                                      theme: theme,
                                    ),
                                    const SizedBox(height: 4),
                                    _TotalRow(
                                      label: l.cartTotalLbp,
                                      value: lbpText(l, totalLbp),
                                      isPrimary: currencyDisplay == 'LBP',
                                      theme: theme,
                                    ),
                                    const SizedBox(height: 4),
                                    Align(
                                      alignment:
                                          AlignmentDirectional.centerEnd,
                                      child: Text(
                                        l.cartRate(rate.toStringAsFixed(0)),
                                        textAlign: TextAlign.end,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.4),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 8),

                                    // Payment type
                                    _paymentRow(theme, paymentType),

                                    // How the cash (and card part) is paid
                                    if (paymentType != 'card') ...[
                                      const SizedBox(height: 8),
                                      _PaymentSummary(
                                        onTap: _openPaymentSheet,
                                      ),
                                    ],

                                    // Connect with Customer section (Always visible, optional)
                                    const SizedBox(height: 8),
                                    _CustomerPickerSection(theme: theme),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Checkout button: always visible.
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed:
                                    cart.isEmpty ||
                                        _isCheckingOut ||
                                        !canCheckout
                                    ? null
                                    : _checkout,
                                icon: const Icon(Icons.check_circle_outline),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _isCheckingOut
                                        ? l.cartProcessing
                                        : l.posCheckout,
                                    maxLines: 1,
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF16A34A),
                                  minimumSize: const Size.fromHeight(52),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  /// "Payment:" beside the Cash/Card buttons when there is room, above them
  /// otherwise (small phone or large text).
  Widget _paymentRow(ThemeData theme, String paymentType) {
    final l = AppLocalizations.of(context);
    final label = Text(
      l.cartPayment,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
    final buttons = SegmentedButton<String>(
      segments: [
        ButtonSegment(
          value: 'cash',
          label: Text(l.paymentCash),
          icon: const Icon(Icons.payments_outlined, size: 18),
        ),
        ButtonSegment(
          value: 'card',
          label: Text(l.paymentCard),
          icon: const Icon(Icons.credit_card, size: 18),
        ),
        ButtonSegment(
          value: 'split',
          label: Text(l.paymentSplit),
          icon: const Icon(Icons.call_split, size: 18),
        ),
      ],
      selected: {paymentType},
      onSelectionChanged: (val) {
        ref.read(paymentTypeProvider.notifier).state = val.first;
        // A split needs the card amount straight away.
        if (val.first == 'split') _openPaymentSheet();
      },
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor:
            theme.colorScheme.primary.withValues(alpha: 0.1),
        selectedForegroundColor: theme.colorScheme.primary,
      ),
    );
    final needed = MediaQuery.textScalerOf(context).scale(_paymentRowMinWidth);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= needed) {
          return Row(
            children: [
              label,
              const SizedBox(width: 12),
              Expanded(child: buttons),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [label, const SizedBox(height: 8), buttons],
        );
      },
    );
  }
}


/// Dialog for overriding a cart line's unit price. A widget (rather than an
/// inline builder) so the text controller is disposed with the dialog.
class _PriceOverrideDialog extends ConsumerStatefulWidget {
  final CartItem item;

  const _PriceOverrideDialog({required this.item});

  @override
  ConsumerState<_PriceOverrideDialog> createState() =>
      _PriceOverrideDialogState();
}

class _PriceOverrideDialogState extends ConsumerState<_PriceOverrideDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.item.effectivePrice.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext ctx) {
    final item = widget.item;
    final l = AppLocalizations.of(ctx);
    return AlertDialog(
      scrollable: true,
      title: Text(
        l.cartEditPrice(item.productName),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.cartOriginalPrice('\$${item.unitPriceUsd.toStringAsFixed(2)}'),
            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                  color: Theme.of(ctx)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
          ),
          Text(
            l.cartCostPrice('\$${item.costPriceUsd.toStringAsFixed(2)}'),
            style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                  color: Theme.of(ctx)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
            ],
            decoration: InputDecoration(
              labelText: l.cartNewPrice,
              prefixText: '\$ ',
            ),
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            // Reset to original price
            ref
                .read(cartProvider.notifier)
                .setOverridePrice(item.productId, null);
            Navigator.of(ctx).pop();
          },
          child: Text(l.cartReset),
        ),
        FilledButton(
          onPressed: () {
            final val = double.tryParse(_controller.text);
            if (val != null && val >= 0) {
              ref
                  .read(cartProvider.notifier)
                  .setOverridePrice(item.productId, val);
            }
            Navigator.of(ctx).pop();
          },
          child: Text(l.cartApply),
        ),
      ],
    );
  }
}
