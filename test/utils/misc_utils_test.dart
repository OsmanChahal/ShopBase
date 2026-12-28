import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/utils/error_text.dart';
import 'package:crm_pos/utils/phone.dart';
import 'package:crm_pos/utils/validators.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  group('errorText', () {
    test('strips the Exception prefix', () {
      expect(errorText(Exception('Name taken')), 'Name taken');
    });

    test('strips every occurrence, like the original replaceAll', () {
      expect(
        errorText(Exception('Exception: nested')),
        'nested',
      );
    });

    test('leaves other error types untouched', () {
      expect(errorText(StateError('bad')), 'Bad state: bad');
      expect(errorText('plain string'), 'plain string');
    });
  });

  test('digitsOnly', () {
    expect(digitsOnly('+961 70 123 456'), '96170123456');
    expect(digitsOnly('(03) 123-456'), '03123456');
    expect(digitsOnly(''), '');
    expect(digitsOnly('abc'), '');
  });

  group('validateEmailBasic', () {
    test('requires a value', () {
      expect(validateEmailBasic(en, null), 'Please enter your email');
      expect(validateEmailBasic(en, '   '), 'Please enter your email');
    });

    test('only checks for @ (untrimmed)', () {
      expect(validateEmailBasic(en, 'nope'), 'Please enter a valid email');
      expect(validateEmailBasic(en, 'a@b'), isNull);
      expect(validateEmailBasic(en, ' a@b '), isNull);
    });
  });

  group('validateNewPassword', () {
    test('requires a value of at least 6 characters', () {
      expect(validateNewPassword(en, null), 'Please enter a password');
      expect(validateNewPassword(en, ''), 'Please enter a password');
      expect(validateNewPassword(en, '12345'),
          'Password must be at least 6 characters');
      expect(validateNewPassword(en, '123456'), isNull);
      expect(validateNewPassword(en, '      '), isNull); // spaces count
    });
  });

  group('validatePasswordConfirmation', () {
    test('requires a matching value', () {
      expect(validatePasswordConfirmation(en, null, 'secret1'),
          'Please confirm your password');
      expect(validatePasswordConfirmation(en, '', 'secret1'),
          'Please confirm your password');
      expect(validatePasswordConfirmation(en, 'secret2', 'secret1'),
          'Passwords do not match');
      expect(validatePasswordConfirmation(en, 'secret1', 'secret1'), isNull);
    });
  });

  test('validators speak Arabic with the same rules', () {
    expect(validateEmailBasic(ar, ''), 'يرجى إدخال البريد الإلكتروني');
    expect(validateEmailBasic(ar, 'nope'), 'يرجى إدخال بريد إلكتروني صحيح');
    expect(validateEmailBasic(ar, 'a@b'), isNull);
    expect(validateNewPassword(ar, ''), 'يرجى إدخال كلمة مرور');
    expect(validateNewPassword(ar, '12345'), 'يجب ألا تقل كلمة المرور عن 6 أحرف');
    expect(validateNewPassword(ar, '123456'), isNull);
    expect(validatePasswordConfirmation(ar, '', 'secret1'),
        'يرجى تأكيد كلمة المرور');
    expect(validatePasswordConfirmation(ar, 'secret2', 'secret1'),
        'كلمتا المرور غير متطابقتين');
    expect(validatePasswordConfirmation(ar, 'secret1', 'secret1'), isNull);
  });
}
