import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// Icon for a sale's payment type, shared by receipts and sales lists.
IconData paymentTypeIcon(String paymentType) => switch (paymentType) {
  'cash' => Icons.payments_outlined,
  'card' => Icons.credit_card,
  'credit' => Icons.person_outline,
  'split' => Icons.call_split,
  _ => Icons.receipt_long_outlined,
};

/// Background and foreground colours for a payment type's chip.
({Color background, Color foreground}) _paymentTypeColors(String type) =>
    switch (type) {
      'cash' => (
        background: const Color(0xFFF0FDF4),
        foreground: const Color(0xFF16A34A),
      ),
      'card' => (
        background: const Color(0xFFFEF3C7),
        foreground: const Color(0xFFD97706),
      ),
      'credit' => (
        background: AppColors.primaryPurple.withValues(alpha: 0.08),
        foreground: AppColors.primaryPurple,
      ),
      // Blue, so split stands apart from cash green, card amber and credit
      // purple; #1D4ED8 on #EFF6FF is about 6:1 (WCAG AA).
      'split' => (
        background: const Color(0xFFEFF6FF),
        foreground: const Color(0xFF1D4ED8),
      ),
      _ => (background: AppColors.dividerLight, foreground: AppColors.textGray),
    };

/// Small coloured chip (icon + label) showing how a sale was paid.
class PaymentTypeChip extends StatelessWidget {
  const PaymentTypeChip({super.key, required this.paymentType});

  final String paymentType;

  @override
  Widget build(BuildContext context) {
    final colors = _paymentTypeColors(paymentType);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            paymentTypeIcon(paymentType),
            size: 14,
            color: colors.foreground,
          ),
          const SizedBox(width: 4),
          Text(
            paymentTypeLabel(AppLocalizations.of(context), paymentType),
            maxLines: 1,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
