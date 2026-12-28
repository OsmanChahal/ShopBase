import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/error_text.dart';

/// The LBP per USD exchange rate, when it was last updated, and Save.
class ExchangeRateForm extends ConsumerStatefulWidget {
  const ExchangeRateForm({super.key});

  @override
  ConsumerState<ExchangeRateForm> createState() => _ExchangeRateFormState();
}

class _ExchangeRateFormState extends ConsumerState<ExchangeRateForm> {
  late TextEditingController _rateController;

  bool _isSavingRate = false;
  String? _rateErrorText;

  @override
  void initState() {
    super.initState();
    final business = ref.read(currentBusinessProvider);
    _rateController = TextEditingController(
      text: business?.currencyRate.toStringAsFixed(0) ?? '',
    );
  }

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  String _formatUpdatedAt(AppLocalizations l, DateTime? updatedAt) {
    if (updatedAt == null) return l.rateNeverUpdated;

    final now = DateTime.now();
    final local = updatedAt.toLocal();
    final diff = now.difference(local);

    if (diff.inMinutes < 1) {
      return l.rateJustNow;
    }
    if (diff.inMinutes < 60) {
      return l.rateMinutesAgo(diff.inMinutes);
    }
    if (diff.inHours < 24) {
      return l.rateHoursAgo(diff.inHours);
    }
    if (diff.inDays < 7) {
      return l.rateDaysAgo(diff.inDays);
    }

    return '${local.day}/${local.month}/${local.year}';
  }

  Future<void> _saveRate() async {
    final l = AppLocalizations.of(context);
    final text = _rateController.text.trim();
    if (text.isEmpty) {
      setState(() => _rateErrorText = l.rateRequired);
      return;
    }

    final rate = double.tryParse(text);
    if (rate == null || rate <= 0) {
      setState(() => _rateErrorText = l.rateInvalid);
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
            content: Text(l.rateSaved(rate.toStringAsFixed(0))),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final business = ref.watch(currentBusinessProvider);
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
                Icons.currency_exchange_rounded,
                size: 20,
                color: AppColors.primaryPurple,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.rateTitle,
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
              Icon(Icons.access_time, size: 14, color: AppColors.textGray),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  l.rateLastUpdated(
                    _formatUpdatedAt(l, business?.currencyRateUpdatedAt),
                  ),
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
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
            ],
            decoration: InputDecoration(
              prefixText: l.ratePrefix,
              prefixStyle: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.accentDark,
              ),
              hintText: l.rateHint,
              errorText: _rateErrorText,
              suffixText: l.rateSuffix,
              suffixStyle: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textGray,
              ),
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
                  : Text(l.rateSave),
            ),
          ),
        ],
      ),
    );
  }
}
