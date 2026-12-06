import 'package:flutter/material.dart';

import '../theme/app_bar_style.dart';

/// A screen title in the shared style ([AppTextStyles.screenTitle], 30px)
/// that auto-fits its width:
/// - it stays at the full size when it fits;
/// - otherwise it shrinks just enough to fit, down to [minFontSize];
/// - only if it still doesn't fit at [minFontSize] does it end with "…".
///
/// Works as an `AppBar` title and in in-page headers. The font family comes
/// from the surrounding text style (Inter in the app).
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key, this.minFontSize = 24});

  final String text;

  /// Smallest size the title may shrink to before it is cut off with "…".
  final double minFontSize;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(AppTextStyles.screenTitle);
    final maxSize = style.fontSize!;

    return LayoutBuilder(
      builder: (context, constraints) {
        var size = maxSize;
        if (constraints.hasBoundedWidth) {
          size = _fittingSize(context, style, maxSize, constraints.maxWidth);
        }
        return Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(fontSize: size),
        );
      },
    );
  }

  /// Largest size between [minFontSize] and [maxSize] at which [text] fits on
  /// one line in [maxWidth], or [minFontSize] if it fits at none.
  double _fittingSize(
    BuildContext context,
    TextStyle style,
    double maxSize,
    double maxWidth,
  ) {
    final fullWidth = _measure(context, style, maxSize);
    if (fullWidth <= maxWidth) return maxSize;

    // Proportional first guess, then step down until it really fits: the
    // system text scaler (e.g. Android's non-linear font scaling) and letter
    // spacing don't scale exactly linearly.
    var size = (maxSize * maxWidth / fullWidth).floorToDouble().clamp(
      minFontSize,
      maxSize,
    );
    while (size > minFontSize && _measure(context, style, size) > maxWidth) {
      size = (size - 1).clamp(minFontSize, maxSize);
    }
    return size;
  }

  double _measure(BuildContext context, TextStyle style, double fontSize) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(fontSize: fontSize),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
