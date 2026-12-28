import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/cart_item.dart';
import 'package:crm_pos/models/customer.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/cart_provider.dart';
import 'package:crm_pos/providers/customer_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/providers/tag_provider.dart';
import 'package:crm_pos/screens/cart_panel.dart';
import 'package:crm_pos/screens/pos_screen.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/utils/cash_payment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Acme',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

LocalInventory _inventory(String id, String name) => LocalInventory(
  id: id,
  businessId: 'b1',
  name: name,
  isArchived: false,
  createdAt: DateTime(2026),
);

final _inventories = [_inventory('inv0', 'Main'), _inventory('inv1', 'Branch')];

/// Out of stock, low and plenty.
final _products = [
  for (final (i, qty) in [(0, 0), (1, 2), (2, 50)])
    Product(
      id: 'p$i',
      businessId: 'b1',
      name: 'Item$i',
      category: 'Drinks',
      costPriceUsd: 1,
      sellPriceUsd: 2.5,
      quantity: qty,
    ),
];

/// Names typed by the shop, which stay as typed in every language.
const _data = [
  'Acme',
  'Main',
  'Branch',
  'DRINKS',
  'Drinks',
  'Item0',
  'Item1',
  'Item2',
  'Item9',
];

class _SeededCart extends CartNotifier {
  _SeededCart(List<CartItem> items) {
    state = items;
  }
}

List<CartItem> _cartItems({int quantity = 2}) => [
  CartItem(
    // Not on the POS grid, so every card shows its stock badge.
    productId: 'p9',
    productName: 'Item9',
    unitPriceUsd: 2.5,
    costPriceUsd: 3,
    quantity: quantity,
    availableStock: 50,
  ),
];

final _customers = [
  Customer(
    id: 'c1',
    businessId: 'b1',
    name: 'Rami',
    phone: '+96170123456',
    createdAt: DateTime(2026),
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  String language = 'ar',
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(_business),
        isOnlineProvider.overrideWith((ref) => true),
        isSyncingProvider.overrideWith((ref) => false),
        ...overrides,
      ],
      child: localizedApp(screen, locale: Locale(language)),
    ),
  );
  await tester.pump();
  await tester.pump();
}

List<Override> _pos({
  Future<List<Product>> Function()? products,
  List<LocalInventory>? posInventories,
  int cartQuantity = 0,
}) => [
  productListProvider.overrideWith(
    (ref) => (products ?? () async => _products)(),
  ),
  posInventoriesProvider.overrideWith(
    (ref) async => posInventories ?? _inventories,
  ),
  currentInventoryIdProvider.overrideWith((ref) async => 'inv0'),
  currentInventoryProvider.overrideWith((ref) async => _inventories[0]),
  cartProvider.overrideWith(
    (ref) => _SeededCart(
      cartQuantity == 0 ? [] : _cartItems(quantity: cartQuantity),
    ),
  ),
];

List<Override> _cart({
  String paymentType = 'cash',
  CashTender? tender,
  double? cardUsd,
  List<CartItem>? items,
}) => [
  cartProvider.overrideWith((ref) => _SeededCart(items ?? _cartItems())),
  customerListProvider.overrideWith((ref) async => _customers),
  customerTagsProvider.overrideWith((ref, id) async => []),
  paymentTypeProvider.overrideWith((ref) => paymentType),
  if (tender != null) cashTenderProvider.overrideWith((ref) => tender),
  if (cardUsd != null) cardAmountProvider.overrideWith((ref) => cardUsd),
];

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

AppLocalizations get _ar => lookupAppLocalizations(const Locale('ar'));
AppLocalizations get _en => lookupAppLocalizations(const Locale('en'));

