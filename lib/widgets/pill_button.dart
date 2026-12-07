import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

// PillButton's fixed sizes, shared with [PillButton.naturalWidth] so the
// measurement always matches what is drawn.
// Kept compact so "Add Sale" / "Manage Expenses" fit side by side on phones
// about 411 px wide (e.g. Galaxy S21 Ultra) at normal text size, with a few
// px to spare; narrower phones and large text stack them instead.
const double _hPadding = 12;
const double _vPadding = 10;
const double _iconSize = 16;
const double _iconPadding = 5;
const double _gap = 6;
const double _border = 1;
const TextStyle _labelStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
);

/// Reusable pill action button with leading icon in circle and text label.
class PillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const PillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
  });

  /// Width this button needs to show its label on one line, at the current
  /// system text size.
  double naturalWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style.merge(_labelStyle),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final textWidth = painter.width;
    painter.dispose();
    return 2 * (_hPadding + _border) +
        (_iconSize + 2 * _iconPadding) +
        _gap +
        textWidth;
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.cardSurface;
    final fg = foregroundColor ?? AppColors.primaryPurple;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        side: const BorderSide(color: AppColors.borderLight, width: _border),
        padding: const EdgeInsets.symmetric(
          horizontal: _hPadding,
          vertical: _vPadding,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(_iconPadding),
            decoration: BoxDecoration(
              color: fg.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: _iconSize, color: fg),
          ),
          const SizedBox(width: _gap),
          // Last resort when even a full-width button is too narrow (very
          // large text on a small phone): wrap onto a second line.
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: _labelStyle.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows [buttons] side by side in equal widths when every label fits on one
/// line; otherwise (small phones, large text) stacks them full width, so a
/// label is never cut off.
class PillButtonRow extends StatelessWidget {
  const PillButtonRow({super.key, required this.buttons, this.spacing = 8});

  final List<PillButton> buttons;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (buttons.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final n = buttons.length;
        final each = (constraints.maxWidth - spacing * (n - 1)) / n;
        final sideBySide = buttons.every(
          (b) => b.naturalWidth(context) <= each,
        );

        if (sideBySide) {
          return Row(
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0) SizedBox(width: spacing),
                Expanded(child: buttons[i]),
              ],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < n; i++) ...[
              if (i > 0) SizedBox(height: spacing),
              buttons[i],
            ],
          ],
        );
      },
    );
  }
}
