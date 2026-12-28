import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The English and Arabic translation files must line up: a key missing in
/// Arabic, or a placeholder spelt differently, would only show up on a phone.
void main() {
  Map<String, dynamic> load(String language) =>
      jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
          as Map<String, dynamic>;

  final en = load('en');
  final ar = load('ar');
  Set<String> messageKeys(Map<String, dynamic> arb) =>
      arb.keys.where((k) => !k.startsWith('@')).toSet();

  test('both files have the same keys', () {
    expect(
      messageKeys(ar).difference(messageKeys(en)),
      isEmpty,
      reason: 'only in Arabic',
    );
    expect(
      messageKeys(en).difference(messageKeys(ar)),
      isEmpty,
      reason: 'missing in Arabic',
    );
  });

  test('no Arabic text is empty', () {
    final empty = messageKeys(
      ar,
    ).where((k) => (ar[k] as String).trim().isEmpty).toList();
    expect(empty, isEmpty);
  });

  test('every placeholder is used in both languages', () {
    // A placeholder is "{name}" or the "{name, plural, …" opening.
    final placeholder = RegExp(r'\{(\w+)(?=[,}])');
    Set<String> used(String text) =>
        placeholder.allMatches(text).map((m) => m.group(1)!).toSet();

    for (final key in messageKeys(en)) {
      final declared =
          ((en['@$key'] as Map<String, dynamic>?)?['placeholders']
                  as Map<String, dynamic>?)
              ?.keys
              .toSet() ??
          <String>{};
      expect(used(en[key] as String), declared, reason: 'English $key');
      expect(used(ar[key] as String), declared, reason: 'Arabic $key');
    }
  });
}
