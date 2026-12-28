import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/utils/money_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  test('LBP amounts read naturally in each language', () {
    expect(lbpText(en, 89500), 'LBP 89,500');
    expect(lbpText(ar, 89500), '89,500 ل.ل.');
    expect(lbpText(en, 0), 'LBP 0');
  });

  test('a negative amount is kept left-to-right', () {
    expect(lbpText(en, -1500), 'LBP \u2066-1,500\u2069');
    expect(lbpText(ar, -1500), '\u2066-1,500\u2069 ل.ل.');
  });
}
