import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/session_provider.dart';
import '../../widgets/unsynced_sign_out_dialog.dart';

/// Asks, then signs out. When there is unsynced data, offers to discard it.
/// Returns true once signed out, so the caller can close what it opened.
Future<bool> confirmAndSignOut(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.signOutTitle),
      content: Text(l.signOutConfirm),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).colorScheme.error,
          ),
          child: Text(l.signOutTitle),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;

  final outcome = await ref.read(sessionActionsProvider).signOut();
  if (outcome.signedOut) return true;
  if (!context.mounted) return false;

  final discard = await showUnsyncedSignOutDialog(context, outcome);
  if (!discard) return false;
  final result = await ref
      .read(sessionActionsProvider)
      .signOut(discardUnsynced: true);
  return result.signedOut;
}
