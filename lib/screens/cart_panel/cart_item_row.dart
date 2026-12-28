part of '../cart_panel.dart';

/// A single cart item row.
class _CartItemRow extends StatelessWidget {
  /// Width the name, stepper and subtotal need side by side at normal text
  /// size; narrower rows put the stepper and subtotal under the name.
  static const _inlineMinWidth = 300.0;

  /// Width of the subtotal column at normal text size.
  static const _subtotalWidth = 70.0;

  final CartItem item;
  final double currencyRate;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final VoidCallback onEditPrice;

  const _CartItemRow({
    required this.item,
    required this.currencyRate,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onEditPrice,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBelowCost = item.isBelowCost;
    final scaler = MediaQuery.textScalerOf(context);

    Widget name({required int maxLines}) => Text(
          item.productName,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        );

    // Tap to edit the price. Shrinks instead of overflowing.
    final priceLine = GestureDetector(
      onTap: onEditPrice,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.hasDiscount) ...[
              Text(
                '\$${item.unitPriceUsd.toStringAsFixed(2)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.onSurface
                      .withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              '\$${item.effectivePrice.toStringAsFixed(2)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isBelowCost
                    ? theme.colorScheme.error
                    : item.hasDiscount
                        ? const Color(0xFF16A34A)
                        : null,
                fontWeight: item.hasDiscount
                    ? FontWeight.w600
                    : FontWeight.w400,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.edit,
              size: 14,
              color: theme.colorScheme.primary
                  .withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );

    // Quantity controls
    final stepper = Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outlineVariant
              .withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: item.quantity == 1
                ? Icons.delete_outline
                : Icons.remove,
            onTap: onDecrement,
            color: item.quantity == 1
                ? theme.colorScheme.error
                : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '${item.quantity}',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _QtyButton(
            icon: Icons.add,
            onTap: onIncrement,
          ),
        ],
      ),
    );

    // Subtotal: shrinks instead of wrapping mid-number.
    final subtotal = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerEnd,
      child: Text(
        '\$${item.subtotalUsd.toStringAsFixed(2)}',
        maxLines: 1,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        textAlign: TextAlign.end,
      ),
    );

    return Dismissible(
      key: ValueKey(item.productId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        color: theme.colorScheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isBelowCost
              ? const Color(0xFFFEE2E2)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: isBelowCost
              ? Border.all(color: theme.colorScheme.error.withValues(alpha: 0.5))
              : Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Below-cost warning
            if (isBelowCost)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        size: 16, color: theme.colorScheme.error),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).cartPriceBelowCost(
                            '\$${item.costPriceUsd.toStringAsFixed(2)}'),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Name, price, stepper and subtotal on one line when they fit;
            // otherwise the stepper and subtotal go under the name.
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= scaler.scale(_inlineMinWidth)) {
                  return Row(
                    children: [
                      // Product name + price
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            name(maxLines: 1),
                            const SizedBox(height: 2),
                            priceLine,
                          ],
                        ),
                      ),
                      stepper,
                      const SizedBox(width: 12),
                      SizedBox(
                        width: scaler.scale(_subtotalWidth),
                        child: subtotal,
                      ),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    name(maxLines: 2),
                    const SizedBox(height: 2),
                    priceLine,
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        stepper,
                        const SizedBox(width: 12),
                        Expanded(child: subtotal),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Small icon button for +/- quantity.
class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _QtyButton({
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

/// A row displaying a total label and value.
class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isPrimary;
  final ThemeData theme;

  const _TotalRow({
    required this.label,
    required this.value,
    required this.isPrimary,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          // The label keeps its natural width (wrapping past 45%); the
          // amount gets the rest.
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.45),
            child: Text(
              label,
              style: isPrimary
                  ? theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    )
                  : theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
            ),
          ),
          const SizedBox(width: 8),
          // Big amounts shrink instead of overflowing.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                value,
                maxLines: 1,
                style: isPrimary
                    ? theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      )
                    : theme.textTheme.titleSmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
