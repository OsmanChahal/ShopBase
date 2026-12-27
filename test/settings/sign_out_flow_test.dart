import 'package:crm_pos/providers/session_provider.dart';
import 'package:crm_pos/screens/settings/sign_out_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';

/// Answers each signOut call from [outcomes] in turn and records the calls.
class _ScriptedSession extends SessionActions {
  _ScriptedSession(super.ref, this.outcomes);

  final List<SignOutOutcome> outcomes;

  @override
  Future<SignOutOutcome> signOut({bool discardUnsynced = false}) async {
    _calls.add(discardUnsynced);
    return outcomes[_calls.length - 1];
  }
}

/// The discardUnsynced flag of each signOut call, in order.
final _calls = <bool>[];
bool? _result;

Future<void> _pump(WidgetTester tester, List<SignOutOutcome> outcomes) async {
  _result = null;
  _calls.clear();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionActionsProvider.overrideWith(
          (ref) => _ScriptedSession(ref, outcomes),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: Consumer(
          builder: (context, ref, _) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  _result = await confirmAndSignOut(context, ref),
              child: const Text('Go'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Go'));
  await tester.pumpAndSettle();
}

Future<void> _tapDialog(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(TextButton, label).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Cancel does nothing', (tester) async {
    await _pump(tester, const [SignOutOutcome.done()]);
    expect(find.text('Are you sure you want to sign out?'), findsOneWidget);

    await _tapDialog(tester, 'Cancel');

    expect(_result, isFalse);
    expect(_calls, isEmpty);
  });

  testWidgets('confirming signs out', (tester) async {
    await _pump(tester, const [SignOutOutcome.done()]);

    await _tapDialog(tester, 'Sign Out');

    expect(_result, isTrue);
    expect(_calls, [false]);
  });

  testWidgets('pending changes: explains and stays signed in', (tester) async {
    await _pump(tester, const [SignOutOutcome.blocked(pending: 2, failed: 0)]);
    await _tapDialog(tester, 'Sign Out');

    expect(find.text("Can't sign out yet"), findsOneWidget);
    await _tapDialog(tester, 'OK');

    expect(_result, isFalse);
    expect(_calls, [false]);
  });

  testWidgets('failed changes: discarding signs out', (tester) async {
    await _pump(tester, const [
      SignOutOutcome.blocked(pending: 0, failed: 1),
      SignOutOutcome.done(),
    ]);
    await _tapDialog(tester, 'Sign Out');
    await _tapDialog(tester, 'Discard & sign out');

    expect(_result, isTrue);
    expect(_calls, [false, true]);
  });

  testWidgets('failed changes: cancelling keeps them', (tester) async {
    await _pump(tester, const [SignOutOutcome.blocked(pending: 0, failed: 1)]);
    await _tapDialog(tester, 'Sign Out');
    await _tapDialog(tester, 'Cancel');

    expect(_result, isFalse);
    expect(_calls, [false]);
  });
}
