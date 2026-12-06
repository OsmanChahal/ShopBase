import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

/// Text styles shared across screens.
class AppTextStyles {
  /// Screen title used by every app bar and in-page header: fixed 28px,
  /// extra-bold, plum. Titles too long for the space end with "…" (AppBar
  /// does this). Has no font family on purpose: it inherits the app font
  /// (Inter) from the theme.
  static const TextStyle screenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColors.titleInk,
  );
}

/// App bar look for the whole app: no bar colour (the page background shows
/// through, like the Inventory header), a large plum title and dark icons.
///
/// [fontBase] supplies the font family (Inter in the app); the title takes
/// its size, weight and colour from [AppTextStyles.screenTitle].
AppBarTheme buildAppBarTheme(TextStyle fontBase) {
  return AppBarTheme(
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    // Stay flat (no tint or shadow) when content scrolls under the bar.
    scrolledUnderElevation: 0,
    foregroundColor: AppColors.titleInk,
    iconTheme: const IconThemeData(color: AppColors.titleInk),
    actionsIconTheme: const IconThemeData(color: AppColors.titleInk),
    centerTitle: false,
    // Lines the title up with the Inventory header's 20px padding.
    titleSpacing: 20,
    toolbarHeight: 64,
    titleTextStyle: fontBase.merge(AppTextStyles.screenTitle),
    // Dark status bar icons, since the bar is now light.
    systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
    ),
  );
}

/// Tab bars inside the light app bars (e.g. Manage Staff).
TabBarThemeData buildTabBarTheme() {
  return const TabBarThemeData(
    labelColor: AppColors.primaryPurple,
    unselectedLabelColor: AppColors.textSecondary,
    indicatorColor: AppColors.primaryPurple,
    dividerColor: AppColors.borderLight,
  );
}
