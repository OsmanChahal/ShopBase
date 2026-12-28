import 'dart:async';

import 'package:crm_pos/constants/business_types.dart';
import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/invitation_lookup_result.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/session_provider.dart';
import 'package:crm_pos/providers/staff_provider.dart';
import 'package:crm_pos/screens/login_screen.dart';
import 'package:crm_pos/screens/no_business_screen.dart';
import 'package:crm_pos/screens/register_screen.dart';
import 'package:crm_pos/screens/settings/sign_out_flow.dart';
import 'package:crm_pos/screens/staff_password_setup_screen.dart';
import 'package:crm_pos/screens/staff_register_screen.dart';
import 'package:crm_pos/screens/staff_waiting_screen.dart';
import 'package:crm_pos/screens/subscription_screen.dart';
import 'package:crm_pos/screens/welcome_screen.dart';
import 'package:crm_pos/services/auth_service.dart';
import 'package:crm_pos/services/staff_service.dart';
import 'package:crm_pos/widgets/startup_loader.dart';
import 'package:crm_pos/widgets/unsynced_sign_out_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthState, Session;

import '../helpers/l10n.dart';

const _email = 'rami@example.com';

/// Answers the invitation check with [status]. With no status the check
/// never finishes, so the screen stays on its first, pending view.
///
/// The pending view isn't reached through an 'awaiting_approval' answer:
/// that opens a realtime channel, and the screen's dispose() then reads
/// `ref` after unmount (the known staff waiting screen bug, fixed
/// separately).
class _FakeStaffService implements StaffService {
  _FakeStaffService([this.status]);

  final String? status;

