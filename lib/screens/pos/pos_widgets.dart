part of '../pos_screen.dart';

// ── widgets ──────────────────────────────────────────────────────────────────

class _CategoryChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? _brand : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: selected ? null : Border.all(color: _slate200),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x33170A2E),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: selected ? Colors.white : _slate700,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected ? const Color(0x33FFFFFF) : _slate100,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── product grid sizing ──────────────────────────────────────────────────────

const _gridColumns = 2;
const _gridSpacing = 14.0;

// Card parts shared by _PosProductCard and _PosCardMetrics: change them
// together, or the computed tile height drifts from what the card needs.
const _cardPadding = 10.0;
const _cardBorderMax = 2.0; // border width when the product is in the cart
const _cardImageGap = 10.0;
const _cardNameGap = 4.0;
const _cardControlGap = 4.0;
const _addButtonSize = 28.0;
const _stepperButtonSize = 22.0;
const _nameStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  color: _slate900,
);
const _priceStyle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w900,
  color: _brand,
);
const _lbpStyle = TextStyle(
  fontSize: 10,
  fontWeight: FontWeight.w500,
  color: _slate400,
);
const _stepperCountStyle = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  color: _brand,
);

/// Tile height and price-row layout for one product grid.
///
/// At normal text on a phone wide enough for the price and the +/- stepper
/// side by side, the tile is exactly the old one (width / 0.76). It only grows
/// by what larger text needs, plus a row for the stepper when it has to go
/// under the price, so the picture area never shrinks. Decided once per grid
/// so every card has the same height.
class _PosCardMetrics {
  /// Card content width needed to keep the price and stepper on one row, at
  /// normal text (grows with the text size).
  static const inlineMinWidth = 150.0;
  static const _aspectRatio = 0.76;

  final double extent;
  final bool stacked;

  const _PosCardMetrics._(this.extent, this.stacked);

  factory _PosCardMetrics.of(
    BuildContext context, {
    required double tileWidth,
    required bool showLbp,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    final base = DefaultTextStyle.of(context).style;
    final direction = Directionality.of(context);

    double line(TextStyle style, TextScaler s) {
      final painter = TextPainter(
        text: TextSpan(text: 'Ag', style: base.merge(style)),
        textDirection: direction,
        textScaler: s,
        maxLines: 1,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    double controlHeight(TextScaler s) => math.max(
      _addButtonSize,
      // Stepper: buttons or count, plus its 2 px padding and 1 px border.
      math.max(_stepperButtonSize, line(_stepperCountStyle, s)) + 6,
    );

    double priceBlock(TextScaler s) =>
        line(_priceStyle, s) + (showLbp ? line(_lbpStyle, s) : 0);

    final innerWidth = tileWidth - 2 * (_cardPadding + _cardBorderMax);
    final stacked = innerWidth < scaler.scale(inlineMinWidth);

    // Text below the picture at normal size, side by side (the old tile).
    final normal =
        line(_nameStyle, TextScaler.noScaling) +
        _cardNameGap +
        math.max(
          priceBlock(TextScaler.noScaling),
          controlHeight(TextScaler.noScaling),
        );
    final actual =
        line(_nameStyle, scaler) +
        _cardNameGap +
        (stacked
            ? priceBlock(scaler) + _cardControlGap + controlHeight(scaler)
            : math.max(priceBlock(scaler), controlHeight(scaler)));

    final extent = tileWidth / _aspectRatio + math.max(0.0, actual - normal);
    return _PosCardMetrics._(extent, stacked);
  }
}

class _PosProductCard extends StatelessWidget {
  final Product product;
  final double rate;
  final int inCart;
  final bool canSell;

  /// Stepper under the price instead of beside it (narrow card, large text).
  final bool stacked;
  final VoidCallback onAdd;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const _PosProductCard({
    required this.product,
    required this.rate,
    required this.inCart,
    required this.canSell,
    required this.stacked,
    required this.onAdd,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final q = product.quantity;
    final out = product.isOutOfStock;
    final low = product.isLowStock && !out;
    final badgeColor = out ? AppColors.statusError : (low ? _amber : _emerald);
    final l = AppLocalizations.of(context);
    final badgeText = out
        ? l.posOutOfStock
        : (low ? l.posStockLow(q) : l.posInStock(q));
    final cat = product.category?.trim();

    return Opacity(
      opacity: out ? 0.6 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: out ? null : onAdd,
          child: Ink(
            padding: const EdgeInsets.all(_cardPadding),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: inCart > 0 ? _purple600 : _slate100,
                width: inCart > 0 ? _cardBorderMax : 1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D0F172A),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xB3FFFBEB), Color(0x66FEF3C7)],
                      ),
                    ),
                    child: Stack(
                      children: [
                        // TODO(backend): product photos need an image column
                        // and storage. Placeholder icon for now.
                        const Center(
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: 44,
                            color: Color(0xFFD97706),
                          ),
                        ),
                        // Bounded on both sides and shrunk to fit, so a long
                        // badge or large text can't run off the card.
                        PositionedDirectional(
                          top: 8,
                          start: 8,
                          end: 8,
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  badgeText,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (cat != null && cat.isNotEmpty)
                          PositionedDirectional(
                            start: 8,
                            bottom: 8,
                            end: 8,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xE6FFFFFF),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  cat.toUpperCase(),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.6,
                                    color: _brand,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: _cardImageGap),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _nameStyle,
                ),
                const SizedBox(height: _cardNameGap),
                if (stacked) ...[
                  _prices(l),
                  if (!out) ...[
                    const SizedBox(height: _cardControlGap),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      // Only shrinks on the narrowest cards with large text.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _control(),
                      ),
                    ),
                  ],
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _prices(l)),
                      if (!out) _control(),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _prices(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Shrinks to fit rather than breaking mid-number.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            '\$${product.sellPriceUsd.toStringAsFixed(2)}',
            maxLines: 1,
            style: _priceStyle,
          ),
        ),
        if (rate > 0)
          Text(
            l.lbpAmount(formatLbpRounded(product.sellPriceUsd * rate)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _lbpStyle,
          ),
      ],
    );
  }

  Widget _control() {
    if (inCart == 0) {
      return InkWell(
        onTap: onAdd,
        customBorder: const CircleBorder(),
        child: Container(
          width: _addButtonSize,
          height: _addButtonSize,
          decoration: BoxDecoration(
            color: canSell ? _brand : _slate400,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF5FF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE9D5FF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: _stepperButtonSize,
              height: _stepperButtonSize,
              child: Icon(Icons.remove_rounded, size: 14, color: _brand),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('$inCart', style: _stepperCountStyle),
          ),
          InkWell(
            onTap: onIncrement,
            customBorder: const CircleBorder(),
            child: Container(
              width: _stepperButtonSize,
              height: _stepperButtonSize,
              decoration: const BoxDecoration(
                color: _brand,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
