import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart' show kLbpRoundingSteps;
import '../../theme/app_colors.dart';
import '../../utils/error_text.dart';

/// Label for an LBP rounding step: "None" (in the user's language) for 1,
/// else "5,000".
String lbpRoundingLabel(AppLocalizations l, int step) => step == 1
    ? l.roundingNone
    : step.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );

/// Owner's choice of the step LBP change is rounded down to.
class LbpRoundingPicker extends ConsumerStatefulWidget {
  const LbpRoundingPicker({super.key});

  @override
  ConsumerState<LbpRoundingPicker> createState() => _LbpRoundingPickerState();
}

class _LbpRoundingPickerState extends ConsumerState<LbpRoundingPicker> {
  bool _isSavingRounding = false;
  String? _roundingErrorText;

  Future<void> _saveRounding(int step) async {
    setState(() {
      _isSavingRounding = true;
      _roundingErrorText = null;
    });
    final l = AppLocalizations.of(context);
    try {
      await ref.read(authProvider.notifier).updateLbpRounding(step);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              step == 1
                  ? l.roundingOff
                  : l.roundingSet(lbpRoundingLabel(l, step)),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = ref.watch(currentBusinessProvider)?.lbpChangeRounding ?? 1;
    final l = AppLocalizations.of(context);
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
                  l.roundingTitle,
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
            l.roundingHelp,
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
                  label: Text(lbpRoundingLabel(l, step)),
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
}
