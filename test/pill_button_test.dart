import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/widgets/pill_button.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

const _addSale = PillButton(
  label: 'Add Sale',
  icon: Icons.add_shopping_cart_rounded,
  onPressed: _noop,
);
const _manageExpenses = PillButton(
  label: 'Manage Expenses',
  icon: Icons.receipt_long_rounded,
  onPressed: _noop,
);

void _noop() {}

/// The row as the dashboard shows it: inside 16px page padding.
Future<void> _pumpRow(
  WidgetTester tester, {
  List<PillButton> buttons = const [_addSale, _manageExpenses],
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: l10nDelegates,
      supportedLocales: l10nLocales,
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [PillButtonRow(buttons: buttons)],
        ),
      ),
    ),
  );
}

Rect _rect(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(PillButton)),
);

void main() {
  // Tests render with Flutter's test font, where every glyph is a full em
  // wide (much wider than Inter), so "fits side by side" needs a wide screen
  // here even though it fits on typical phones in the app.
  testWidgets('side by side, equal widths, when both labels fit', (
    tester,
  ) async {
    setLayout(tester, size: const Size(800, 1280));
    await _pumpRow(tester);

    final a = _rect(tester, 'Add Sale'), b = _rect(tester, 'Manage Expenses');
    expect(a.top, b.top);
    expect(a.width, closeTo(b.width, 0.01));
    expect(a.right, lessThan(b.left));
  });

  testWidgets('stacked full width on a small phone', (tester) async {
    setLayout(tester, size: const Size(320, 568));
    await _pumpRow(tester);

    final a = _rect(tester, 'Add Sale'), b = _rect(tester, 'Manage Expenses');
    expect(b.top, greaterThan(a.bottom));
    expect(a.width, 320 - 32);
    expect(b.width, 320 - 32);
  });

  testWidgets('stacked with large text, even on a tablet', (tester) async {
    setLayout(tester, size: const Size(800, 1280), textScale: 2);
    await _pumpRow(tester);

    final a = _rect(tester, 'Add Sale'), b = _rect(tester, 'Manage Expenses');
    expect(b.top, greaterThan(a.bottom));
  });

  testWidgets('a single button takes the full width', (tester) async {
    setLayout(tester, size: const Size(412, 915));
    await _pumpRow(tester, buttons: const [_manageExpenses]);

    expect(_rect(tester, 'Manage Expenses').width, 412 - 32);
  });

  testWidgets('labels are never cut off on one line when stacked', (
    tester,
  ) async {
    setLayout(tester, size: const Size(320, 568));
    await _pumpRow(tester);

    final text = tester.renderObject<RenderParagraph>(
      find.text('Manage Expenses'),
    );
    expect(text.didExceedMaxLines, isFalse);
  });

  testWidgets('decides from the real label width, not a fixed breakpoint', (
    tester,
  ) async {
    setLayout(tester, size: const Size(800, 1280));
    await _pumpRow(
      tester,
      buttons: const [
        _addSale,
        PillButton(
          label: 'A much much much longer label here',
          icon: Icons.receipt_long_rounded,
          onPressed: _noop,
        ),
      ],
    );

    final a = _rect(tester, 'Add Sale');
    final b = _rect(tester, 'A much much much longer label here');
    expect(b.top, greaterThan(a.bottom));
  });

  testWidgets('never overflows (sizes × keyboard × text 200%)', (tester) async {
    await expectNoOverflow(tester, () => _pumpRow(tester));
  });
}
