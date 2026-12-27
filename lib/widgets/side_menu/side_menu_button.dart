import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'side_menu_shell.dart';

/// The app-bar button that opens the side menu.
///
/// Returns null when [context] isn't inside a [SideMenuShell] (pushed pages,
/// screens tested on their own), so the app bar keeps its normal layout
/// there. Every Home tab passes it as its `AppBar.leading`; give new tabs the
/// same.
Widget? sideMenuButton(BuildContext context) {
  final menu = SideMenuScope.maybeOf(context);
  if (menu == null) return null;
  return IconButton(
    icon: const Icon(Icons.menu_rounded),
    tooltip: AppLocalizations.of(context).menuOpen,
    onPressed: menu.open,
  );
}
