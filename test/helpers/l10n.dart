import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app's translations, for a test MaterialApp:
/// `MaterialApp(localizationsDelegates: l10nDelegates, supportedLocales: l10nLocales, …)`.
const l10nDelegates = AppLocalizations.localizationsDelegates;
const l10nLocales = AppLocalizations.supportedLocales;

/// A MaterialApp with the app's translations showing [home] in [locale]
/// (English unless given). Arabic lays it out right-to-left.
Widget localizedApp(Widget home, {Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: l10nDelegates,
      supportedLocales: l10nLocales,
      home: home,
    );

/// The translations the pumped app is showing, e.g. to find a text in
/// whichever language the layout harness is testing.
AppLocalizations l10nOf(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first));

/// Checks that the text found by [finder] is drawn left-to-right: its first
/// character (e.g. the "-" of "-$12.50") sits left of its last one, even in
/// an Arabic, right-to-left layout.
void expectDrawnLeftToRight(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  final length = paragraph.text.toPlainText().length;
  Rect charBox(int i) => paragraph
      .getBoxesForSelection(TextSelection(baseOffset: i, extentOffset: i + 1))
      .first
      .toRect();
  expect(
    charBox(0).left,
    lessThan(charBox(length - 1).left),
    reason: '"${paragraph.text.toPlainText()}" should read left to right',
  );
}

/// Fails if any text on screen still has an English word: two or more Latin
/// letters in a row, once every string in [allowed] (brand names, emails…)
/// is taken out. Use it on a screen pumped in Arabic to catch strings that
/// were missed. Text being typed in a field isn't checked.
void expectNoEnglishText(
  WidgetTester tester, {
  Iterable<String> allowed = const ['ShopBase'],
}) {
  final latinWord = RegExp('[A-Za-z]{2,}');
  final english = <String>[];
  for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
    var plain = text.text.toPlainText();
    for (final ok in allowed) {
      plain = plain.replaceAll(ok, '');
    }
    if (latinWord.hasMatch(plain)) english.add(text.text.toPlainText());
  }
  expect(english, isEmpty, reason: 'Still in English:\n${english.join('\n')}');
}
