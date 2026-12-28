import 'dart:convert';

import 'package:crm_pos/app.dart';
import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/expense.dart';
import 'package:crm_pos/providers/expense_provider.dart';
import 'package:crm_pos/screens/expense_list_screen.dart';
import 'package:crm_pos/services/auth_service.dart';
import 'package:crm_pos/services/customer_service.dart';
import 'package:crm_pos/services/dashboard_service.dart';
import 'package:crm_pos/services/expense_service.dart';
import 'package:crm_pos/services/staff_service.dart';
import 'package:crm_pos/services/tag_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/utils/app_error.dart';
import 'package:crm_pos/utils/error_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../helpers/l10n.dart';

const ar = Locale('ar');
const en = Locale('en');

/// A Supabase server that refuses every database call, refuses sign-in with
/// "Invalid login credentials", and lists [tags] when asked for tags.
SupabaseClient refusingClient({List<Map<String, dynamic>> tags = const []}) =>
    SupabaseClient(
      'http://fake.supabase.local',
      'test-key',
      httpClient: MockClient((request) async {
        final path = request.url.path;
        http.Response json(Object body, int status) => http.Response(
          jsonEncode(body),
          status,
          headers: {'content-type': 'application/json'},
          request: request,
        );
        if (path.startsWith('/auth/')) {
          return json({
            'code': 400,
            'error_code': 'invalid_credentials',
            'msg': 'Invalid login credentials',
          }, 400);
        }
        if (request.method == 'GET' && path.endsWith('/tags')) {
          return json(tags, 200);
        }
        return json({'code': 'XX000', 'message': 'boom'}, 500);
      }),
    );

/// An app wired to the root ScaffoldMessenger, as `CrmPosApp` is, so
/// `errorText` follows its language.
Widget messengerApp(Locale locale, {Widget home = const SizedBox()}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: l10nDelegates,
      supportedLocales: l10nLocales,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      home: Scaffold(body: home),
    );

Future<Object> caught(Future<void> Function() call) async {
  try {
    await call();
  } catch (e) {
    return e;
  }
  fail('expected an error');
}

void main() {
  group('authMessageText', () {
    final arL = lookupAppLocalizations(ar);
    final enL = lookupAppLocalizations(en);
    const known = {
      'Invalid login credentials': 'البريد الإلكتروني أو كلمة المرور غير صحيحة',
      'Email not confirmed': 'لم يتم تأكيد البريد الإلكتروني',
      'User already registered': 'هذا البريد الإلكتروني مسجّل مسبقاً',
      'Password should be at least 6 characters':
          'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل',
      'Password should be at least 6 characters.':
          'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل',
      'Email rate limit exceeded':
          'تم تجاوز عدد الرسائل المسموح به. حاول لاحقاً.',
    };

    test('translates the common Supabase sign-in messages', () {
      known.forEach((english, arabic) {
        expect(authMessageText(arL, english), arabic, reason: english);
      });
      expect(
        authMessageText(enL, 'Invalid login credentials'),
        'Invalid login credentials',
      );
    });

    test('leaves an unknown message as it came', () {
      expect(
        authMessageText(arL, 'Signups not allowed'),
        'Signups not allowed',
      );
    });
  });

  group('the services\' errors (from a refusing server)', () {
    /// Each call with its Arabic and English text.
    final cases = <String, (Future<void> Function(), String, String)>{
      'sign in': (
        () =>
            AuthService(refusingClient()).signIn(email: 'a@b.c', password: 'x'),
        'البريد الإلكتروني أو كلمة المرور غير صحيحة',
        'Invalid login credentials',
      ),
      'rounding step': (
        () => AuthService(refusingClient()).updateLbpRounding('b', 7),
        'خطوة تقريب غير صالحة.',
        'Invalid rounding step.',
      ),
      'exchange rate': (
        () => AuthService(refusingClient()).updateCurrencyRate('b', 89500),
        'تعذّر تحديث سعر الصرف. حاول مرة أخرى.',
        'Failed to update exchange rate. Please try again.',
      ),
      'customers': (
        () => CustomerService(refusingClient()).getCustomers('b'),
        'تعذّر تحميل الزبائن. حاول مرة أخرى.',
        'Failed to load customers. Please try again.',
      ),
      'expenses': (
        () => ExpenseService(refusingClient()).getExpenses('b'),
        'تعذّر تحميل المصاريف. حاول مرة أخرى.',
        'Failed to load expenses. Please try again.',
      ),
      'staff status': (
        () => StaffService(refusingClient()).updateMemberStatus('m', 'active'),
        'تعذّر تحديث حالة الموظف.',
        'Failed to update staff status.',
      ),
      'duplicate tag': (
        () => TagService(
          refusingClient(
            tags: [
              {
                'id': 't1',
                'business_id': 'b',
                'label': 'VIP',
                'created_at': '2026-01-01T00:00:00Z',
              },
            ],
          ),
        ).addTag('b', 'vip'),
        'يوجد وسم باسم "vip" مسبقاً',
        'A tag named "vip" already exists',
      ),
      'today\'s sales': (
        () => DashboardService(refusingClient()).getTodaysSales('b'),
        'تعذّر تحميل مبيعات اليوم.',
        'Failed to load today\'s sales.',
      ),
    };

    cases.forEach((name, c) {
      final (call, arabic, english) = c;

      testWidgets('$name in Arabic', (tester) async {
        await tester.pumpWidget(messengerApp(ar));
        final e = (await tester.runAsync(() => caught(call)))!;
        expect(e, isA<AppError>());
        expect(errorText(e), arabic);
      });

      test('$name in English, word for word', () async {
        final e = await caught(call);
        expect(e.toString(), english);
        expect(errorText(e), english);
      });
    });
  });

  testWidgets('a failed staff status change reads without "Exception:"', (
    tester,
  ) async {
    await tester.pumpWidget(messengerApp(ar));
    final e = (await tester.runAsync(
      () => caught(
        () => StaffService(refusingClient()).updateMemberStatus('m', 'active'),
      ),
    ))!;
    final l = lookupAppLocalizations(ar);
    expect(
      l.staffEditStatusFailed(errorText(e)),
      'تعذّر تحديث الحالة: تعذّر تحديث حالة الموظف.',
    );
  });

  testWidgets('the expenses list shows the load error in Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith((ref) => true),
          isSyncingProvider.overrideWith((ref) => false),
          expenseListProvider.overrideWith(
            (ref) => Future<List<Expense>>.error(
              AppError((l) => l.errorLoadExpenses),
            ),
          ),
        ],
        child: MaterialApp(
          locale: ar,
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          home: const ExpenseListScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('تعذّر تحميل المصاريف'), findsOneWidget);
    expect(find.text('تعذّر تحميل المصاريف. حاول مرة أخرى.'), findsOneWidget);
  });
}
