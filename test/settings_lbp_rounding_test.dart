import 'dart:convert';

import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/tag_provider.dart';
import 'package:crm_pos/screens/settings_sheet.dart';
import 'package:crm_pos/services/auth_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> _businessRow(int rounding) => {
  'id': 'b1',
  'owner_id': 'o1',
  'name': 'Shop',
  'currency_rate': 89500,
  'created_at': '2026-01-01T00:00:00Z',
  'lbp_change_rounding': rounding,
};

/// AuthService whose session checks never touch a real server, so an
/// AuthNotifier built on it starts quietly.
class _QuietAuthService extends AuthService {
  // No token auto-refresh: its timer would outlive a widget test.
  _QuietAuthService()
    : super(
        SupabaseClient(
          'http://fake.local',
          'key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  @override
  Session? getCurrentSession() => null;

  @override
  Stream<AuthState> get onAuthStateChange => const Stream.empty();
}

/// Starts signed in with [business] and records rounding updates.
class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(Business business, {this.fail = false})
    : super(_QuietAuthService()) {
    state = AuthBusinessState.authenticated(business, null);
  }

  final bool fail;
  final calls = <int>[];

  @override
  Future<void> updateLbpRounding(int step) async {
    calls.add(step);
    if (fail) throw Exception('Failed to update change rounding.');
    state = AuthBusinessState.authenticated(
      state.business!.copyWith(lbpChangeRounding: step),
      null,
    );
  }
}

void main() {
  group('AuthService.updateLbpRounding', () {
    late List<http.Request> requests;

    AuthService serviceAnswering(int rounding) {
      requests = [];
      final client = SupabaseClient(
        'http://fake.local',
        'key',
        httpClient: MockClient((request) async {
          requests.add(request);
          return http.Response(
            jsonEncode(_businessRow(rounding)),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }),
      );
      return AuthService(client);
    }

    test('updates the business row and returns the new value', () async {
      final service = serviceAnswering(5000);

      final business = await service.updateLbpRounding('b1', 5000);

      expect(business.lbpChangeRounding, 5000);
      expect(requests, hasLength(1));
      expect(requests.single.method, 'PATCH');
      expect(requests.single.url.path, endsWith('/businesses'));
      expect(jsonDecode(requests.single.body), {'lbp_change_rounding': 5000});
    });

    test('refuses a step that is not allowed, without a request', () async {
      final service = serviceAnswering(1);

      await expectLater(
        service.updateLbpRounding('b1', 2500),
        throwsA(isA<Exception>()),
      );
      expect(requests, isEmpty);
    });
  });

  group('Settings: change rounding card', () {
    Future<_FakeAuthNotifier> pumpSettings(
      WidgetTester tester, {
      int rounding = 5000,
      bool isAdmin = true,
      bool fail = false,
    }) async {
      final notifier = _FakeAuthNotifier(
        Business.fromJson(_businessRow(rounding)),
        fail: fail,
      );
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith((ref) => notifier),
            isAdminProvider.overrideWithValue(isAdmin),
            isOnlineProvider.overrideWith((ref) => true),
            tagListProvider.overrideWith((ref) async => []),
          ],
          child: const MaterialApp(home: Scaffold(body: SettingsSheet())),
        ),
      );
      await tester.pump();
      return notifier;
    }

    ChoiceChip chip(WidgetTester tester, int step) =>
        tester.widget<ChoiceChip>(find.byKey(Key('lbp-rounding-$step')));

    Future<void> tapChip(WidgetTester tester, int step) async {
      final finder = find.byKey(Key('lbp-rounding-$step'));
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('shows the current choice selected', (tester) async {
      await pumpSettings(tester, rounding: 5000);

      expect(find.text('Change rounding (LBP)'), findsOneWidget);
      for (final label in ['None', '1,000', '5,000', '10,000']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(chip(tester, 5000).selected, isTrue);
      expect(chip(tester, 1).selected, isFalse);
    });

    testWidgets('tapping a choice saves it and confirms', (tester) async {
      final notifier = await pumpSettings(tester, rounding: 5000);

      await tapChip(tester, 10000);

      expect(notifier.calls, [10000]);
      expect(chip(tester, 10000).selected, isTrue);
      expect(find.text('Change rounding set to 10,000 LBP'), findsOneWidget);
    });

    testWidgets('choosing None says rounding is off', (tester) async {
      final notifier = await pumpSettings(tester, rounding: 5000);

      await tapChip(tester, 1);

      expect(notifier.calls, [1]);
      expect(find.text('Change rounding turned off'), findsOneWidget);
    });

    testWidgets('tapping the current choice does nothing', (tester) async {
      final notifier = await pumpSettings(tester, rounding: 5000);

      await tapChip(tester, 5000);

      expect(notifier.calls, isEmpty);
    });

    testWidgets('a failed save shows the error and keeps the old choice', (
      tester,
    ) async {
      final notifier = await pumpSettings(tester, rounding: 5000, fail: true);

      await tapChip(tester, 1000);

      expect(notifier.calls, [1000]);
      expect(find.text('Failed to update change rounding.'), findsOneWidget);
      expect(chip(tester, 5000).selected, isTrue);
      expect(chip(tester, 1000).selected, isFalse);
    });

    testWidgets('staff do not see the card', (tester) async {
      await pumpSettings(tester, isAdmin: false);

      expect(find.text('Change rounding (LBP)'), findsNothing);
    });
  });
}
