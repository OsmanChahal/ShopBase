import 'dart:io';

import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/widgets/customer_list_tile.dart';
import 'package:crm_pos/widgets/ltr_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/l10n.dart';

Future<void> _pumpIn(WidgetTester tester, String language, Widget child) =>
    tester.pumpWidget(
      localizedApp(Scaffold(body: child), locale: Locale(language)),
    );

void main() {
  group('LtrText', () {
    testWidgets('in Arabic a negative amount keeps its minus in front', (
      tester,
    ) async {
      await _pumpIn(
        tester,
        'ar',
        const SizedBox(width: 300, child: LtrText('-\$12.50')),
      );

      expectDrawnLeftToRight(tester, find.text('-\$12.50'));
    });

    testWidgets(
      'a plain Text would move the minus to the end (why it exists)',
      (tester) async {
        await _pumpIn(
          tester,
          'ar',
          const SizedBox(width: 300, child: Text('-\$12.50')),
        );

        expect(
          () => expectDrawnLeftToRight(tester, find.text('-\$12.50')),
          throwsA(isA<TestFailure>()),
        );
      },
    );

    testWidgets('it sits at the start of the layout in both directions', (
      tester,
    ) async {
      for (final (language, rightAligned) in [('en', false), ('ar', true)]) {
        await _pumpIn(
          tester,
          language,
          const SizedBox(width: 300, child: LtrText('+961 3 123 456')),
        );
        final text = tester.widget<Text>(find.text('+961 3 123 456'));
        expect(text.textDirection, TextDirection.ltr);
        expect(
          text.textAlign,
          rightAligned ? TextAlign.right : TextAlign.left,
          reason: language,
        );
      }
    });

    testWidgets('end alignment follows the layout too', (tester) async {
      await _pumpIn(
        tester,
        'ar',
        const LtrText('-\$1.00', textAlign: TextAlign.end),
      );
      expect(
        tester.widget<Text>(find.text('-\$1.00')).textAlign,
        TextAlign.left,
      );
    });
  });

  testWidgets('a customer phone number reads +961 … in Arabic', (tester) async {
    await _pumpIn(
      tester,
      'ar',
      CustomerListTile(
        customer: Customer(
          id: 'c1',
          businessId: 'b1',
          name: 'Rami Haddad',
          phone: '+961 3 123 456',
          createdAt: DateTime(2026),
        ),
        onTap: () {},
      ),
    );

    final phone = find.text('+961 3 123 456');
    expectDrawnLeftToRight(tester, phone);
    // Drawn on the right-hand (start) side of the tile, not the left.
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: phone, matching: find.byType(RichText)),
    );
    final drawn = paragraph.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 14),
    );
    final left = paragraph.localToGlobal(Offset(drawn.first.left, 0)).dx;
    expect(left, greaterThan(800 / 2));
  });

  testWidgets('the logout icon points out of the door in both directions', (
    tester,
  ) async {
    for (final (language, flipped) in [('en', false), ('ar', true)]) {
      await _pumpIn(tester, language, const LogoutIcon());
      final flip = tester.widget<Transform>(
        find.ancestor(
          of: find.byIcon(Icons.logout),
          matching: find.byType(Transform),
        ),
      );
      expect(flip.transform.entry(0, 0), flipped ? -1 : 1, reason: language);
    }
  });

  test('lib/ uses start/end, not left/right, for layout', () {
    // Left/right is fine where it is symmetric (fromLTRB(16, 8, 16, 8)) or
    // where it doesn't depend on reading direction. Add such a line here
    // with a reason when it is deliberate.
    const allowed = <String>{};
    final banned = RegExp(
      r'EdgeInsets\.only\([^)]*\b(left|right):'
      r'|Alignment\.(centerLeft|centerRight|topLeft|topRight|bottomLeft|bottomRight)\b'
      r'|TextAlign\.(left|right)\b'
      r'|\bPositioned\([^)]*\b(left|right):',
      dotAll: true,
    );
    // Decorative gradients don't follow the reading direction.
    final gradient = RegExp(r'(begin|end): Alignment\.');
    // LtrText picks left/right on purpose, from the layout direction.
    const exempt = {'lib/widgets/ltr_text.dart'};

    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      final path = file.path.replaceAll(r'\', '/');
      if (file is! File ||
          !path.endsWith('.dart') ||
          path.endsWith('.g.dart') ||
          path.startsWith('lib/l10n/') ||
          exempt.contains(path)) {
        continue;
      }
      final source = file.readAsStringSync();
      for (final match in banned.allMatches(source)) {
        final line = source.substring(0, match.start).split('\n').length;
        final text = source.split('\n')[line - 1].trim();
        if (gradient.hasMatch(text) || allowed.contains('$path: $text')) {
          continue;
        }
        offenders.add('$path:$line  $text');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
