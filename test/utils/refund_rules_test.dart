import 'package:crm_pos/utils/refund_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Local times: the rule counts calendar days on the phone's clock.
  final soldAt = DateTime(2026, 12, 1, 10, 30);

  bool ok(DateTime now, {int? days, DateTime? sold}) =>
      isWithinReturnPeriod(soldAt: sold ?? soldAt, returnDays: days, now: now);

  test('no period set means 14 days, through the end of the last day', () {
    expect(defaultReturnDays, 14);
    expect(
      returnDeadline(soldAt, null),
      DateTime(2026, 12, 15, 23, 59, 59, 999),
    );
    expect(ok(DateTime(2026, 12, 15, 23, 59)), isTrue);
    expect(ok(DateTime(2026, 12, 16, 0, 0)), isFalse);
  });

  test('a sale is returnable right away', () {
    expect(ok(soldAt), isTrue);
  });

  test('0 days means never returnable', () {
    expect(returnDeadline(soldAt, 0), isNull);
    expect(ok(soldAt, days: 0), isFalse);
  });

  test('a custom period is used', () {
    expect(ok(DateTime(2026, 12, 4, 20), days: 3), isTrue);
    expect(ok(DateTime(2026, 12, 5, 0, 1), days: 3), isFalse);
    expect(ok(DateTime(2026, 12, 31), days: 30), isTrue);
  });

  test('a late-night sale still gets full calendar days', () {
    final lateSale = DateTime(2026, 12, 1, 23, 50);
    expect(ok(DateTime(2026, 12, 2, 18), days: 1, sold: lateSale), isTrue);
    expect(ok(DateTime(2026, 12, 3, 0, 1), days: 1, sold: lateSale), isFalse);
  });

  test('periods crossing the month and year end', () {
    expect(
      returnDeadline(DateTime(2026, 12, 25, 9), 14),
      DateTime(2027, 1, 8, 23, 59, 59, 999),
    );
  });

  test('a UTC sale time is judged on the local calendar', () {
    final utcSale = soldAt.toUtc();
    expect(returnDeadline(utcSale, 14), returnDeadline(soldAt, 14));
  });
}
