import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Phone and tablet sizes every layout must survive, in logical pixels:
/// small phone, two typical phones, tablet.
const List<Size> layoutSizes = [
  Size(320, 568),
  Size(360, 640),
  Size(412, 915),
  Size(800, 1280),
];

/// Pumps the widget built by [pump] once for every phone language × screen
/// size × keyboard height × system text scale, and fails on any overflow or
/// other layout exception, naming the case that broke.
///
/// The Arabic pass lays the app out right-to-left, so [pump]'s MaterialApp
/// must have the app's translations (`l10nDelegates` / `l10nLocales` from
/// `helpers/l10n.dart`) and no fixed `locale`; the harness checks this.
///
/// [pump] must call `tester.pumpWidget` (and any extra pumps the widget needs
/// to settle). The view, text scale and language are restored when the test
/// ends.
Future<void> expectNoOverflow(
  WidgetTester tester,
  Future<void> Function() pump, {
  List<Size> sizes = layoutSizes,
  List<double> keyboardHeights = const [0, 300],
  List<double> textScales = const [1.0, 2.0],
  List<Locale> locales = const [Locale('en'), Locale('ar')],
}) async {
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);

  for (final locale in locales) {
    tester.platformDispatcher.localesTestValue = [locale];
    for (final size in sizes) {
      for (final keyboard in keyboardHeights) {
        for (final scale in textScales) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
          tester.platformDispatcher.textScaleFactorTestValue = scale;

          await pump();

          expect(
            tester.takeException(),
            isNull,
            reason:
                'Layout broke in ${locale.languageCode} at '
                '${size.width.toInt()}x${size.height.toInt()}, '
                'keyboard ${keyboard.toInt()} px, text ${scale}x',
          );
          _expectLanguage(tester, locale);
        }
      }
    }
  }
  // Back to the default language, so checks after the matrix read English.
  tester.platformDispatcher.clearLocalesTestValue();
}

/// Fails when the pumped app didn't switch to [locale], which would quietly
/// test the English layout twice.
void _expectLanguage(WidgetTester tester, Locale locale) {
  final apps = find.byType(Localizations);
  final shown = apps.evaluate().isEmpty
      ? null
      : tester.widget<Localizations>(apps.first).locale.languageCode;
  expect(
    shown,
    locale.languageCode,
    reason:
        'The app was not shown in ${locale.languageCode}: give its '
        'MaterialApp `localizationsDelegates: l10nDelegates, '
        'supportedLocales: l10nLocales` (helpers/l10n.dart) and no fixed '
        'locale.',
  );
}

/// Sets one screen size, keyboard height and text scale for the rest of the
/// test, for checks that need a specific case.
void setLayout(
  WidgetTester tester, {
  required Size size,
  double keyboard = 0,
  double textScale = 1.0,
}) {
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
}
