import 'package:crm_pos/services/crm_analytics_service.dart';
import 'package:crm_pos/services/dashboard_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_supabase.dart';

// FakeSupabase ignores filters: each table returns all its rows, so every
// row here stands for "in the requested window".

String at(DateTime t) => t.toIso8601String();

final dec5 = DateTime(2026, 12, 5, 10);
final dec9 = DateTime(2026, 12, 9, 15);

Map<String, dynamic> sale(String id, double usd, DateTime t) => {
  'id': id,
  'business_id': 'b',
  'total_usd': usd,
  'total_lbp': usd * 89500,
  'exchange_rate_used': 89500,
  'payment_type': 'cash',
  'created_at': at(t),
};

Map<String, dynamic> refund(String id, double usd, DateTime t) => {
  'id': id,
  'total_usd': usd,
  'created_at': at(t),
};

Map<String, dynamic> item(String name, int qty) => {
  'product_name_snapshot': name,
  'quantity': qty,
};

void main() {
  late FakeSupabase fake;

  setUp(() => fake = FakeSupabase());

  bool askedForRefundsOf(String businessId) => fake.requests.any(
    (r) =>
        r.url.path.endsWith('/sale_refunds') &&
        r.url.query.contains('business_id=eq.$businessId'),
  );

  group('DashboardService', () {
    late DashboardService service;
    setUp(() => service = DashboardService(fake.client));

    test('today: sales, refunds and net', () async {
      fake.tables['sales'] = [sale('s1', 15.5, dec9), sale('s2', 4.5, dec9)];
      fake.tables['sale_refunds'] = [refund('r1', 9, dec9)];

      final today = await service.getTodaysSales('b');
      expect(today.totalUsd, 20);
      expect(today.count, 2);
      expect(today.refundedUsd, 9);
      expect(today.refundCount, 1);
      expect(today.netUsd, 11);
      expect(askedForRefundsOf('b'), isTrue);
    });

    test('today without refunds is unchanged', () async {
      fake.tables['sales'] = [sale('s1', 15.5, dec9)];
      final today = await service.getTodaysSales('b');
      expect(today.netUsd, 15.5);
      expect(today.refundCount, 0);
    });

    test('month revenue is net of refunds', () async {
      fake.tables['sales'] = [sale('s1', 15.5, dec5), sale('s2', 4.5, dec9)];
      fake.tables['sale_refunds'] = [
        refund('r1', 9, dec9),
        refund('r2', 1, dec9),
      ];
      expect(await service.getMonthRevenue('b'), 10);
    });

    test('best seller subtracts returned units', () async {
      fake.tables['sales'] = [sale('s1', 50, dec5)];
      fake.tables['sale_items'] = [item('Cola', 10), item('Chips', 8)];
      fake.tables['sale_refunds'] = [refund('r1', 25, dec9)];
      fake.tables['sale_refund_items'] = [item('Cola', 5)];

      final best = await service.getBestSellerThisMonth('b');
      expect(best!.productName, 'Chips');
      expect(best.totalQuantity, 8);
    });

    test('best seller is null when everything came back', () async {
      fake.tables['sales'] = [sale('s1', 9, dec5)];
      fake.tables['sale_items'] = [item('Cola', 2)];
      fake.tables['sale_refunds'] = [refund('r1', 9, dec9)];
      fake.tables['sale_refund_items'] = [item('Cola', 2)];
      expect(await service.getBestSellerThisMonth('b'), isNull);
    });

    test('best seller does not ask for refund items without refunds', () async {
      fake.tables['sales'] = [sale('s1', 9, dec5)];
      fake.tables['sale_items'] = [item('Cola', 2)];
      final best = await service.getBestSellerThisMonth('b');
      expect(best!.totalQuantity, 2);
      expect(
        fake.requests.any((r) => r.url.path.endsWith('/sale_refund_items')),
        isFalse,
      );
    });

    test('range: refunds, net revenue and capital', () async {
      fake.tables['sales'] = [sale('s1', 15.5, dec5), sale('s2', 4.5, dec9)];
      fake.tables['sale_refunds'] = [refund('r1', 9, dec9)];
      fake.tables['expenses'] = [
        {'amount_usd': 3},
      ];

      final range = await service.getRangeSnapshot(
        businessId: 'b',
        from: DateTime(2026, 12, 1),
        to: DateTime(2026, 12, 9),
      );
      expect(range.revenueUsd, 20);
      expect(range.salesCount, 2);
      expect(range.refundedUsd, 9);
      expect(range.refundCount, 1);
      expect(range.netRevenueUsd, 11);
      expect(range.capitalUsd, 8);
      expect(askedForRefundsOf('b'), isTrue);
    });
  });

  group('CrmAnalyticsService', () {
    late CrmAnalyticsService service;
    setUp(() => service = CrmAnalyticsService(fake.client));
    final from = DateTime(2026, 12, 1);
    final to = DateTime(2026, 12, 9);

    test('revenue over time is net, refunds on their own day', () async {
      fake.tables['sales'] = [sale('s1', 15.5, dec5)];
      fake.tables['sale_refunds'] = [refund('r1', 9, dec9)];

      final days = await service.getRevenueOverTime(
        businessId: 'b',
        from: from,
        to: to,
      );
      expect(days.map((d) => d.value), [15.5, -9.0]);
      expect(askedForRefundsOf('b'), isTrue);
    });

    test('average order value uses net revenue', () async {
      fake.tables['sales'] = [sale('s1', 15.5, dec5), sale('s2', 4.5, dec9)];
      fake.tables['sale_refunds'] = [refund('r1', 9, dec9)];
      expect(
        await service.getAverageOrderValue(businessId: 'b', from: from, to: to),
        5.5,
      );
    });

    test('average order value is 0 without sales', () async {
      fake.tables['sale_refunds'] = [refund('r1', 9, dec9)];
      expect(
        await service.getAverageOrderValue(businessId: 'b', from: from, to: to),
        0,
      );
    });

    test('top sellers subtract returned units, top 5', () async {
      fake.tables['sales'] = [sale('s1', 100, dec5)];
      fake.tables['sale_items'] = [
        for (final (name, qty) in [
          ('A', 10),
          ('B', 9),
          ('C', 8),
          ('D', 7),
          ('E', 6),
          ('F', 5),
        ])
          item(name, qty),
      ];
      fake.tables['sale_refunds'] = [refund('r1', 10, dec9)];
      fake.tables['sale_refund_items'] = [item('A', 10), item('B', 5)];

      final top = await service.getTopSellingProducts(
        businessId: 'b',
        from: from,
        to: to,
      );
      expect(top.map((p) => (p.name, p.quantity)), [
        ('C', 8),
        ('D', 7),
        ('E', 6),
        ('F', 5),
        ('B', 4),
      ]);
    });
  });
}
