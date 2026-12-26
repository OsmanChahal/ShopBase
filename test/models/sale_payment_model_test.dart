import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/sync/remote_mappers.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _saleJson([Map<String, dynamic> extra = const {}]) => {
  'id': 's1',
  'business_id': 'b1',
  'customer_id': null,
  'total_usd': 13.5,
  'total_lbp': 1208250,
  'exchange_rate_used': 89500,
  'payment_type': 'split',
  'created_at': '2026-12-26T10:00:00Z',
  ...extra,
};

const _payment = {
  'card_usd': 10,
  'cash_received_usd': 5,
  'cash_received_lbp': 0,
  'change_usd': 0,
  'change_lbp': 134250,
};

Map<String, dynamic> _businessJson([Map<String, dynamic> extra = const {}]) => {
  'id': 'b1',
  'owner_id': 'u1',
  'name': 'Shop',
  'currency_rate': 89500,
  'created_at': '2026-01-01T00:00:00Z',
  ...extra,
};

void main() {
  group('Sale.fromJson payment details', () {
    test('reads card, cash received and change', () {
      final sale = Sale.fromJson(_saleJson(_payment));
      expect(sale.cardUsd, 10);
      expect(sale.cashReceivedUsd, 5);
      expect(sale.cashReceivedLbp, 0);
      expect(sale.changeUsd, 0);
      expect(sale.changeLbp, 134250);
    });

    test('older sales without the columns read as null', () {
      final sale = Sale.fromJson(_saleJson());
      expect(sale.cardUsd, isNull);
      expect(sale.cashReceivedUsd, isNull);
      expect(sale.cashReceivedLbp, isNull);
      expect(sale.changeUsd, isNull);
      expect(sale.changeLbp, isNull);
    });

    test('copyWith keeps the payment details', () {
      final sale = Sale.fromJson(_saleJson(_payment)).copyWith(items: []);
      expect(sale.cardUsd, 10);
      expect(sale.changeLbp, 134250);
    });
  });

  group('saleFromRemote payment details', () {
    test('maps the columns into the local row', () {
      final row = saleFromRemote(_saleJson(_payment));
      expect(row.cardUsd.value, 10);
      expect(row.cashReceivedUsd.value, 5);
      expect(row.cashReceivedLbp.value, 0);
      expect(row.changeUsd.value, 0);
      expect(row.changeLbp.value, 134250);
    });

    test('missing columns become null', () {
      final row = saleFromRemote(_saleJson());
      expect(row.cardUsd.value, isNull);
      expect(row.changeLbp.value, isNull);
    });
  });

  group('Business.lbpChangeRounding', () {
    test('reads the owner\'s choice', () {
      final b = Business.fromJson(_businessJson({'lbp_change_rounding': 5000}));
      expect(b.lbpChangeRounding, 5000);
    });

    test('defaults to 1 (no rounding) when missing', () {
      expect(Business.fromJson(_businessJson()).lbpChangeRounding, 1);
    });

    test('copyWith keeps or replaces it', () {
      final b = Business.fromJson(_businessJson({'lbp_change_rounding': 1000}));
      expect(b.copyWith(name: 'X').lbpChangeRounding, 1000);
      expect(b.copyWith(lbpChangeRounding: 10000).lbpChangeRounding, 10000);
    });
  });
}