void main() {
  group('POS in Arabic', () {
    testWidgets('products, stock words and the cart bar', (tester) async {
      // A tall phone, so all three product cards are on screen.
      tester.view.physicalSize = const Size(412, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, const PosScreen(), overrides: _pos(cartQuantity: 3));

      expect(find.text('نقطة البيع'), findsOneWidget);
      expect(find.text('نفد المخزون'), findsOneWidget);
      expect(find.text('بقي 2 (قليل)'), findsOneWidget);
      expect(find.text('50 في المخزون'), findsOneWidget);
      expect(find.text('السلة • 3 أصناف'), findsOneWidget);
      expect(find.text('إتمام البيع'), findsOneWidget);
      // The search hint names the SKU, a code that stays in Latin letters.
      expectNoEnglishText(tester, allowed: [..._data, 'SKU']);
    });

    testWidgets('no products in the location', (tester) async {
      await _pump(
        tester,
        const PosScreen(),
        overrides: _pos(products: () async => const []),
      );

      expect(find.text('لا منتجات في Main'), findsOneWidget);
      expectNoEnglishText(tester, allowed: [..._data, 'SKU']);
    });

    testWidgets('products fail to load', (tester) async {
      await _pump(
        tester,
        const PosScreen(),
        overrides: _pos(products: () => Future.error(Exception('boom'))),
      );

      expect(find.text('تعذّر تحميل المنتجات'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      // The error's own detail is shown under the title as it came.
      expectNoEnglishText(tester, allowed: [..._data, 'SKU', 'boom']);
    });

    testWidgets('no location to sell from', (tester) async {
      await _pump(
        tester,
        const PosScreen(),
        overrides: _pos(posInventories: const []),
      );

      expect(find.textContaining('لا يوجد فرع مخصّص لك للبيع'), findsOneWidget);
      expectNoEnglishText(tester, allowed: [..._data, 'SKU']);
    });

    testWidgets('a location you cannot sell from', (tester) async {
      await _pump(
        tester,
        const PosScreen(),
        overrides: _pos(posInventories: [_inventories[1]]),
      );

      expect(find.textContaining('لا يمكنك البيع من Main'), findsOneWidget);
      expect(find.text('تبديل'), findsOneWidget);
      expectNoEnglishText(tester, allowed: [..._data, 'SKU']);
    });
  });

  group('cart bar plurals', () {
    for (final (count, ar, en) in [
      (1, 'السلة • صنف واحد', 'Cart • 1 item'),
      (2, 'السلة • صنفان', 'Cart • 2 items'),
      (3, 'السلة • 3 أصناف', 'Cart • 3 items'),
      (11, 'السلة • 11 صنفًا', 'Cart • 11 items'),
    ]) {
      test('$count', () {
        expect(_ar.posCartBar(count), ar);
        expect(_en.posCartBar(count), en);
      });
    }
  });

  group('Cart in Arabic', () {
    testWidgets('items, totals and payment types', (tester) async {
      await _pump(tester, const CartPanel(), overrides: _cart());

      expect(find.text('السلة'), findsOneWidget);
      expect(find.text('المجموع (دولار)'), findsOneWidget);
      expect(find.text('447,500 ل.ل.'), findsOneWidget);
      expect(find.text('نقداً'), findsOneWidget);
      expect(find.text('بطاقة'), findsOneWidget);
      expect(find.text('مقسّم'), findsOneWidget);
      // The item costs more than its price.
      expect(find.text(r'السعر أقل من الكلفة ($3.00)'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('the empty cart', (tester) async {
      await _pump(tester, const CartPanel(), overrides: _cart(items: []));

      expect(find.text('سلتك فارغة'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('the payment row is worded in Arabic', (tester) async {
      await _pump(
        tester,
        const CartPanel(),
        overrides: _cart(
          tender: const CashTender(usd: 10, lbp: 89500),
          items: _cartItems(quantity: 2),
        ),
      );

      final change = find.textContaining('الباقي');
      expect(change, findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('the cash sheet with change in both currencies', (
      tester,
    ) async {
      await _pump(
        tester,
        const CartPanel(),
        overrides: _cart(tender: const CashTender(usd: 6, lbp: 44000)),
      );
      await _tap(tester, find.byKey(const Key('payment-summary')));

      expect(find.text('دفع نقدي'), findsOneWidget);
      expect(find.text('إعطاء الباقي بـ'), findsOneWidget);
      expect(find.text('مختلط'), findsOneWidget);
      expect(find.text('تم'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('mixed change reads "\$1 + 44,750 ل.ل."', (tester) async {
      await _pump(
        tester,
        const CartPanel(),
        overrides: [
          // $6.50 for $5.00: $1.50 back, $1 and the rest in LBP.
          ..._cart(tender: const CashTender(usd: 6.5)),
          changeModeProvider.overrideWith((ref) => ChangeMode.mixed),
        ],
      );
      await _tap(tester, find.byKey(const Key('payment-summary')));

      final result = find.descendant(
        of: find.byKey(const Key('payment-result')),
        matching: find.textContaining('الباقي:'),
      );
      expect(result, findsOneWidget);
      final text = tester.widget<Text>(result).data!;
      expect(text, r'الباقي: $1 + 44,750 ل.ل.');
    });

    testWidgets('split errors are in Arabic', (tester) async {
      await _pump(
        tester,
        const CartPanel(),
        overrides: _cart(paymentType: 'split', cardUsd: 999),
      );
      expect(find.text('يجب أن يكون أقل من المجموع'), findsOneWidget);

      await _tap(tester, find.byKey(const Key('payment-summary')));
      expect(find.text('دفع مقسّم'), findsWidgets);
      expect(find.text('مبلغ البطاقة'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);

      await _pump(
        tester,
        const CartPanel(),
        overrides: _cart(paymentType: 'split'),
      );
      expect(find.text('أدخل مبلغ البطاقة'), findsOneWidget);
    });

    testWidgets('the customer picker and the add-customer dialog', (
      tester,
    ) async {
      await _pump(tester, const CartPanel(), overrides: _cart());
      await _tap(tester, find.text('ربط زبون'));

      expect(find.text('اختر زبوناً'), findsOneWidget);
      expectNoEnglishText(tester, allowed: [..._data, 'Rami']);

      await _tap(tester, find.text('إضافة جديد'));
      expect(find.text('إضافة زبون'), findsOneWidget);
      expect(find.text('الهاتف (اختياري)'), findsOneWidget);
      expectNoEnglishText(tester, allowed: [..._data, 'Rami']);
    });

    testWidgets('the price dialog', (tester) async {
      await _pump(tester, const CartPanel(), overrides: _cart());
      await _tap(tester, find.byIcon(Icons.edit).first);

      expect(find.text('تعديل السعر — Item9'), findsOneWidget);
      expect(find.text('تطبيق'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });
  });

  testWidgets('English stays word for word', (tester) async {
    await _pump(
      tester,
      const PosScreen(),
      language: 'en',
      overrides: _pos(cartQuantity: 1),
    );
    expect(find.text('Point of Sale'), findsOneWidget);
    expect(find.text('Cart • 1 item'), findsOneWidget);
    expect(find.text('2 left (Low)'), findsOneWidget);
  });
}
