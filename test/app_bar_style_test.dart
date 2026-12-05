import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/theme/app_bar_style.dart';
import 'package:crm_pos/theme/app_colors.dart';

/// Same app bar / tab bar theme as the app, minus Google Fonts (which can't
/// load in tests).
ThemeData _theme() => ThemeData(
  useMaterial3: true,
  appBarTheme: buildAppBarTheme(const TextStyle()),
  tabBarTheme: buildTabBarTheme(),
);

TextStyle _styleOf(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!;

/// Opens [screen] as a pushed route, so its app bar shows a back button.
Future<void> _pumpPushed(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: _theme(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => screen)),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Material _appBarMaterial(WidgetTester tester) => tester.widget<Material>(
  find
      .descendant(of: find.byType(AppBar), matching: find.byType(Material))
      .first,
);

void main() {
  testWidgets('title uses the Inventory header style', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(appBar: AppBar(title: const Text('Customers'))),
      ),
    );

    final style = _styleOf(tester, 'Customers');
    expect(style.fontSize, 30);
    expect(style.fontWeight, FontWeight.w800);
    expect(style.letterSpacing, -0.5);
    expect(style.color, AppColors.titleInk);
  });

  testWidgets('bar has no colour and stays flat when content scrolls under', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: Scaffold(
          appBar: AppBar(title: const Text('Expenses')),
          body: ListView(
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 60, child: Text('row $i')),
            ],
          ),
        ),
      ),
    );

    expect(_appBarMaterial(tester).color, Colors.transparent);
    expect(_appBarMaterial(tester).elevation, 0);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(_appBarMaterial(tester).color, Colors.transparent);
    expect(_appBarMaterial(tester).elevation, 0);
  });

  testWidgets('back button and action icons are dark', (tester) async {
    await _pumpPushed(
      tester,
      Scaffold(
        appBar: AppBar(
          title: const Text('Sales History'),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: () {}),
          ],
        ),
      ),
    );

    final backIcon = find.descendant(
      of: find.byType(BackButton),
      matching: find.byType(Icon),
    );
    expect(IconTheme.of(tester.element(backIcon)).color, AppColors.titleInk);
    expect(
      IconTheme.of(tester.element(find.byIcon(Icons.refresh))).color,
      AppColors.titleInk,
    );
  });

  testWidgets('tabs: selected purple, unselected grey', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(),
        home: DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Manage Staff'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Staff Members'),
                  Tab(text: 'Invitations'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(_styleOf(tester, 'Staff Members').color, AppColors.primaryPurple);
    expect(_styleOf(tester, 'Invitations').color, AppColors.textSecondary);
  });

  testWidgets('long title on a narrow phone is cut off with "…", no overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const title = 'Register as Staff Member Profile';
    await _pumpPushed(
      tester,
      Scaffold(
        appBar: AppBar(
          title: const Text(title),
          actions: [
            IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
            IconButton(icon: const Icon(Icons.swap_horiz), onPressed: () {}),
            IconButton(icon: const Icon(Icons.delete), onPressed: () {}),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
    expect(paragraph.overflow, TextOverflow.ellipsis);
    expect(paragraph.softWrap, isFalse);
  });
}
