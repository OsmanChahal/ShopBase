import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/utils/payment_labels.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Sale _sale(
  String type, {
  double total = 13.5,
  double? card,
  double? receivedUsd,
  double? receivedLbp,
  double? changeUsd,
  double? changeLbp,
}) => Sale(
  id: 's1',
  businessId: 'b1',
  totalUsd: total,
  totalLbp: total * 89500,
  exchangeRateUsed: 89500,
  paymentType: type,
  createdAt: DateTime.utc(2026, 12, 26),
  cardUsd: card,
  cashReceivedUsd: receivedUsd,
  cashReceivedLbp: receivedLbp,
  changeUsd: changeUsd,
  changeLbp: changeLbp,
);

final _en = lookupAppLocalizations(const Locale('en'));
final _ar = lookupAppLocalizations(const Locale('ar'));

String _lines(Sale s, [AppLocalizations? l]) => paymentDetailLines(
  l ?? _en,
  s,
).map((l) => '${l.label}: ${l.value}').join(' | ');

void main() {
  group('receivedLabel', () {
    test('USD only', () => expect(receivedLabel(_en, 20, 0), '\$20.00'));
    test(
      'LBP only',
      () => expect(receivedLabel(_en, 0, 1300000), 'LBP 1,300,000'),
    );
    test(
      'both',
      () => expect(receivedLabel(_en, 10, 400000), '\$10.00 + LBP 400,000'),
    );
    test(
      'nothing shows \$0.00',
      () => expect(receivedLabel(_en, 0, 0), '\$0.00'),
    );
  });

  group('changeLabel', () {
    test('USD with cents', () => expect(changeLabel(_en, 6.5, 0), '\$6.50'));
    test('whole USD alone keeps cents', () {
      expect(changeLabel(_en, 7, 0), '\$7.00');
    });
    test('LBP only', () => expect(changeLabel(_en, 0, 580000), 'LBP 580,000'));
    test('mixed drops the cents of whole dollars', () {
      expect(changeLabel(_en, 6, 44000), '\$6 + LBP 44,000');
    });
    test('no change is empty', () => expect(changeLabel(_en, 0, 0), ''));
  });

  group('paymentDetailLines', () {
    test('older sale without details: nothing', () {
      expect(paymentDetailLines(_en, _sale('cash')), isEmpty);
    });

    test('card sale: nothing', () {
      expect(paymentDetailLines(_en, _sale('card', card: 13.5)), isEmpty);
    });

    test('exact cash: nothing', () {
      expect(
        paymentDetailLines(
          _en,
          _sale('cash', card: 0, receivedUsd: 13.5, changeUsd: 0, changeLbp: 0),
        ),
        isEmpty,
      );
    });

    test('cash with change: received and change', () {
      expect(
        _lines(
          _sale(
            'cash',
            card: 0,
            receivedUsd: 20,
            receivedLbp: 0,
            changeUsd: 0,
            changeLbp: 580000,
          ),
        ),
        'Received: \$20.00 | Change: LBP 580,000',
      );
    });

    test('split without change: card and cash parts', () {
      expect(
        _lines(
          _sale(
            'split',
            card: 10,
            receivedUsd: 3.5,
            receivedLbp: 0,
            changeUsd: 0,
            changeLbp: 0,
          ),
        ),
        'Card: \$10.00 | Cash: \$3.50',
      );
    });

    test('split with change: parts, then received and change', () {
      expect(
        _lines(
          _sale(
            'split',
            card: 10,
            receivedUsd: 5,
            receivedLbp: 0,
            changeUsd: 1.5,
            changeLbp: 0,
          ),
        ),
        'Card: \$10.00 | Cash: \$3.50 | Received: \$5.00 | Change: \$1.50',
      );
    });

    test('split cash part is rounded to the cent', () {
      expect(
        _lines(_sale('split', total: 0.3, card: 0.1)),
        'Card: \$0.10 | Cash: \$0.20',
      );
    });
  });

  group('in Arabic', () {
    test('amounts read with ل.ل. after the number', () {
      expect(receivedLabel(_ar, 10, 400000), '\$10.00 + 400,000 ل.ل.');
      expect(changeLabel(_ar, 6, 44000), '\$6 + 44,000 ل.ل.');
    });

    test('receipt lines are labelled in Arabic', () {
      expect(
        _lines(
          _sale(
            'split',
            card: 10,
            receivedUsd: 5,
            receivedLbp: 0,
            changeUsd: 0,
            changeLbp: 44000,
          ),
          _ar,
        ),
        'بطاقة: \$10.00 | نقداً: \$3.50 | المستلم: \$5.00 | '
        'الباقي: 44,000 ل.ل.',
      );
    });
  });
}
