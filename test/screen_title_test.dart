import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/theme/app_bar_style.dart';
import 'package:crm_pos/theme/app_colors.dart';
import 'package:crm_pos/widgets/screen_title.dart';

// The test font draws every character as a square as wide as the font size,
// so at 30px "Customers" (9 chars, -0.5 letter spacing) is about 266px wide.

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text));

double _fontSize(WidgetTester tester, String text) =>
    _paragraph(tester, text).text.style!.fontSize!;

Future<void> _pumpInBox(
  WidgetTester tester,
  String text, {
  required double width,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: Center(
            child: SizedBox(width: width, child: ScreenTitle(text)),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('keeps the full 30px shared style when the title fits', (
    tester,
  ) async {
    await _pumpInBox(tester, 'Customers', width: 400);

    final style = _paragraph(tester, 'Customers').text.style!;
    expect(style.fontSize, 30);
    expect(style.fontWeight, FontWeight.w800);
    expect(style.letterSpacing, -0.5);
    expect(style.color, AppColors.titleInk);
    expect(_paragraph(tester, 'Customers').didExceedMaxLines, isFalse);
  });

  testWidgets('shrinks just enough to fit instead of cutting the title', (
    tester,
  ) async {
    await _pumpInBox(tester, 'Customers', width: 240);

    final size = _fontSize(tester, 'Customers');
    expect(size, lessThan(30));
    expect(size, greaterThanOrEqualTo(24));
    final paragraph = _paragraph(tester, 'Customers');
    expect(paragraph.didExceedMaxLines, isFalse); // no "…"
    expect(paragraph.size.width, lessThanOrEqualTo(240));
    expect(tester.takeException(), isNull);
  });

  testWidgets('stops at 24px and only then ends with "…"', (tester) async {
    const text = 'A very long screen title that cannot fit';
    await _pumpInBox(tester, text, width: 100);

    expect(_fontSize(tester, text), 24);
    expect(_paragraph(tester, text).didExceedMaxLines, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits inside an AppBar with a back button and 3 actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(appBarTheme: buildAppBarTheme(const TextStyle())),
        home: Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: const ScreenTitle('Items'),
            actions: [
              IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
              IconButton(icon: const Icon(Icons.swap_horiz), onPressed: () {}),
              IconButton(icon: const Icon(Icons.delete), onPressed: () {}),
            ],
          ),
        ),
      ),
    );

    final paragraph = _paragraph(tester, 'Items');
    expect(_fontSize(tester, 'Items'), lessThan(30));
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(
      paragraph.size.width,
      lessThanOrEqualTo(paragraph.constraints.maxWidth),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('large system text: a title that fits at 1x shrinks at 1.5x', (
    tester,
  ) async {
    // About 266px at 1x fits 400px; at 1.5x it would be about 400.5px.
    await _pumpInBox(tester, 'Customers', width: 400, textScale: 1.5);

    expect(_fontSize(tester, 'Customers'), lessThan(30));
    final paragraph = _paragraph(tester, 'Customers');
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(paragraph.size.width, lessThanOrEqualTo(400));
    expect(tester.takeException(), isNull);
  });
}
