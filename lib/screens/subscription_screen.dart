import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Placeholder subscription screen shown after registration.
/// Whish Pay integration is not built yet — the pay button is disabled
/// and the user can skip to enter the app via "Continue" / "Skip for now."
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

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
                    const Spacer(flex: 2),

                    // Icon
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        size: 56,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Title
                    Text(
                      l.subscribeTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      l.subscribeBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textGray,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const Spacer(flex: 2),

                    // Whish Pay button — disabled, coming soon
                    Opacity(
                      opacity: 0.45,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: null, // Disabled — no integration yet
                          icon: const Icon(Icons.payment_rounded),
                          label: Text(l.subscribePayWithWhish),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            disabledBackgroundColor: AppColors.primaryPurple,
                            disabledForegroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.subscribeComingSoon,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.inactiveGray,
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Continue / Skip button — active, lets pilot testers through
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () {
                          // Pop everything and let the auth listener in app.dart
                          // rebuild to the authenticated HomeScreen.
                          Navigator.of(
                            context,
                          ).popUntil((route) => route.isFirst);
                        },
                        child: Text(l.subscribeSkip),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.subscribeLater,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.inactiveGray,
                        fontSize: 12,
                      ),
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
