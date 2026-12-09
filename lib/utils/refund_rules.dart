/// Return period used when a product has none set.
const defaultReturnDays = 14;

/// The last moment a sale can be returned: the end of the local calendar
/// day [returnDays] days after [soldAt]. Counting whole days means a sale at
/// 11pm still gets its full last day.
///
/// [returnDays] null means [defaultReturnDays]. Returns null when the
/// product is not returnable (0 days or less).
DateTime? returnDeadline(DateTime soldAt, int? returnDays) {
  final days = returnDays ?? defaultReturnDays;
  if (days <= 0) return null;
  final sold = soldAt.toLocal();
  return DateTime(sold.year, sold.month, sold.day + days, 23, 59, 59, 999);
}

/// Whether a sale made at [soldAt] can still be returned at [now].
bool isWithinReturnPeriod({
  required DateTime soldAt,
  int? returnDays,
  required DateTime now,
}) {
  final deadline = returnDeadline(soldAt, returnDays);
  return deadline != null && !now.isAfter(deadline);
}
