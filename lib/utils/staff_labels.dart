// Staff permission and status names in the user's language. The stored keys
// and status values (a contract with the database) never change.

import '../constants/permissions.dart';
import '../l10n/app_localizations.dart';

/// The name of permission [key]. [detailed] adds what it allows, as the
/// add-staff flow shows it. A key without a name here shows as stored.
String permissionLabel(
  AppLocalizations l,
  String key, {
  bool detailed = false,
}) => switch (key) {
  Permissions.viewDashboard => l.permissionViewDashboard,
  Permissions.viewCrmOverview => l.permissionViewCrmOverview,
  Permissions.manageCustomers =>
    detailed
        ? l.permissionManageCustomersDetailed
        : l.permissionManageCustomers,
  Permissions.viewInventory => l.permissionViewInventory,
  Permissions.editInventory =>
    detailed ? l.permissionEditInventoryDetailed : l.permissionEditInventory,
  Permissions.usePos =>
    detailed ? l.permissionUsePosDetailed : l.permissionUsePos,
  Permissions.processRefunds =>
    detailed ? l.permissionProcessRefundsDetailed : l.permissionProcessRefunds,
  Permissions.manageExpenses => l.permissionManageExpenses,
  _ => key,
};

/// A staff member's or invitation's [status], lower-case in English
/// ("awaiting approval"). An unknown status shows as stored.
String staffStatusLabel(AppLocalizations l, String status) => switch (status) {
  'invited' => l.staffStatusInvited,
  'awaiting_approval' => l.staffStatusAwaiting,
  'accepted' => l.staffStatusAccepted,
  'active' => l.staffStatusActive,
  'declined' => l.staffStatusDeclined,
  'inactive' => l.staffStatusInactive,
  _ => status,
};
