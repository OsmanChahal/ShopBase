import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/sale.dart';
import '../utils/net_revenue.dart';
import '../utils/app_error.dart';

/// Dashboard aggregate data classes.
class TodaySnapshot {
  /// Sales made today (before refunds) and how many.
  final double totalUsd;
  final int count;

  /// Refunds made today, whatever day the sale was.
  final double refundedUsd;
  final int refundCount;

  const TodaySnapshot({
    required this.totalUsd,
    required this.count,
    this.refundedUsd = 0,
    this.refundCount = 0,
  });

  /// Today's revenue after refunds.
  double get netUsd => totalUsd - refundedUsd;
}

class BestSellerSnapshot {
  final String productName;
  final int totalQuantity;

  const BestSellerSnapshot({
    required this.productName,
    required this.totalQuantity,
  });
}

/// Snapshot for a custom date range.
class RangeSnapshot {
  /// Sales in the range, before refunds.
  final double revenueUsd;
  final int salesCount;
  final double expensesUsd;
  final List<Sale> sales;

  /// Refunds made in the range, whatever day the sale was.
  final double refundedUsd;
  final int refundCount;

  const RangeSnapshot({
    required this.revenueUsd,
    required this.salesCount,
    required this.expensesUsd,
    required this.sales,
    this.refundedUsd = 0,
    this.refundCount = 0,
  });

  /// Revenue after refunds.
  double get netRevenueUsd => revenueUsd - refundedUsd;

  double get capitalUsd => netRevenueUsd - expensesUsd;
}

class DashboardService {
  final SupabaseClient _client;

  DashboardService(this._client);

  /// Refunds of [businessId] made from [from] (inclusive) to [to]
  /// (exclusive, or open-ended when null).
  Future<List> _refunds(String businessId, String from, [String? to]) async {
    var query = _client
        .from('sale_refunds')
        .select('id, total_usd, created_at')
        .eq('business_id', businessId)
        .gte('created_at', from);
    if (to != null) query = query.lt('created_at', to);
    return await query as List;
  }

  /// Returned items of [refunds] (name and quantity), or none.
  Future<List> _refundItems(List refunds) async {
    if (refunds.isEmpty) return const [];
    final response = await _client
        .from('sale_refund_items')
        .select('product_name_snapshot, quantity')
        .inFilter('refund_id', refunds.map((r) => r['id'] as String).toList());
    return response as List;
  }

  /// Get today's sales snapshot: total USD and count.
  Future<TodaySnapshot> getTodaysSales(String businessId) async {
    try {
      final now = DateTime.now().toUtc();
      final todayStart = DateTime.utc(now.year, now.month, now.day);

      final response = await _client
          .from('sales')
          .select('total_usd')
          .eq('business_id', businessId)
          .gte('created_at', todayStart.toIso8601String());

      final rows = response as List;
      final refunds =
          await _refunds(businessId, todayStart.toIso8601String());

      return TodaySnapshot(
        totalUsd: sumUsd(rows, 'total_usd'),
        count: rows.length,
        refundedUsd: sumUsd(refunds, 'total_usd'),
        refundCount: refunds.length,
      );
    } catch (e) {
      throw AppError((l) => l.errorLoadTodaySales);
    }
  }

  /// This calendar month's revenue after refunds made this month.
  Future<double> getMonthRevenue(String businessId) async {
    try {
      final now = DateTime.now().toUtc();
      final monthStart = DateTime.utc(now.year, now.month, 1);

      final response = await _client
          .from('sales')
          .select('total_usd')
          .eq('business_id', businessId)
          .gte('created_at', monthStart.toIso8601String());

      final rows = response as List;
      final refunds =
          await _refunds(businessId, monthStart.toIso8601String());
      return sumUsd(rows, 'total_usd') - sumUsd(refunds, 'total_usd');
    } catch (e) {
      throw AppError((l) => l.errorLoadMonthRevenue);
    }
  }

  /// Get total of recurring expenses (all time — these are monthly fixed costs).
  Future<double> getRecurringExpensesTotal(String businessId) async {
    try {
      final response = await _client
          .from('expenses')
          .select('amount_usd')
          .eq('business_id', businessId)
          .eq('is_recurring', true);

      final rows = response as List;
      return rows.fold<double>(
          0.0, (sum, row) => sum + (row['amount_usd'] as num).toDouble());
    } catch (e) {
      throw AppError((l) => l.errorLoadRecurringExpenses);
    }
  }

