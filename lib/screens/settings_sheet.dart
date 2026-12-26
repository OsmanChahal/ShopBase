import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../providers/session_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/business_types.dart';
import '../models/tag.dart';
import '../providers/auth_provider.dart';
import '../providers/tag_provider.dart';
import '../services/auth_service.dart' show kLbpRoundingSteps;
import '../theme/app_colors.dart';
import '../widgets/offline_scope_boundary.dart';
import 'manage_staff_screen.dart';
import '../utils/error_text.dart';
import '../widgets/unsynced_sign_out_dialog.dart';

part 'settings/manage_tags_section.dart';

class SettingsSheet extends ConsumerStatefulWidget {
  const SettingsSheet({super.key});

  @override
  ConsumerState<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<SettingsSheet> {
  late TextEditingController _businessNameController;
  late TextEditingController _customBusinessTypeController;
  late TextEditingController _rateController;

  String? _selectedBusinessType;
  bool _isSavingName = false;
  String? _nameErrorText;

  bool _isSavingType = false;
  String? _businessTypeErrorText;

  bool _isSavingRate = false;
  String? _rateErrorText;

  bool _isSavingRounding = false;
  String? _roundingErrorText;

  @override
  void initState() {
    super.initState();
    final business = ref.read(currentBusinessProvider);
    _businessNameController = TextEditingController(text: business?.name ?? '');
    _rateController = TextEditingController(
      text: business?.currencyRate.toStringAsFixed(0) ?? '',
    );

    final currentType = business?.businessType;
    if (currentType != null && currentType.isNotEmpty) {
      if (kBusinessTypes.contains(currentType)) {
        _selectedBusinessType = currentType;
        _customBusinessTypeController = TextEditingController();
      } else {
        _selectedBusinessType = kOtherBusinessType;
        _customBusinessTypeController = TextEditingController(
          text: currentType,
        );
      }
    } else {
      _selectedBusinessType = null;
      _customBusinessTypeController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _customBusinessTypeController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  String _formatUpdatedAt(DateTime? updatedAt) {
    if (updatedAt == null) return 'Never updated';

    final now = DateTime.now();
    final local = updatedAt.toLocal();
    final diff = now.difference(local);

    if (diff.inMinutes < 1) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} min ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
    }

    return '${local.day}/${local.month}/${local.year}';
  }

  Future<void> _saveBusinessName() async {
    final name = _businessNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameErrorText = 'Business name cannot be empty');
      return;
    }

    setState(() {
      _isSavingName = true;
      _nameErrorText = null;
    });

