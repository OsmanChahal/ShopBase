import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../widgets/offline_scope_boundary.dart';
import 'exchange_rate_form.dart';
import 'lbp_rounding_picker.dart';

/// The exchange-rate editor in a bottom sheet, opened from the side menu.
Future<void> showExchangeRateSheet(BuildContext context) =>
    _showSettingSheet(context, const ExchangeRateForm());

/// The LBP change-rounding choice in a bottom sheet, opened from the side
/// menu.
Future<void> showLbpRoundingSheet(BuildContext context) =>
    _showSettingSheet(context, const LbpRoundingPicker());

Future<void> _showSettingSheet(BuildContext context, Widget form) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.baseWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (sheetContext) => Padding(
      // Sits on top of the keyboard, so the field stays visible.
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: OfflineScopeBoundary(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: form,
        ),
      ),
    ),
  );
}
