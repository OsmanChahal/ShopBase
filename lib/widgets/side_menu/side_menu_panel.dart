import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../constants/business_types.dart';
import '../../l10n/app_localizations.dart';
import '../../models/business.dart';
import '../../providers/auth_provider.dart';
import '../../screens/manage_staff_screen.dart';
import '../../screens/settings/business_profile_screen.dart';
import '../../screens/settings/lbp_rounding_picker.dart';
import '../../screens/settings/manage_tags_screen.dart';
import '../../screens/settings/setting_sheets.dart';
import '../../screens/settings/sign_out_flow.dart';
import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';
import '../language_sheet.dart';
import 'side_menu_shell.dart';
import '../ltr_text.dart';

/// The side menu's content: the business, its settings, the app language and
/// Sign out. Staff see only the business, the language and Sign out.
class SideMenuPanel extends ConsumerWidget {
  const SideMenuPanel({super.key});

  /// Up to two initials from the business name, e.g. "Al Saif Shop" → "AS".
  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.take(2).map((w) => w[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(currentBusinessProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final l = AppLocalizations.of(context);
    final rounding = business?.lbpChangeRounding ?? 1;

    // Closes the menu at once, then opens what was tapped on top of the app.
    void go(void Function() open) {
      SideMenuScope.maybeOf(context)?.close(animate: false);
      open();
    }

    void push(Widget page) => go(
      () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => page)),
    );

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(business: business, showPlan: isAdmin),
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 16, 12, 8),
              children: [
                if (isAdmin) ...[
                  _SectionTitle(l.menuSectionBusiness),
                  _MenuItem(
                    key: const Key('menu-profile'),
                    icon: Icons.storefront_outlined,
                    label: l.menuBusinessProfile,
                    onTap: () => push(const BusinessProfileScreen()),
                  ),
                  _MenuItem(
                    key: const Key('menu-rate'),
                    icon: Icons.currency_exchange_rounded,
                    label: l.menuExchangeRate,
                    value: business == null
                        ? null
                        : formatLbpFull(business.currencyRate),
                    onTap: () => go(() => showExchangeRateSheet(context)),
                  ),
                  _MenuItem(
                    key: const Key('menu-rounding'),
                    icon: Icons.price_change_outlined,
                    label: l.menuChangeRounding,
                    value: rounding == 1
                        ? l.menuRoundingNone
                        : lbpRoundingLabel(rounding),
                    onTap: () => go(() => showLbpRoundingSheet(context)),
                  ),
                  const SizedBox(height: 16),
                  _SectionTitle(l.menuSectionTeam),
                  _MenuItem(
                    key: const Key('menu-staff'),
                    icon: Icons.people_outline,
                    label: l.menuManageStaff,
                    onTap: () => push(const ManageStaffScreen()),
                  ),
                  _MenuItem(
                    key: const Key('menu-tags'),
                    icon: Icons.sell_outlined,
                    label: l.menuManageTags,
                    onTap: () => push(const ManageTagsScreen()),
                  ),
                  const SizedBox(height: 16),
                  _SectionTitle(l.menuSectionPlan),
                  _MenuItem(
                    key: const Key('menu-plan'),
                    icon: Icons.workspace_premium_outlined,
                    label: l.menuSubscription,
                    value: l.menuSeePlans,
                    onTap: () => go(
                      () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l.menuPlansComingSoon),
                          behavior: SnackBarBehavior.floating,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _SectionTitle(l.menuSectionApp),
                _MenuItem(
                  key: const Key('menu-language'),
                  icon: Icons.language_rounded,
                  label: l.menuLanguage,
                  value: currentLanguageName(context),
                  onTap: () => go(() => showLanguageSheet(context)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Divider(
                  height: 1,
                  color: AppColors.menuText.withValues(alpha: 0.12),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('menu-sign-out'),
                  // The menu stays open behind the confirmation; signing out
                  // replaces the whole app anyway.
                  onPressed: () => confirmAndSignOut(context, ref),
                  icon: const LogoutIcon(),
                  label: Text(l.menuSignOut),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.menuDanger,
                    alignment: AlignmentDirectional.centerStart,
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 14,
                    ),
                    side: BorderSide(
                      color: AppColors.menuDanger.withValues(alpha: 0.35),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.business, required this.showPlan});

  final Business? business;
  final bool showPlan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = business?.name ?? '';
    final initials = SideMenuPanel.initials(name);
    final type = business?.businessType;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.screenBackground,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: initials.isEmpty
                    ? const Icon(
                        Icons.storefront_outlined,
                        color: AppColors.primaryPurple,
                      )
                    : Text(
                        initials,
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.primaryPurple,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (type != null && type.isNotEmpty)
                      Text(
                        businessTypeLabel(AppLocalizations.of(context), type),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.menuTextMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (showPlan) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.emeraldGreen.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    size: 14,
                    color: AppColors.menuBadgeText,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      AppLocalizations.of(context).menuFreeTrial,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.menuBadgeText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 6),
      child: Semantics(
        header: true,
        child: Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.menuTextMuted,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 6),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.menuIconSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: AppColors.menuTextMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.menuText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    value!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.menuTextMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
