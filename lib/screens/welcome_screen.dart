import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/language_sheet.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'staff_register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languageName = currentLanguageName(context);
    final changeLanguage = AppLocalizations.of(context).languageChange;

    return Scaffold(
      backgroundColor: AppColors.baseWhite,
      body: SafeArea(
        // The Spacers spread the content over the screen when it fits; when
        // it doesn't (small phones, large text) they collapse and it scrolls.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    // Lets people read the app before they sign in.
                    Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: TextButton.icon(
                          key: const Key('welcome-language'),
                          onPressed: () => showLanguageSheet(context),
                          icon: const Icon(Icons.language_rounded, size: 20),
                          label: Text(
                            languageName,
                            semanticsLabel: '$changeLanguage, $languageName',
                          ),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),

                    // App icon
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        size: 72,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // App name
                    Text(
                      'ShopBase',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryPurple,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Tagline
                    Text(
                      'Inventory & customer management\nfor your business',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textGray,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const Spacer(flex: 3),

                    // Register button (primary, more prominent)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen()),
                          );
                        },
                        child: const Text('Create Account'),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Login button (secondary, outlined)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const LoginScreen()),
                          );
                        },
                        child: const Text('Sign In'),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Staff register button
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const StaffRegisterScreen()),
                        );
                      },
                      child: const Text('Join as Staff'),
                    ),

                    const Spacer(flex: 1),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