  @override
  Future<InvitationLookupResult> checkInvitationStatus(String invitationId) {
    final status = this.status;
    if (status == null) return Completer<InvitationLookupResult>().future;
    return Future.value(
      InvitationLookupResult(
        id: invitationId,
        businessId: 'b1',
        businessName: 'Acme',
        status: status,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

/// Signed out, and records the business type a sign-up sends.
class _FakeAuthService implements AuthService {
  String? signedUpType;

  @override
  Session? getCurrentSession() => null;

  @override
  Stream<AuthState> get onAuthStateChange => const Stream.empty();

  @override
  Future<Business> signUp({
    required String email,
    required String password,
    required String businessName,
    required String businessType,
  }) async {
    signedUpType = businessType;
    return Business(
      id: 'b1',
      ownerId: 'o1',
      name: businessName,
      businessType: businessType,
      currencyRate: 89500,
      createdAt: DateTime(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

Future<void> _pumpArabic(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: localizedApp(screen, locale: const Locale('ar')),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));

  group('in Arabic, with no English left', () {
    final screens = <String, (Widget, String, List<Override>)>{
      'startup': (const StartupLoader(), 'بِع. خزِّن. اكبَر.', const []),
      'welcome': (const WelcomeScreen(), 'إنشاء حساب', const []),
      'login': (const LoginScreen(), 'سجّل الدخول لإدارة متجرك', const []),
      'register': (const RegisterScreen(), 'جهّز متجرك', const []),
      'subscription': (
        const SubscriptionScreen(),
        'اشترك في ShopBase',
        const [],
      ),
      'staff join': (const StaffRegisterScreen(), 'انضم إلى فريقك', const []),
      'staff password': (
        const StaffPasswordSetupScreen(invitationId: 'inv1', email: _email),
        'الخطوة الأخيرة',
        const [],
      ),
      'no business': (const NoBusinessScreen(), 'لا يوجد متجر', const []),
      'staff waiting: pending': (
        const StaffWaitingScreen(
          invitationId: 'inv1',
          businessName: 'Acme',
          email: _email,
        ),
        'بانتظار موافقة Acme على طلبك',
        [staffServiceProvider.overrideWithValue(_FakeStaffService())],
      ),
      'staff waiting: declined': (
        const StaffWaitingScreen(
          invitationId: 'inv1',
          businessName: 'Acme',
          email: _email,
        ),
        'رفض صاحب Acme طلبك.',
        [staffServiceProvider.overrideWithValue(_FakeStaffService('declined'))],
      ),
    };

    for (final MapEntry(key: name, value: (screen, title, overrides))
        in screens.entries) {
      testWidgets(name, (tester) async {
        await _pumpArabic(tester, screen, overrides: overrides);
        expect(find.text(title), findsOneWidget);
        // Brand names stay as they are: ShopBase, Whish, and the business.
        expectNoEnglishText(tester, allowed: ['ShopBase', 'Whish', 'Acme']);
      });
    }
  });

  testWidgets('login: empty fields get Arabic messages', (tester) async {
    await _pumpArabic(tester, const LoginScreen());
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    expect(find.text('يرجى إدخال البريد الإلكتروني'), findsOneWidget);
    expect(find.text('يرجى إدخال كلمة المرور'), findsOneWidget);
  });

  testWidgets('register: passwords that differ get an Arabic message', (
    tester,
  ) async {
    await _pumpArabic(tester, const RegisterScreen());
    await tester.enterText(
      find.widgetWithText(TextFormField, 'كلمة المرور *'),
      'secret1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'تأكيد كلمة المرور *'),
      'secret2',
    );
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
  });

  testWidgets('register: the type is shown in Arabic but saved in English', (
    tester,
  ) async {
    final auth = _FakeAuthService();
    await _pumpArabic(
      tester,
      const RegisterScreen(),
      overrides: [authServiceProvider.overrideWithValue(auth)],
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'اسم المتجر *'),
      'Rami Cafe',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Cafe'), findsNothing);
    await tester.tap(find.text('مقهى').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'البريد الإلكتروني *'),
      _email,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'كلمة المرور *'),
      'secret1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'تأكيد كلمة المرور *'),
      'secret1',
    );
    await tester.ensureVisible(find.byType(ElevatedButton));
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(auth.signedUpType, 'Cafe');
  });

  group('business types', () {
    test('every listed type and "Other" has an Arabic name', () {
      final latin = RegExp('[A-Za-z]');
      for (final type in [...kBusinessTypes, kOtherBusinessType]) {
        final label = businessTypeLabel(ar, type);
        expect(label, isNot(type), reason: type);
        expect(latin.hasMatch(label), isFalse, reason: '$type → $label');
      }
    });

    test("an owner's own type is shown as typed", () {
      expect(businessTypeLabel(ar, 'Pet Salon'), 'Pet Salon');
    });
  });

  group('sign-out dialogs in Arabic', () {
    Future<void> openWith(
      WidgetTester tester,
      Future<void> Function(BuildContext, WidgetRef) open,
    ) async {
      await _pumpArabic(
        tester,
        Consumer(
          builder: (context, ref, _) => Scaffold(
            body: TextButton(
              onPressed: () => open(context, ref),
              child: const Text('فتح'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('فتح'));
      await tester.pumpAndSettle();
    }

    testWidgets('the confirmation', (tester) async {
      await openWith(tester, (context, ref) => confirmAndSignOut(context, ref));

      expect(find.text('هل تريد تسجيل الخروج؟'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);
      expect(find.text('تسجيل الخروج'), findsNWidgets(2)); // title, button
      expectNoEnglishText(tester);

      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
    });

    for (final (count, words) in [
      (1, 'تغيير واحد لم تتم مزامنته بعد.'),
      (2, 'تغييران لم تتم مزامنتهما بعد.'),
      (5, '5 تغييرات لم تتم مزامنتها بعد.'),
      (12, '12 تغييرًا لم تتم مزامنتها بعد.'),
    ]) {
      testWidgets('$count pending changes', (tester) async {
        await openWith(
          tester,
          (context, ref) => showUnsyncedSignOutDialog(
            context,
            SignOutOutcome.blocked(pending: count, failed: 0),
          ),
        );

        expect(find.textContaining(words), findsOneWidget);
        expect(find.text('حسناً'), findsOneWidget);
        expectNoEnglishText(tester);
      });
    }

    testWidgets('2 changes the server refused', (tester) async {
      await openWith(
        tester,
        (context, ref) => showUnsyncedSignOutDialog(
          context,
          const SignOutOutcome.blocked(pending: 0, failed: 2),
        ),
      );

      expect(find.textContaining('تعذّرت مزامنة تغييرين'), findsOneWidget);
      expect(find.text('حذف وتسجيل الخروج'), findsOneWidget);
      expectNoEnglishText(tester);
    });
  });

  test('English plurals read naturally', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.signOutUnsyncedPending(1), startsWith('1 change has not'));
    expect(en.signOutUnsyncedPending(3), startsWith('3 changes have not'));
    expect(en.signOutUnsyncedFailed(1), endsWith('discard it.'));
    expect(en.signOutUnsyncedFailed(4), endsWith('discard them.'));
  });
}
