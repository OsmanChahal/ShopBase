import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/session_provider.dart';
import '../../widgets/unsynced_sign_out_dialog.dart';

/// Asks, then signs out. When there is unsynced data, offers to discard it.
/// Returns true once signed out, so the caller can close what it opened.
Future<bool> confirmAndSignOut(BuildContext context, WidgetRef ref) async {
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
