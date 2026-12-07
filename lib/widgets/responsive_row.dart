import 'package:flutter/widgets.dart';

/// Lays [children] out side by side in equal widths when each one gets at
/// least [minChildWidth] (grown with the system text size); otherwise stacks
/// them full width. Use for pairs of cards or boxes that can't shrink below a
/// readable size, so small phones and large text never squeeze them.
class ResponsiveRow extends StatelessWidget {
  const ResponsiveRow({
    super.key,
    required this.children,
    required this.minChildWidth,
    this.spacing = 12,
  });

  final List<Widget> children;

  /// Narrowest width a child may get at normal text size.
  final double minChildWidth;

  /// Gap between children, horizontally or vertically.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final needed = MediaQuery.textScalerOf(context).scale(minChildWidth);
    return LayoutBuilder(
      builder: (context, constraints) {
        final n = children.length;
        final each = (constraints.maxWidth - spacing * (n - 1)) / n;

        if (each >= needed) {
          // Same height side by side, so cards line up.
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < n; i++) ...[
                  if (i > 0) SizedBox(width: spacing),
                  Expanded(child: children[i]),
                ],
              ],
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < n; i++) ...[
              if (i > 0) SizedBox(height: spacing),
              children[i],
            ],
          ],
        );
      },
    );
  }
}
