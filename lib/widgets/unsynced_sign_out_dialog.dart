import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../providers/session_provider.dart';

/// Explains why sign-out was blocked by unsynced changes.
///
/// When only failed (unsyncable) changes remain, offers "Discard & sign out"
/// and returns true if the user chose it. When changes are still pending,
/// it only tells the user to reconnect and returns false.
Future<bool> showUnsyncedSignOutDialog(
  BuildContext context,
  SignOutOutcome outcome,
) async {
  final l = AppLocalizations.of(context);
  final onlyFailed = outcome.pending == 0;
  final discard = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.signOutBlockedTitle),
      content: Text(
        onlyFailed
            ? l.signOutUnsyncedFailed(outcome.failed)
            : l.signOutUnsyncedPending(outcome.pending),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(onlyFailed ? l.commonCancel : l.commonOk),
        ),
        if (onlyFailed)
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l.signOutDiscard),
          ),
      ],
    ),
  );
  return discard == true;
}
