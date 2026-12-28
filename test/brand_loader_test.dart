import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/session_provider.dart';
import 'package:crm_pos/screens/home_screen.dart';
import 'package:crm_pos/theme/app_colors.dart';
import 'package:crm_pos/widgets/brand_loader.dart';
import 'package:crm_pos/widgets/startup_loader.dart';

import 'helpers/l10n.dart';

/// First-download check that never finishes, so HomeScreen stays on its
/// startup loader and never reaches the database or Supabase.
class _NeverFinishingSession extends SessionActions {
  _NeverFinishingSession(super.ref);

  @override
  Future<bool> pullInitialDataIfNeeded(String businessId) =>
      Completer<bool>().future;
}

BrandLoaderPainter _painter(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(BrandLoader),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!
        as BrandLoaderPainter;

Future<void> _pumpLoader(
  WidgetTester tester,
  Widget loader, {
  bool disableAnimations = false,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: loader),
      ),
    ),
  );
}

void main() {
  group('logo path data', () {
    test('parses the 6 letters with the original viewBox bounds', () {
      expect(brandLogoPaths, hasLength(6));
      final bounds = brandLogoPaths
          .map((p) => p.getBounds())
          .reduce((a, b) => a.expandToInclude(b));
      expect(bounds.left, closeTo(0, 0.5));
      expect(bounds.top, closeTo(0, 0.5));
      expect(bounds.right, closeTo(229.9, 0.5));
      expect(bounds.bottom, closeTo(56.4, 0.5));
    });

    test('letters fill even-odd, so the holes stay open', () {
      for (final path in brandLogoPaths) {
        expect(path.fillType, PathFillType.evenOdd);
      }
    });

    test('parses M, L, Q and Z', () {
      final path = parseBrandPathData('M 0 0 L 10 0 Q 10 10 0 10 Z');
      expect(path.getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
    });

    test('rejects commands the parser does not support', () {
      expect(
        () => parseBrandPathData('M 0 0 C 1 1 2 2 3 3'),
        throwsArgumentError,
      );
      expect(() => parseBrandPathData('M 0 0 L 10'), throwsArgumentError);
      expect(() => parseBrandPathData('M 0 0 Z 5 5'), throwsArgumentError);
    });
  });

  group('timeline', () {
    // Cycle position of a time into the cycle.
    double at(double seconds) => seconds / 2.8;

    test('cycle and minimum show time', () {
      expect(brandLoaderCycle, const Duration(milliseconds: 2800));
      expect(brandLoaderMinimumShow, const Duration(seconds: 2));
    });

    test('starts with nothing and ends with nothing', () {
      for (final t in [0.0, 1.0]) {
        final f = brandLoaderFrame(t);
        expect(f.end - f.start, 0, reason: 't=$t outline');
        expect(f.fills, everyElement(0), reason: 't=$t fills');
      }
    });

    test('writes the outline left to right, filling letters behind it', () {
      final f = brandLoaderFrame(at(0.8));
      expect(f.start, 0);
      expect(f.end, inExclusiveRange(0, 1));
      // The first letter is written and filling; the last isn't started.
      expect(f.fills.first, greaterThan(0));
      expect(f.fills.last, 0);
    });

    test('the whole name is written and filled by 1.5 s', () {
      final f = brandLoaderFrame(at(1.5));
      expect(f.start, 0);
      expect(f.end, 1);
      expect(f.fills, everyElement(closeTo(1, 1e-9)));
    });

    test('just before 1.5 s the last letter is still filling', () {
      expect(brandLoaderFrame(at(1.4)).fills.last, lessThan(1));
    });

    test('holds the full, filled name until 2.0 s', () {
      for (final s in [1.6, 1.8, 1.99]) {
        final f = brandLoaderFrame(at(s));
        expect(f.start, 0, reason: '$s s');
        expect(f.end, 1, reason: '$s s');
        expect(f.fills, everyElement(1), reason: '$s s');
      }
    });

    test('erases in the writing direction, first letter first', () {
      final f = brandLoaderFrame(at(2.5));
      expect(f.start, inExclusiveRange(0, 1));
      expect(f.end, 1);
      expect(f.fills.first, lessThan(f.fills.last));
      expect(f.fills.last, 1);
    });

    test('fills never go backwards while writing, nor up while erasing', () {
      List<double> fillsAt(int ms) => brandLoaderFrame(at(ms / 1000)).fills;
      // Writing, filling and holding: 0 - 1.95 s, in 50 ms steps.
      for (var ms = 0; ms < 1950; ms += 50) {
        final now = fillsAt(ms), later = fillsAt(ms + 50);
        for (var i = 0; i < now.length; i++) {
          expect(later[i], greaterThanOrEqualTo(now[i]), reason: '$ms ms #$i');
        }
      }
      // Erasing: 2.0 - 2.8 s.
      for (var ms = 2000; ms < 2800; ms += 50) {
        final now = fillsAt(ms), later = fillsAt(ms + 50);
        for (var i = 0; i < now.length; i++) {
          expect(later[i], lessThanOrEqualTo(now[i]), reason: '$ms ms #$i');
        }
      }
    });

    test('the visible length rises while writing and falls while erasing', () {
      double visible(double s) {
        final f = brandLoaderFrame(at(s));
        return f.end - f.start;
      }

      expect(visible(0.2), lessThan(visible(0.6)));
      expect(visible(0.6), lessThan(visible(1.0)));
      expect(visible(2.2), greaterThan(visible(2.5)));
      expect(visible(2.5), greaterThan(visible(2.7)));
    });
  });

  group('BrandLoader', () {
    testWidgets('sizes to the width, keeping the logo proportions', (
      tester,
    ) async {
      await _pumpLoader(tester, const BrandLoader(width: 200));

      final size = tester.getSize(find.byType(BrandLoader));
      expect(size.width, 200);
      expect(size.height, closeTo(200 * 56.402 / 229.9, 0.01));
    });

    testWidgets('uses the logo colour by default', (tester) async {
      await _pumpLoader(tester, const BrandLoader());

      expect(_painter(tester).color, AppColors.titleInk);
      expect(_painter(tester).strokeWidth, 1.5);
    });

    testWidgets('passes a custom colour and stroke width to the painter', (
      tester,
    ) async {
      await _pumpLoader(
        tester,
        const BrandLoader(color: Colors.teal, strokeWidth: 3),
      );

      expect(_painter(tester).color, Colors.teal);
      expect(_painter(tester).strokeWidth, 3);
    });

    testWidgets('animates on a loop without errors', (tester) async {
      await _pumpLoader(tester, const BrandLoader());
      final progress = _painter(tester).progress;

      await tester.pump(const Duration(seconds: 1));
      final afterOneSecond = progress.value;
      expect(afterOneSecond, greaterThan(0));

      // Past the end of the first cycle: it wraps around and keeps going.
      await tester.pump(const Duration(milliseconds: 2500));
      expect(progress.value, isNot(afterOneSecond));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('stops its ticker when removed (no leak)', (tester) async {
      await _pumpLoader(tester, const BrandLoader());
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.pumpWidget(const SizedBox());

      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('startAt starts the animation that far into the cycle', (
      tester,
    ) async {
      await _pumpLoader(
        tester,
        const BrandLoader(startAt: Duration(seconds: 1)),
      );
      expect(_painter(tester).progress.value, closeTo(1 / 2.8, 1e-6));

      // And it keeps going from there.
      await tester.pump(const Duration(milliseconds: 500));
      expect(_painter(tester).progress.value, closeTo(1.5 / 2.8, 1e-3));
    });

    testWidgets('startAt wraps around the cycle', (tester) async {
      await _pumpLoader(
        tester,
        const BrandLoader(startAt: Duration(milliseconds: 2800 + 700)),
      );
      expect(_painter(tester).progress.value, closeTo(0.7 / 2.8, 1e-6));
    });

    testWidgets('with reduce motion on, shows the whole filled logo, still', (
      tester,
    ) async {
      await _pumpLoader(tester, const BrandLoader(), disableAnimations: true);

      expect(tester.binding.transientCallbackCount, 0);
      final frame = brandLoaderFrame(_painter(tester).progress.value);
      expect(frame.start, 0);
      expect(frame.end, 1);
      expect(frame.fills, everyElement(1));
    });

    testWidgets('is announced as "Loading"', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpLoader(tester, const BrandLoader());

      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      semantics.dispose();
    });
  });

  testWidgets('HomeScreen startup shows the startup loader, not a spinner', (
    tester,
  ) async {
    addTearDown(StartupLoader.resetClock);
    final business = Business(
      id: 'b1',
      ownerId: 'o1',
      name: 'Acme',
      currencyRate: 89500,
      createdAt: DateTime(2026),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentBusinessProvider.overrideWithValue(business),
          hasPermissionProvider.overrideWith((ref, key) => false),
          sessionActionsProvider.overrideWith(_NeverFinishingSession.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          home: HomeScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(StartupLoader), findsOneWidget);
    expect(find.byType(BrandLoader), findsOneWidget);
    expect(find.text('Sell. Stock. Grow.'), findsOneWidget);
    expect(find.text('Setting up local database...'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
