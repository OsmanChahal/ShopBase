import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'l10n/app_localizations.dart';
import 'providers/locale_provider.dart';
import 'providers/auth_provider.dart';
import '/sync/sync_provider.dart'; // adjust path if different
import 'screens/welcome_screen.dart';
import 'screens/no_business_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_bar_style.dart';
import 'theme/app_colors.dart';
import 'widgets/startup_loader.dart';

/// Inter has no Arabic letters; these come from the bundled Noto Sans Arabic.
const arabicFontFallback = ['NotoSansArabic'];

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class CrmPosApp extends ConsumerStatefulWidget {
  const CrmPosApp({super.key});

  @override
  ConsumerState<CrmPosApp> createState() => _CrmPosAppState();
}

class _CrmPosAppState extends ConsumerState<CrmPosApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final orchestrator = ref.read(syncOrchestratorProvider);
    if (state == AppLifecycleState.resumed) {
      orchestrator.onAppResumed();
    } else if (state == AppLifecycleState.paused) {
      orchestrator.onAppPaused();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, (previous, next) {
      if (next.status == AppAuthState.authenticated) {
        ref.read(syncOrchestratorProvider).initialize();
      }
    });

    return MaterialApp(
      title: 'ShopBase',
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      // Null follows the phone; Arabic flips the whole app to right-to-left.
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeResolutionCallback: (device, supported) =>
          resolveAppLocale(device, supported),
      home: _buildHome(ref),
    );
  }

  ThemeData _buildTheme() {
    final colorScheme = ColorScheme.light(
      primary: AppColors.primaryPurple,
      secondary: AppColors.textSecondary,
      error: AppColors.statusError,
      surface: AppColors.cardSurface,
    );

    final interTextTheme = GoogleFonts.interTextTheme().copyWith(
      headlineLarge: GoogleFonts.inter(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w800,
      ),
      headlineMedium: GoogleFonts.inter(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: GoogleFonts.inter(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: GoogleFonts.inter(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: GoogleFonts.inter(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.inter(color: AppColors.textPrimary),
      bodyMedium: GoogleFonts.inter(color: AppColors.textPrimary),
      bodySmall: GoogleFonts.inter(color: AppColors.textSecondary),
      labelSmall: GoogleFonts.inter(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
    final textTheme = interTextTheme.apply(
      fontFamilyFallback: arabicFontFallback,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.screenBackground,
      appBarTheme: buildAppBarTheme(textTheme.bodyMedium!),
      tabBarTheme: buildTabBarTheme(),
      cardTheme: CardThemeData(
        color: AppColors.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.borderLight, width: 1),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            999,
          ), // Pill shape for search inputs
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(
            color: AppColors.primaryPurple,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ).copyWith(fontFamilyFallback: arabicFontFallback),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryPurple,
          side: const BorderSide(color: AppColors.borderLight),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ).copyWith(fontFamilyFallback: arabicFontFallback),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.dividerLight,
        thickness: 1,
        space: 16,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaryPurple,
      ),
    );
  }

  Widget _buildHome(WidgetRef ref) {
    final authState = ref.watch(authProvider);

    switch (authState.status) {
      case AppAuthState.loading:
        return const StartupLoader();
      case AppAuthState.unauthenticated:
        return const WelcomeScreen();
      case AppAuthState.authenticated:
        return const HomeScreen();
      case AppAuthState.noBusinessFound:
        return const NoBusinessScreen();
    }
  }
}
