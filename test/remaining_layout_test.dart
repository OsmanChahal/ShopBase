import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/expense.dart';
import 'package:crm_pos/models/invitation_lookup_result.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/models/sale.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/expense_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/providers/refund_provider.dart';
import 'package:crm_pos/providers/sale_provider.dart';
import 'package:crm_pos/providers/session_provider.dart';
import 'package:crm_pos/providers/staff_provider.dart';
import 'package:crm_pos/screens/customer_form_screen.dart';
import 'package:crm_pos/screens/expense_form_screen.dart';
import 'package:crm_pos/screens/expense_list_screen.dart';
import 'package:crm_pos/screens/home_screen.dart';
import 'package:crm_pos/screens/login_screen.dart';
import 'package:crm_pos/screens/no_business_screen.dart';
import 'package:crm_pos/screens/product_form_screen.dart';
import 'package:crm_pos/screens/receipt_screen.dart';
import 'package:crm_pos/screens/register_screen.dart';
import 'package:crm_pos/screens/sales_history_screen.dart';
import 'package:crm_pos/screens/staff_password_setup_screen.dart';
import 'package:crm_pos/screens/staff_register_screen.dart';
import 'package:crm_pos/screens/staff_waiting_screen.dart';
import 'package:crm_pos/screens/subscription_screen.dart';
import 'package:crm_pos/screens/welcome_screen.dart';
import 'package:crm_pos/services/staff_service.dart';
import 'package:crm_pos/sync/sync_provider.dart';

import 'helpers/layout_harness.dart';
import 'helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme Trading Company International',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

const _longError =
    'Could not reach the server. Please check your internet connection, '
    'make sure the device date and time are correct, and try again in a few '
    'minutes. If the problem keeps happening, contact support.';

final _bigSale = Sale(
  id: 's1',
  businessId: 'b1',
  totalUsd: 12345.67,
  totalLbp: 1104931200,
  exchangeRateUsed: 89500,
  paymentType: 'card',
  createdAt: DateTime(2026, 12, 31, 23, 59),
  items: const [
    SaleItem(
      id: 'i1',
      saleId: 's1',
      productId: 'p1',
      productNameSnapshot:
          'Extra Large Premium Organic Olive Oil Bottle 5 Litres Imported',
      quantity: 999,
      unitPriceUsd: 1234.56,
      subtotalUsd: 9999.99,
    ),
    SaleItem(
      id: 'i2',
      saleId: 's1',
      productId: 'p2',
      productNameSnapshot: 'Bread',
      quantity: 2,
      unitPriceUsd: 1.5,
      subtotalUsd: 3,
    ),
    SaleItem(
      id: 'i3',
      saleId: 's1',
      productId: 'p3',
      productNameSnapshot: 'Coffee',
      quantity: 10,
      unitPriceUsd: 234.27,
      subtotalUsd: 2342.68,
    ),
  ],
);

final _sales = [
  _bigSale,
  Sale(
    id: 's2',
    businessId: 'b1',
    totalUsd: 3.5,
    totalLbp: 313250,
    exchangeRateUsed: 89500,
    paymentType: 'cash',
    createdAt: DateTime(2026, 1, 2, 9, 5),
  ),
];

const _expenses = [
  Expense(
    id: 'e1',
    businessId: 'b1',
    label: 'Shop rent for the main branch downtown',
    amountUsd: 123456.78,
  ),
  Expense(
    id: 'e2',
    businessId: 'b1',
    label: 'Electricity generator subscription',
    amountUsd: 99999.99,
    isRecurring: false,
  ),
];

const _product = Product(
  id: 'p1',
  businessId: 'b1',
  name: 'Extra Large Premium Organic Olive Oil Bottle 5 Litres',
  sku: 'OLV-5L-PREMIUM-0001',
  category: 'Groceries',
  costPriceUsd: 1234.56,
  sellPriceUsd: 2345.67,
  quantity: 12345,
);

/// Answers the status check with [status], or fails with [_longError].
class _FakeStaffService implements StaffService {
  _FakeStaffService(this.status);

  final String? status;

