import 'package:crm_pos/utils/net_revenue.dart';
import 'package:flutter_test/flutter_test.dart';

/// A row with a local-time `created_at` (no zone, so the test does not depend
/// on the machine's time zone).
Map<String, dynamic> row(DateTime at, double usd) => {
  'created_at': at.toIso8601String(),
  'total_usd': usd,
};

Map<String, dynamic> item(String name, int qty) => {
  'product_name_snapshot': name,
  'quantity': qty,
};

void main() {
  group('sumUsd', () {
    test('adds the column, ints and doubles alike', () {
      expect(
        sumUsd([
          {'total_usd': 10},
          {'total_usd': 2.5},
        ], 'total_usd'),
        12.5,
      );
      expect(sumUsd(const [], 'total_usd'), 0);
    });
  });

  group('netByDay', () {
    final dec5 = DateTime(2026, 12, 5);
    final dec9 = DateTime(2026, 12, 9);

    test('a refund lowers the day it was made, not the sale day', () {
      final result = netByDay(
        [row(dec5.add(const Duration(hours: 10)), 15.5)],
        [row(dec9.add(const Duration(hours: 15)), 9)],
      );
      expect(result.map((d) => d.date), [dec5, dec9]);
      expect(result.map((d) => d.value), [15.5, -9.0]);
    });

    test('sales and refunds on the same day net out', () {
      final result = netByDay(
        [
          row(dec5.add(const Duration(hours: 9)), 10),
          row(dec5.add(const Duration(hours: 18)), 5),
        ],
        [row(dec5.add(const Duration(hours: 20)), 4)],
      );
      expect(result.single.date, dec5);
      expect(result.single.value, 11);
    });

    test('sorted oldest first; nothing in, nothing out', () {
      final result = netByDay([row(dec9, 1), row(dec5, 2)], const []);
      expect(result.map((d) => d.date), [dec5, dec9]);
      expect(netByDay(const [], const []), isEmpty);
    });
  });

  group('netUnitsByName', () {
    test('subtracts returned units by product name', () {
      final result = netUnitsByName(
        [item('Cola', 10), item('Chips', 4), item('Cola', 2)],
        [item('Cola', 3)],
      );
      expect(result.map((p) => (p.name, p.quantity)), [
        ('Cola', 9),
        ('Chips', 4),
      ]);
    });

    test('returns can change the order', () {
      final result = netUnitsByName(
        [item('Cola', 10), item('Chips', 8)],
        [item('Cola', 5)],
      );
      expect(result.first.name, 'Chips');
    });

    test('drops products with nothing left, including return-only ones', () {
      final result = netUnitsByName(
        [item('Cola', 2), item('Chips', 1)],
        [item('Cola', 2), item('Old item', 1)],
      );
      expect(result.map((p) => p.name), ['Chips']);
    });

    test('ties keep the first-seen order', () {
      final result = netUnitsByName([item('B', 3), item('A', 3)], const []);
      expect(result.map((p) => p.name), ['B', 'A']);
    });
  });
}
