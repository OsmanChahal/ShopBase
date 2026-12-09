import '../services/crm_analytics_service.dart';

// Net revenue: sales minus refunds. A refund counts on the day it was made,
// not on the day of the sale it returns.

/// Sum of the numeric [column] over Supabase [rows].
double sumUsd(List rows, String column) =>
    rows.fold<double>(0.0, (sum, row) => sum + (row[column] as num).toDouble());

/// Sales minus refunds per local day, oldest first. Each row needs
/// `created_at` and `total_usd`. Days with only refunds are included (and
/// negative).
List<DateValue> netByDay(List salesRows, List refundRows) {
  final byDay = <DateTime, double>{};
  void add(List rows, int sign) {
    for (final row in rows) {
      final dt = DateTime.parse(row['created_at'] as String).toLocal();
      final day = DateTime(dt.year, dt.month, dt.day);
      byDay[day] =
          (byDay[day] ?? 0) + sign * (row['total_usd'] as num).toDouble();
    }
  }

  add(salesRows, 1);
  add(refundRows, -1);
  return byDay.entries
      .map((e) => DateValue(date: e.key, value: e.value))
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));
}

/// Units sold minus units returned, by product name, most first. Each row
/// needs `product_name_snapshot` and `quantity`. Products with nothing left
/// are dropped.
List<ProductQuantity> netUnitsByName(List soldItems, List returnedItems) {
  final totals = <String, int>{};
  void add(List rows, int sign) {
    for (final row in rows) {
      final name = row['product_name_snapshot'] as String;
      totals[name] =
          (totals[name] ?? 0) + sign * (row['quantity'] as num).toInt();
    }
  }

  add(soldItems, 1);
  add(returnedItems, -1);
  // Ties keep first-seen order (as the best-seller pick always has).
  final order = {for (final (i, name) in totals.keys.indexed) name: i};
  return totals.entries
      .where((e) => e.value > 0)
      .map((e) => ProductQuantity(name: e.key, quantity: e.value))
      .toList()
    ..sort((a, b) {
      final byQty = b.quantity.compareTo(a.quantity);
      return byQty != 0 ? byQty : order[a.name]!.compareTo(order[b.name]!);
    });
}
