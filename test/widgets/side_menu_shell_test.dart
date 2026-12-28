import 'package:crm_pos/widgets/side_menu/side_menu_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/l10n.dart';

// The test window is 800 x 600, so the app moves aside by 300 when open.

final _menu = find.text('Menu content');
final _barrier = find.byKey(const Key('side-menu-barrier'));
final _navKey = GlobalKey<NavigatorState>();
int _contentTaps = 0;

SideMenuController _controller(WidgetTester tester) =>
    SideMenuScope.of(tester.element(find.text('Open')));

Widget _shell({bool edge = true}) => SideMenuShell(
  edgeSwipeEnabled: edge,
  menu: const Center(child: Text('Menu content')),
  child: Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () => SideMenuScope.of(context).open(),
              child: const Text('Open'),
            ),
            TextButton(
              onPressed: () => _contentTaps++,
              child: const Text('Content'),
            ),
          ],
        ),
      ),
    ),
  ),
);

/// Pumps the shell as a page pushed over a "Root" page, so Back has
/// somewhere to go.
Future<void> _pump(
  WidgetTester tester, {
  bool edge = true,
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
}) async {
  _contentTaps = 0;
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: l10nDelegates,
      supportedLocales: l10nLocales,
      navigatorKey: _navKey,
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
      ),
      home: const Scaffold(body: Text('Root')),
    ),
  );
  _navKey.currentState!.push(
    MaterialPageRoute<void>(builder: (_) => _shell(edge: edge)),
  );
  await tester.pumpAndSettle();
}

Future<void> _slowDrag(WidgetTester tester, Offset from, double dx) async {
  await tester.timedDragFrom(
    from,
    Offset(dx, 0),
    const Duration(milliseconds: 1200),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('starts closed with the menu hidden', (tester) async {
    await _pump(tester);
    expect(_menu, findsNothing);
    expect(_barrier, findsNothing);
    expect(_controller(tester).isOpen, isFalse);
  });

  testWidgets('opens from the controller and moves the app aside', (
    tester,
  ) async {
    await _pump(tester);
    final before = tester.getCenter(find.text('Open'));

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(_menu, findsOneWidget);
    expect(_barrier, findsOneWidget);
    expect(_controller(tester).isOpen, isTrue);
    expect(tester.getCenter(find.text('Open')).dx, greaterThan(before.dx));
  });

  testWidgets('a tap on the app closes the menu without reaching it', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Content'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(_contentTaps, 0);
    expect(_menu, findsNothing);
  });

  testWidgets('a slow drag from the edge past half opens it', (tester) async {
    await _pump(tester);
    await _slowDrag(tester, const Offset(5, 300), 200);
    expect(_menu, findsOneWidget);
  });

  testWidgets('a short slow drag from the edge snaps back', (tester) async {
    await _pump(tester);
    await _slowDrag(tester, const Offset(5, 300), 40);
    expect(_menu, findsNothing);
  });

  testWidgets('a short fast fling from the edge opens it', (tester) async {
    await _pump(tester);
    await tester.flingFrom(const Offset(5, 300), const Offset(60, 0), 1000);
    await tester.pumpAndSettle();
    expect(_menu, findsOneWidget);
  });

  testWidgets('a drag that starts away from the edge does nothing', (
    tester,
  ) async {
    await _pump(tester);
    await _slowDrag(tester, const Offset(100, 300), 250);
    expect(_menu, findsNothing);
  });

  testWidgets('no edge swipe when it is turned off', (tester) async {
    await _pump(tester, edge: false);
    await _slowDrag(tester, const Offset(5, 300), 250);
    expect(_menu, findsNothing);
  });

  testWidgets('dragging toward the start closes it', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await _slowDrag(tester, const Offset(600, 300), -250);

    expect(_menu, findsNothing);
  });

  testWidgets('Back closes the menu first, then leaves the page', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_menu, findsNothing);
    expect(find.text('Open'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsNothing);
    expect(find.text('Root'), findsOneWidget);
  });

  testWidgets('right to left: opens from the right edge', (tester) async {
    await _pump(tester, direction: TextDirection.rtl);

    await _slowDrag(tester, const Offset(5, 300), 200);
    expect(_menu, findsNothing);

    await _slowDrag(tester, const Offset(795, 300), -200);
    expect(_menu, findsOneWidget);
    expect(tester.getCenter(find.text('Open')).dx, lessThan(400));
  });

  testWidgets('with reduce motion it opens in a single frame', (tester) async {
    await _pump(tester, reduceMotion: true);

    await tester.tap(find.text('Open'));
    await tester.pump();
    final afterOneFrame = tester.getCenter(find.text('Open'));
    await tester.pumpAndSettle();

    expect(_menu, findsOneWidget);
    expect(tester.getCenter(find.text('Open')), afterOneFrame);
  });

  testWidgets('close without animation snaps shut', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    _controller(tester).close(animate: false);
    await tester.pump();

    expect(_menu, findsNothing);
    expect(_controller(tester).isOpen, isFalse);
  });

  testWidgets('the app keeps its state while the menu opens and closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: SideMenuShell(
          menu: const SizedBox(),
          child: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  ElevatedButton(
                    onPressed: () => SideMenuScope.of(context).open(),
                    child: const Text('Open'),
                  ),
                  const SizedBox(width: 200, child: TextField()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'kept');

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(_barrier);
    await tester.pumpAndSettle();

    expect(find.text('kept'), findsOneWidget);
  });
}
