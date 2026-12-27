import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../theme/app_colors.dart';
import 'stat_badge.dart';
import 'ltr_text.dart';

/// Reusable customer list tile with avatar (initials circle), name, phone, and optional status badge.
class CustomerListTile extends StatelessWidget {
  final Customer customer;
  final String? statusLabel;
  final StatBadge? trailingBadge;
  final VoidCallback onTap;

  const CustomerListTile({
    super.key,
    required this.customer,
    this.statusLabel,
    this.trailingBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      // Own (transparent) Material so the tap ripple shows above the card's
      // white background instead of being hidden behind it.
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryPurple.withValues(alpha: 0.1),
            child: Text(
              initial,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.primaryPurple,
              ),
            ),
          ),
          title: Text(
            customer.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: customer.phone != null && customer.phone!.isNotEmpty
              ? LtrText(
                  customer.phone!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                )
              : null,
          trailing: trailingBadge != null || statusLabel != null
              // Capped and shrunk to fit, so the name keeps its room on small
              // phones and with large text.
              ? ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child:
                        trailingBadge ?? StatBadge.purple(label: statusLabel!),
                  ),
                )
              : const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary, size: 20),
        ),
      ),
    );
  }
}