  /// Get total of one-off expenses created this calendar month.
  Future<double> getOneOffExpensesThisMonth(String businessId) async {
    try {
      final now = DateTime.now().toUtc();
      final monthStart = DateTime.utc(now.year, now.month, 1);

      final response = await _client
          .from('expenses')
          .select('amount_usd')
          .eq('business_id', businessId)
          .eq('is_recurring', false)
          .gte('created_at', monthStart.toIso8601String());

      final rows = response as List;
      return rows.fold<double>(
          0.0, (sum, row) => sum + (row['amount_usd'] as num).toDouble());
    } catch (e) {
      throw AppError((l) => l.errorLoadOneOffExpenses);
    }
  }

  /// Get the best selling product this calendar month: highest quantity sold
  /// minus quantity returned this month. Returns null if nothing is left.
  Future<BestSellerSnapshot?> getBestSellerThisMonth(String businessId) async {
    try {
      final now = DateTime.now().toUtc();
      final monthStart = DateTime.utc(now.year, now.month, 1);

      // Fetch all sales for this month
      final salesResponse = await _client
          .from('sales')
          .select('id')
          .eq('business_id', businessId)
          .gte('created_at', monthStart.toIso8601String());

      final sales = salesResponse as List;
      if (sales.isEmpty) return null;

      final saleIds = sales.map((s) => s['id'] as String).toList();

      // Fetch sale_items for these sales
      final itemsResponse = await _client
          .from('sale_items')
          .select('product_name_snapshot, quantity')
          .inFilter('sale_id', saleIds);

      final items = itemsResponse as List;
      if (items.isEmpty) return null;

      final returned = await _refundItems(
          await _refunds(businessId, monthStart.toIso8601String()));
      final net = netUnitsByName(items, returned);
      if (net.isEmpty) return null;

      return BestSellerSnapshot(
          productName: net.first.name, totalQuantity: net.first.quantity);
    } catch (e) {
      throw AppError((l) => l.errorLoadBestSeller);
    }
  }

  /// Get a snapshot for a custom date range (inclusive of both dates).
  /// [from] is the start of the first day, [to] is the end of the last day.
  Future<RangeSnapshot> getRangeSnapshot({
    required String businessId,
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      // Ensure 'to' includes the full day by bumping to start of next day
      final fromUtc = DateTime.utc(from.year, from.month, from.day);
      final toUtc =
          DateTime.utc(to.year, to.month, to.day).add(const Duration(days: 1));

      final fromStr = fromUtc.toIso8601String();
      final toStr = toUtc.toIso8601String();

      // Fetch sales in range
      final salesResponse = await _client
          .from('sales')
          .select()
          .eq('business_id', businessId)
          .gte('created_at', fromStr)
          .lt('created_at', toStr)
          .order('created_at', ascending: false);

      final sales = (salesResponse as List)
          .map((json) => Sale.fromJson(json as Map<String, dynamic>))
          .toList();

      final revenueUsd = sales.fold<double>(
          0.0, (sum, s) => sum + s.totalUsd);
      final salesCount = sales.length;

      // Fetch expenses in range (both recurring and one-off)
      final expensesResponse = await _client
          .from('expenses')
          .select('amount_usd')
          .eq('business_id', businessId)
          .gte('created_at', fromStr)
          .lt('created_at', toStr);

      final expenseRows = expensesResponse as List;
      final expensesUsd = expenseRows.fold<double>(
          0.0, (sum, row) => sum + (row['amount_usd'] as num).toDouble());

      final refunds = await _refunds(businessId, fromStr, toStr);

      return RangeSnapshot(
        revenueUsd: revenueUsd,
        salesCount: salesCount,
        expensesUsd: expensesUsd,
        sales: sales,
        refundedUsd: sumUsd(refunds, 'total_usd'),
        refundCount: refunds.length,
      );
    } catch (e) {
      throw AppError((l) => l.errorLoadRangeData);
    }
  }
}