  @override
  Future<InvitationLookupResult> checkInvitationStatus(
    String invitationId,
  ) async {
    if (status == null) throw Exception(_longError);
    return InvitationLookupResult(
      id: invitationId,
      businessId: 'b1',
      businessName: _business.name,
      status: status!,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

/// The initial pull always fails, so Home shows its error state.
class _FailingSessionActions implements SessionActions {
  @override
  Future<bool> pullInitialDataIfNeeded(String businessId) async =>
      throw Exception(_longError);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        isOnlineProvider.overrideWith((ref) => true),
        refundSummariesProvider.overrideWith((ref) async => {}),
        productCategoryProvider.overrideWith(
          (ref) async => const ['Groceries', 'Household Cleaning Supplies'],
        ),
        ...overrides,
      ],
      child: MaterialApp(
        localizationsDelegates: l10nDelegates,
        supportedLocales: l10nLocales,
        home: screen,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// A past sale the user may refund, so the receipt shows "Refund / Return".
final _refundable = <Override>[
  hasPermissionProvider.overrideWith((ref, key) => true),
  saleRefundStateProvider.overrideWith(
    (ref, saleId) async => SaleRefundState(
      saleId: saleId,
      soldAt: _bigSale.createdAt,
      rate: _bigSale.exchangeRateUsed,
      customerId: null,
      lines: [
        for (final item in _bigSale.items!)
          RefundableLine(
            item: item,
            refunded: 0,
            returnDays: null,
            deadline: null,
            withinPeriod: true,
          ),
      ],
      refunds: const [],
    ),
  ),
];

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump();
}

void main() {
  group('No overflow on any size, keyboard or text scale', () {
    testWidgets('receipt with long names and a billion-LBP total', (
      tester,
    ) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          ReceiptScreen(sale: _bigSale),
          overrides: _refundable,
        ),
      );
    });

    testWidgets('receipt of a huge split sale with change', (tester) async {
      final sale = Sale(
        id: 's1',
        businessId: 'b1',
        totalUsd: _bigSale.totalUsd,
        totalLbp: _bigSale.totalLbp,
        exchangeRateUsed: 89500,
        paymentType: 'split',
        createdAt: _bigSale.createdAt,
        items: _bigSale.items,
        cardUsd: 9999.99,
        cashReceivedUsd: 99999,
        cashReceivedLbp: 999999999,
        changeUsd: 99999,
        changeLbp: 999999999,
      );
      await expectNoOverflow(
        tester,
        () => _pump(tester, ReceiptScreen(sale: sale), overrides: _refundable),
      );
    });

    testWidgets('receipt from checkout with the share button', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          ReceiptScreen(
            sale: _bigSale,
            isFromCheckout: true,
            customerName: 'Mohammad Abdallah',
            customerPhone: '+961 70 123 456',
          ),
        ),
      );
    });

    testWidgets('sales history with large amounts', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          const SalesHistoryScreen(),
          overrides: [salesListProvider.overrideWith((ref) async => _sales)],
        ),
      );
    });

    testWidgets('sales history empty', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          const SalesHistoryScreen(),
          overrides: [salesListProvider.overrideWith((ref) async => [])],
        ),
      );
    });

    testWidgets('sales history error', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          const SalesHistoryScreen(),
          overrides: [
            salesListProvider.overrideWith(
              (ref) => Future<List<Sale>>.error(Exception(_longError)),
            ),
          ],
        ),
      );
    });

    testWidgets('expenses with large totals', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          const ExpenseListScreen(),
          overrides: [
            expenseListProvider.overrideWith((ref) async => _expenses),
          ],
        ),
      );
    });

    testWidgets('expenses empty', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          const ExpenseListScreen(),
          overrides: [expenseListProvider.overrideWith((ref) async => [])],
        ),
      );
    });

    testWidgets('expenses error', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          const ExpenseListScreen(),
          overrides: [
            expenseListProvider.overrideWith(
              (ref) => Future<List<Expense>>.error(Exception(_longError)),
            ),
          ],
        ),
      );
    });

    testWidgets('welcome', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, const WelcomeScreen()),
      );
    });

    testWidgets('subscription', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, const SubscriptionScreen()),
      );
    });

    testWidgets('no business', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, const NoBusinessScreen()),
      );
    });

    for (final (label, status) in [
      // 'invited' shows the same waiting layout as 'awaiting_approval'
      // without opening a realtime channel.
      ('waiting', 'invited'),
      ('declined', 'declined'),
      ('error', null),
    ]) {
      testWidgets('staff waiting: $label', (tester) async {
        await expectNoOverflow(
          tester,
          () => _pump(
            tester,
            StaffWaitingScreen(
              invitationId: 'inv1',
              businessName: _business.name,
              email: 'someone.with.a.long.address@example.com',
            ),
            overrides: [
              staffServiceProvider.overrideWithValue(_FakeStaffService(status)),
            ],
          ),
        );
      });
    }

    testWidgets('home when the initial pull fails', (tester) async {
      await expectNoOverflow(tester, () async {
        await _pump(
          tester,
          const HomeScreen(),
          overrides: [
            sessionActionsProvider.overrideWithValue(_FailingSessionActions()),
            hasPermissionProvider.overrideWith((ref, key) => false),
          ],
        );
        expect(find.text('Failed to set up local database'), findsOneWidget);
      });
    });

    testWidgets('product form: add', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, const ProductFormScreen()),
      );
    });

    testWidgets('product form: edit', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, const ProductFormScreen(product: _product)),
      );
    });

    testWidgets('login', (tester) async {
      await expectNoOverflow(tester, () => _pump(tester, const LoginScreen()));
    });

    testWidgets('register', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, const RegisterScreen()),
      );
    });

    testWidgets('staff register', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, const StaffRegisterScreen()),
      );
    });

    testWidgets('staff password setup', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(
          tester,
          const StaffPasswordSetupScreen(
            invitationId: 'inv1',
            email: 'someone.with.a.long.address@example.com',
          ),
        ),
      );
    });

    testWidgets('customer form', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, const CustomerFormScreen()),
      );
    });

    testWidgets('expense form', (tester) async {
      await expectNoOverflow(
        tester,
        () => _pump(tester, ExpenseFormScreen(expense: _expenses.first)),
      );
    });
  });

  group('Product form field pairs', () {
    testWidgets('side by side when wide', (tester) async {
      setLayout(tester, size: const Size(800, 1280));
      await _pump(tester, const ProductFormScreen(product: _product));

      final cost = tester.getTopLeft(find.text('Cost Price *'));
      final sell = tester.getTopLeft(find.text('Sell Price *'));
      expect(sell.dy, cost.dy);
      expect(sell.dx, greaterThan(cost.dx));
    });

    testWidgets('stacked on a small phone', (tester) async {
      setLayout(tester, size: const Size(320, 568));
      await _pump(tester, const ProductFormScreen(product: _product));
      await _scrollTo(tester, find.text('Sell Price *'));

      final cost = tester.getTopLeft(find.text('Cost Price *'));
      final sell = tester.getTopLeft(find.text('Sell Price *'));
      expect(sell.dy, greaterThan(cost.dy));
    });
  });

  group('Welcome', () {
    testWidgets('small phone with large text: Join as Staff reachable', (
      tester,
    ) async {
      setLayout(tester, size: const Size(320, 568), textScale: 2.0);
      await _pump(tester, const WelcomeScreen());

      await _scrollTo(tester, find.text('Join as Staff'));
      await tester.tap(find.text('Join as Staff'));
      await tester.pumpAndSettle();
      expect(find.byType(StaffRegisterScreen), findsOneWidget);
    });

    testWidgets('normal phone: fits without scrolling', (tester) async {
      setLayout(tester, size: const Size(412, 915));
      await _pump(tester, const WelcomeScreen());

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.maxScrollExtent, 0);
      expect(
        tester.getBottomLeft(find.text('Join as Staff')).dy,
        lessThan(915),
      );
    });
  });

  testWidgets('receipt keeps the full LBP total on a small phone', (
    tester,
  ) async {
    setLayout(tester, size: const Size(320, 568), textScale: 2.0);
    await _pump(tester, ReceiptScreen(sale: _bigSale), overrides: _refundable);
    expect(find.text('Refund / Return'), findsOneWidget);
    await _scrollTo(tester, find.text('LBP 1,104,931,200'));

    expect(find.text('LBP 1,104,931,200'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
