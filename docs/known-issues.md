# Known issues

Bugs that have been found and deliberately left for a later task. Each entry
says where the bug is, why it happens, and how it should be fixed.

## Inventory: "BOTTOM OVERFLOWED" when the search keyboard opens

**Status:** fixed on 2026-12-07 (branch `fix/layout-overflow`, subtask 1).
The Inventory body is now one `CustomScrollView`: the location row, pills and
summary cards scroll away, the search field is pinned (`PinnedHeaderSliver`),
and the empty, error and loading states are `SliverFillRemaining` blocks that
centre when there is room and scroll when there isn't. Covered by
`test/inventory_layout_test.dart` (4 sizes × keyboard × 200% text). The
original analysis is kept below for reference.

**How to reproduce.**
1. Open the Inventory tab on a location with no products, or with a search
   that matches nothing.
2. Tap the search field so the keyboard opens.

The yellow and black "BOTTOM OVERFLOWED BY 3.6 PIXELS" stripe appears; the
exact number depends on the device. Release builds clip silently instead.

**Where.** `lib/screens/product_list_screen.dart`, the **empty** and **error**
states inside the `Expanded` under the search field. Each is a
`Center` → `Padding(all: 32)` → `Column` block.

**Cause.**
- These blocks have a fixed height (icon, text and 32px padding on each side)
  and cannot scroll.
- The keyboard shrinks the space left under the fixed top part: app bar,
  warehouse pill, location pills, summary cards and search field.
- When that space becomes shorter than the block, it overflows.

That is why it shows only with the keyboard open, and sooner on short screens,
with large system text, or with long messages. The product list itself is a
`ListView`, so it scrolls and is not affected.

The app bar change (subtask 6 of the app bar restyle) made the top part about
12px taller, so the overflow can appear slightly sooner until this is fixed.

**Fix direction (all sizes).** Make each block scrollable inside the space it
gets, rather than tuning sizes for one device:

```dart
LayoutBuilder(
  builder: (context, constraints) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: constraints.maxHeight),
      child: Center(child: /* existing Padding + Column */),
    ),
  ),
)
```

When there is room the block stays centred, and when there isn't it scrolls.
That holds for any screen size, keyboard height or text scale. Pull-to-refresh
can stay as it is, since it only wraps the product list.

**Tests for the fix.** Widget tests for both the empty and error states:
- **Sizes:** 320×568 (small), 360×640 and 412×915 (typical phones), and a
  tablet size.
- **Keyboard:** each size with a keyboard inset (`MediaQuery.viewInsets`
  bottom ≈ 300).
- **Large text:** each size with large text (`TextScaler.linear(2.0)`).
- **Check:** each test expects `tester.takeException()` to be `null`, which
  means no overflow.