    try {
      await ref.read(authProvider.notifier).updateBusinessName(name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Business name updated successfully'),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _nameErrorText = errorText(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingName = false);
      }
    }
  }

  Future<void> _saveBusinessType() async {
    if (_selectedBusinessType == null || _selectedBusinessType!.isEmpty) {
      setState(() => _businessTypeErrorText = 'Please select a business type');
      return;
    }

    final String typeToSave;
    if (_selectedBusinessType == kOtherBusinessType) {
      final customText = _customBusinessTypeController.text.trim();
      if (customText.isEmpty) {
        setState(
          () => _businessTypeErrorText = 'Please specify your business type',
        );
        return;
      }
      typeToSave = customText;
    } else {
      typeToSave = _selectedBusinessType!;
    }

    setState(() {
      _isSavingType = true;
      _businessTypeErrorText = null;
    });

    try {
      await ref.read(authProvider.notifier).updateBusinessType(typeToSave);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Business type updated successfully'),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _businessTypeErrorText = errorText(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingType = false);
      }
    }
  }

  Future<void> _saveRate() async {
    final text = _rateController.text.trim();
    if (text.isEmpty) {
      setState(() => _rateErrorText = 'Please enter a rate');
      return;
    }

    final rate = double.tryParse(text);
    if (rate == null || rate <= 0) {
      setState(() => _rateErrorText = 'Enter a valid positive number');
      return;
    }

    setState(() {
      _isSavingRate = true;
      _rateErrorText = null;
    });

    try {
      await ref.read(authProvider.notifier).updateCurrencyRate(rate);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Exchange rate updated to ${rate.toStringAsFixed(0)} LBP/USD',
            ),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _rateErrorText = errorText(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingRate = false);
      }
    }
  }

  /// Label for an LBP rounding step: "None" for 1, else "5,000".
  static String _roundingLabel(int step) => step == 1
      ? 'None'
      : step.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
        );

  Future<void> _saveRounding(int step) async {
    setState(() {
      _isSavingRounding = true;
      _roundingErrorText = null;
    });
    try {
      await ref.read(authProvider.notifier).updateLbpRounding(step);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              step == 1
                  ? 'Change rounding turned off'
                  : 'Change rounding set to ${_roundingLabel(step)} LBP',
            ),
            backgroundColor: AppColors.statusSuccess,
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _roundingErrorText = errorText(e));
    } finally {
      if (mounted) setState(() => _isSavingRounding = false);
    }
  }

  /// Owner's choice of the step LBP change is rounded down to.
  Widget _roundingCard(ThemeData theme, int current) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.price_change_outlined,
                size: 20,
                color: AppColors.primaryPurple,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Change rounding (LBP)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_isSavingRounding)
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'LBP change is rounded down to this amount. The shop keeps the '
            'difference.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textGray,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final step in kLbpRoundingSteps)
                ChoiceChip(
                  key: Key('lbp-rounding-$step'),
                  label: Text(_roundingLabel(step)),
                  selected: step == current,
                  // The current chip stays enabled (a disabled chip looks
                  // greyed out) but tapping it again does nothing.
                  onSelected: _isSavingRounding
                      ? null
                      : (_) {
                          if (step != current) _saveRounding(step);
                        },
                ),
            ],
          ),
          if (_roundingErrorText != null) ...[
            const SizedBox(height: 8),
            Text(
              _roundingErrorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.statusError,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Subscription plans comparison is coming soon!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final nav = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final outcome = await ref.read(sessionActionsProvider).signOut();
      if (outcome.signedOut) {
        if (mounted) nav.pop(); // close the settings sheet
        return;
      }
      if (!mounted) return;
      await _showUnsyncedDialog(outcome, nav);
    }
  }

  Future<void> _showUnsyncedDialog(
    SignOutOutcome outcome,
    NavigatorState nav,
  ) async {
    final discard = await showUnsyncedSignOutDialog(context, outcome);
    if (discard) {
      final result = await ref
          .read(sessionActionsProvider)
          .signOut(discardUnsynced: true);
      if (result.signedOut && mounted) nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final business = ref.watch(currentBusinessProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    // Same height as before, but never taller than the space above the
    // keyboard, so the field being typed in stays visible.
    final sheetHeight = math.min(
      media.size.height * (isAdmin ? 0.70 : 0.35),
      (media.size.height - media.padding.top - keyboard).clamp(
        0.0,
        double.infinity,
      ),
    );

    return Container(
      height: sheetHeight,
      // Sits on top of the keyboard.
      margin: EdgeInsets.only(bottom: keyboard),
      decoration: const BoxDecoration(
        color: AppColors.baseWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Icon(
                  Icons.settings_outlined,
                  color: AppColors.primaryPurple,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Settings',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),

          // Scrollable body
          Expanded(
            child: OfflineScopeBoundary(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 20,
                  bottom: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isAdmin) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _confirmSignOut,
                          icon: const Icon(Icons.logout),
                          label: const Text('Sign Out'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.statusError,
                            side: const BorderSide(
                              color: AppColors.statusError,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ] else ...[
                      // 1. Subscription Plan Section
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withValues(
                            alpha: 0.05,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.primaryPurple.withValues(
                              alpha: 0.15,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.workspace_premium_rounded,
                                  size: 22,
                                  color: AppColors.primaryPurple,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Current Plan',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textGray,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Shrinks rather than pushing the row past
                                // the edge at large text.
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryPurple,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'Free Trial',
                                        maxLines: 1,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // 2. See other plans button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _showComingSoon,
                                icon: const Icon(
                                  Icons.stars_outlined,
                                  size: 18,
                                ),
                                label: const Text('See other plans'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 3. Edit Business Profile Section
                      Text(
                        'BUSINESS PROFILE',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.textGray,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.baseWhite,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderGray),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _businessNameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: 'Business Name',
                                prefixIcon: const Icon(
                                  Icons.storefront_outlined,
                                ),
                                errorText: _nameErrorText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isSavingName
                                    ? null
                                    : _saveBusinessName,
                                child: _isSavingName
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Save Business Name'),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Divider(height: 1),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedBusinessType,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Business Type',
                                prefixIcon: const Icon(Icons.category_outlined),
                                errorText: _businessTypeErrorText,
                              ),
                              items: [
                                ...kBusinessTypes.map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(
                                      type,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                const DropdownMenuItem(
                                  value: kOtherBusinessType,
                                  child: Text(kOtherBusinessType),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedBusinessType = value;
                                  _businessTypeErrorText = null;
                                });
                              },
                            ),
                            if (_selectedBusinessType ==
                                kOtherBusinessType) ...[
                              const SizedBox(height: 12),
                              TextField(
                                controller: _customBusinessTypeController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Specify Business Type',
                                  prefixIcon: Icon(Icons.edit_outlined),
                                  hintText: 'e.g. Pet Salon, Antique Shop',
                                ),
                                onChanged: (_) {
                                  if (_businessTypeErrorText != null) {
                                    setState(
                                      () => _businessTypeErrorText = null,
                                    );
                                  }
                                },
                              ),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isSavingType
                                    ? null
                                    : _saveBusinessType,
                                child: _isSavingType
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Save Business Type'),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── MANAGE STAFF ────────────────────────────────────
                      Text(
                        'MANAGE STAFF',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.textGray,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.baseWhite,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderGray),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.people_outline,
                                  size: 20,
                                  color: AppColors.primaryPurple,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Staff Accounts',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Invite and manage staff members for this business.',
                              style: TextStyle(
                                color: AppColors.textGray,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const ManageStaffScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.group_add_outlined,
                                  size: 18,
                                ),
                                label: const Text('Manage Staff'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── MANAGE TAGS ─────────────────────────────────────
                      Text(
                        'MANAGE TAGS',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.textGray,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ManageTagsSection(),

                      const SizedBox(height: 24),

                      // 4. Currency Rate Editor Section
                      Text(
                        'CURRENCY & RATE',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.textGray,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.baseWhite,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.borderGray),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.currency_exchange_rounded,
                                  size: 20,
                                  color: AppColors.primaryPurple,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Exchange Rate (LBP per USD)',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const SizedBox(width: 28),
                                Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: AppColors.textGray,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Last updated: ${_formatUpdatedAt(business?.currencyRateUpdatedAt)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textGray,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _rateController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[\d.]'),
                                ),
                              ],
                              decoration: InputDecoration(
                                prefixText: 'LBP ',
                                prefixStyle: theme.textTheme.bodyLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.accentDark,
                                    ),
                                hintText: 'e.g. 89500',
                                errorText: _rateErrorText,
                                suffixText: '= 1 USD',
                                suffixStyle: theme.textTheme.bodySmall
                                    ?.copyWith(color: AppColors.textGray),
                              ),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isSavingRate ? null : _saveRate,
                                child: _isSavingRate
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Save Exchange Rate'),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 4b. LBP change rounding
                      const SizedBox(height: 16),
                      _roundingCard(theme, business?.lbpChangeRounding ?? 1),

                      const SizedBox(height: 28),
                      const Divider(),
                      const SizedBox(height: 12),

                      // 5. Sign Out Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _confirmSignOut,
                          icon: const Icon(Icons.logout),
                          label: const Text('Sign Out'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.statusError,
                            side: const BorderSide(
                              color: AppColors.statusError,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
