import 'package:crm_pos/widgets/side_menu/side_menu_button.dart';
import 'package:crm_pos/widgets/side_menu/side_menu_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../helpers/l10n.dart';

/// A page whose app bar uses [sideMenuButton], as the Home tabs do.
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: sideMenuButton(context), title: const Text('Tab')),
  );
}

void main() {
  testWidgets('outside a side menu there is no button', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: _Page(),
      ),
    );

    expect(find.byTooltip('Open menu'), findsNothing);
    expect(tester.widget<AppBar>(find.byType(AppBar)).leading, isNull);
  });

  testWidgets('inside a side menu the button opens it', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: SideMenuShell(menu: Text('Menu'), child: _Page()),
      ),
    );

    final button = find.byTooltip('Open menu');
    expect(button, findsOneWidget);
    final size = tester.getSize(
      find.ancestor(of: button, matching: find.byType(IconButton)),
    );
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('side-menu-barrier')), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
  });
}
