import 'package:crystal_navigation_bar/crystal_navigation_bar.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// One tab of the home screen: the screen it shows and how it appears in
/// the bottom navigation bar.
class NavTab {
  final Widget screen;
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavTab({
    required this.screen,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Floating, frosted-glass bottom navigation bar shared by every role.
///
/// White frosted glass with a backdrop blur, so content scrolling behind it
/// shows through. Grey icons, with the selected one in the brand purple.
/// The host Scaffold must set `extendBody: true` for that to happen, and tab
/// screens add [navBarBottomInset] to their bottom padding so their last
/// item can scroll clear of the bar.
class AppBottomNav extends StatelessWidget {
  final List<NavTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTap,
  });

  /// Height of the bar itself. The system gesture / button area is added
  /// below it automatically (BottomAppBar wraps it in a SafeArea).
  static const double barHeight = 72;

  /// Opacity of the white glass. High enough that the bar reads as white
  /// over the light screens, low enough that content scrolling behind it
  /// still shows through the blur. Lower = more see-through.
  static const double glassOpacity = 0.3;

  /// Blur strength. Around 10-20 keeps shapes and colours recognisable
  /// through the glass; much higher smears everything into one flat colour,
  /// which looks the same as no blur.
  static const double blurSigma = 9;

  @override
  Widget build(BuildContext context) {
    return CrystalNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      showLabels: false,
      height: barHeight,
      marginR: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      paddingR: const EdgeInsets.only(top: 6, bottom: 6),
      borderRadius: 26,
      blurSigma: blurSigma,
      backgroundColor: Colors.white.withValues(alpha: glassOpacity),
      // Thin edge so the white bar stays defined on white cards.
      borderWidth: 1,
      outlineBorderColor: AppColors.borderLight,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
      // Dark icons on white glass: grey when unselected, brand purple when
      // selected.
      selectedItemColor: AppColors.primaryPurple,
      unselectedItemColor: AppColors.textSecondary,
      indicatorColor: AppColors.primaryPurple,
      splashColor: AppColors.primaryPurple.withValues(alpha: 0.08),
      splashBorderRadius: 18,
      items: [
        for (final tab in tabs)
          CrystalNavigationBarItem(
            icon: tab.activeIcon,
            unselectedIcon: tab.icon,
            // Not shown (labels are off) but read out by screen readers.
            label: tab.label,
          ),
      ],
    );
  }
}

/// Bottom space a tab screen must add to its scrollable content (and to
/// anything pinned at its bottom) so it can scroll clear of the floating
/// navigation bar drawn over it.
///
/// Inside the home Scaffold (`extendBody: true`) the bottom padding equals
/// the bar's full height. While the keyboard is open the bar is hidden behind
/// it, so no extra space is needed.
double navBarBottomInset(BuildContext context) {
  if (View.of(context).viewInsets.bottom > 0) return 0;
  return MediaQuery.paddingOf(context).bottom;
}
