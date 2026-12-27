import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/widgets/brand_loader.dart';
import 'package:crm_pos/widgets/startup_loader.dart';

import 'helpers/l10n.dart';

double _progress(WidgetTester tester) =>
    (tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(BrandLoader),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as BrandLoaderPainter)
        .progress
        .value;

/// Drives StartupLoader's clock from the test's fake time.
void _useFakeClock(WidgetTester tester) {
  final origin = tester.binding.clock.now();
  StartupLoader.debugNow = () => tester.binding.clock.now().difference(origin);
}

void main() {
  tearDown(StartupLoader.resetClock);

  testWidgets('shows the logo and the slogan, no spinner', (tester) async {
    _useFakeClock(tester);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: StartupLoader(),
      ),
    );

    expect(find.byType(BrandLoader), findsOneWidget);
    expect(find.text('Sell. Stock. Grow.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a loader replacing another carries on instead of restarting', (
    tester,
  ) async {
    _useFakeClock(tester);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: StartupLoader(key: ValueKey('sign-in')),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));

    // Phase 2 swaps in a different StartupLoader in the same frame.
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: StartupLoader(key: ValueKey('local-data')),
      ),
    );

    expect(_progress(tester), closeTo(0.7 / 2.8, 0.01));
  });

  testWidgets('after every loader is gone, the next one starts from 0', (
    tester,
  ) async {
    _useFakeClock(tester);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: StartupLoader(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: SizedBox(),
      ),
    );
    await tester.pump(const Duration(seconds: 5));

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: StartupLoader(),
      ),
    );
    expect(_progress(tester), 0);
  });

  testWidgets('waitForMinimum lasts 2.0 s from when the loader appeared', (
    tester,
  ) async {
    _useFakeClock(tester);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: StartupLoader(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    var done = false;
    StartupLoader.waitForMinimum().then((_) => done = true);

    await tester.pump(const Duration(milliseconds: 1400)); // 1.9 s
    expect(done, isFalse);
    await tester.pump(const Duration(milliseconds: 100)); // 2.0 s
    expect(done, isTrue);
  });

  testWidgets('waitForMinimum is immediate once 2.0 s have passed', (
    tester,
  ) async {
    _useFakeClock(tester);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: StartupLoader(),
      ),
    );
    await tester.pump(const Duration(seconds: 3));

    var done = false;
    StartupLoader.waitForMinimum().then((_) => done = true);
    await tester.pump();
    expect(done, isTrue);
  });

  testWidgets('waitForMinimum is immediate when no loader was shown', (
    tester,
  ) async {
    var done = false;
    StartupLoader.waitForMinimum().then((_) => done = true);
    await tester.pump();
    expect(done, isTrue);
  });

  testWidgets('a loader under another page starts only once it is on top', (
    tester,
  ) async {
    _useFakeClock(tester);
    final navigatorKey = GlobalKey<NavigatorState>();
    // Like sign-in: the login page covers the root while the loader appears
    // under it.
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        navigatorKey: navigatorKey,
        home: const SizedBox(),
      ),
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Text('login')),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        navigatorKey: navigatorKey,
        home: const StartupLoader(),
      ),
    );
    await tester.pump(const Duration(seconds: 3));

    // Hidden all along: the minimum hasn't started counting.
    var done = false;
    StartupLoader.waitForMinimum().then((_) => done = true);
    await tester.pump();
    expect(done, isTrue, reason: 'no visible loader yet, so nothing to wait');

    // Login page closes: the logo starts from the beginning.
    navigatorKey.currentState!.pop();
    await tester.pump();
    expect(_progress(tester), closeTo(0, 0.01));

    done = false;
    StartupLoader.waitForMinimum().then((_) => done = true);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(done, isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    expect(done, isTrue);
  });

  testWidgets('large text on a narrow screen does not overflow', (
    tester,
  ) async {
    _useFakeClock(tester);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: StartupLoader(),
      ),
    );
    final scaler = MediaQuery.textScalerOf(
      tester.element(find.text('Sell. Stock. Grow.')),
    );
    expect(scaler.scale(10), 20);

    expect(tester.takeException(), isNull);
    expect(find.text('Sell. Stock. Grow.'), findsOneWidget);
  });
}
