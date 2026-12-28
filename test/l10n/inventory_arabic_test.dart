import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/cart_item.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/cart_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/screens/product_form_screen.dart';
import 'package:crm_pos/screens/product_list_screen.dart';
import 'package:crm_pos/screens/stock_adjust_dialog.dart';
import 'package:crm_pos/widgets/inventory_switcher_sheet.dart';
import 'package:crm_pos/widgets/inventory_ui_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';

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
      inventoryId: 'inv0',
      name: 'Item$i',
      category: 'Drinks',
      costPriceUsd: 1,
      sellPriceUsd: 2.5,
      quantity: qty,
    ),
];

/// Names typed by the shop, and the SKU code, which stay as they are.
const _data = ['Main', 'Branch', 'Drinks', 'Item0', 'Item1', 'Item2', 'SKU'];

class _CartWithItem extends CartNotifier {
  _CartWithItem() {
    state = [
      CartItem(
        productId: 'p2',
        productName: 'Item2',
        unitPriceUsd: 2.5,
        costPriceUsd: 1,
        quantity: 1,
        availableStock: 50,
      ),
    ];
  }
}

List<Override> _overrides({
  AsyncValue<List<Product>>? filtered,
  String query = '',
  List<String> categories = const [],
}) => [
  currentBusinessProvider.overrideWithValue(
    Business(
      id: 'b1',
      ownerId: 'o1',
      name: 'Acme',
      currencyRate: 89500,
      createdAt: DateTime(2026),
    ),
  ),
  filteredProductListProvider.overrideWithValue(
    filtered ?? AsyncData(_products),
  ),
  productListProvider.overrideWith((ref) async => _products),
  productSearchQueryProvider.overrideWith((ref) => query),
  productCategoryProvider.overrideWith((ref) async => categories),
  accessibleInventoriesProvider.overrideWith((ref) async => _inventories),
  currentInventoryIdProvider.overrideWith((ref) async => 'inv0'),
  currentInventoryProvider.overrideWith((ref) async => _inventories[0]),
  primaryInventoryIdProvider.overrideWith((ref) async => 'inv0'),
  inventorySummariesProvider.overrideWith(
    (ref) async => [
      InventorySummary(_inventories[0], 3, 52, 2),
      InventorySummary(_inventories[1], 0, 0, 0),
    ],
  ),
  isAdminProvider.overrideWithValue(true),
  hasPermissionProvider.overrideWith((ref, key) => true),
  cartProvider.overrideWith((ref) => _CartWithItem()),
];

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  String language = 'ar',
  List<Override>? overrides,
}) async {
  tester.view.physicalSize = const Size(412, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides ?? _overrides(),
      child: localizedApp(home, locale: Locale(language)),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// A screen with one button that runs [open], for sheets and dialogs.
Widget _opener(void Function(BuildContext, WidgetRef) open) => Consumer(
  builder: (context, ref, _) => Scaffold(
    body: Center(
      child: IconButton(
        key: const Key('open'),
        icon: const Icon(Icons.open_in_new),
        onPressed: () => open(context, ref),
      ),
    ),
  ),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('open')));
  await tester.pumpAndSettle();
}

AppLocalizations get _ar => lookupAppLocalizations(const Locale('ar'));
AppLocalizations get _en => lookupAppLocalizations(const Locale('en'));

void main() {
  group('Inventory tab in Arabic', () {
    testWidgets('products in stock, low and out of stock', (tester) async {
      await _pump(tester, const ProductListScreen());

      expect(find.text('المخزون'), findsOneWidget);
      expect(find.text('2 نشط'), findsOneWidget);
      expect(find.text('إجمالي الأصناف:'), findsOneWidget);
      expect(find.text('نفد المخزون'), findsWidgets);
      expect(find.text('منخفض (2)'), findsOneWidget);
      expect(find.text('جيد (50)'), findsOneWidget);
      expect(find.text('بلغ الحد الأدنى (≤ 5)'), findsOneWidget);
      expect(find.text('إعادة تعبئة'), findsWidgets);
      expect(find.text('ابحث عن منتجات في Main...'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('an empty location', (tester) async {
      await _pump(
        tester,
        const ProductListScreen(),
        overrides: _overrides(filtered: const AsyncData([])),
      );
      expect(find.text('لا منتجات في Main'), findsOneWidget);
      expect(find.textContaining('اضغط + لإضافة منتج'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('a search with no match', (tester) async {
      await _pump(
        tester,
        const ProductListScreen(),
        overrides: _overrides(filtered: const AsyncData([]), query: 'zz'),
      );
      expect(find.text('لا منتجات تطابق "zz"'), findsOneWidget);
      expectNoEnglishText(tester, allowed: [..._data, 'zz']);
    });

    testWidgets('failing to load', (tester) async {
      await _pump(
        tester,
        const ProductListScreen(),
        overrides: _overrides(
          filtered: AsyncError(Exception('boom'), StackTrace.empty),
        ),
      );
      expect(find.text('تعذّر تحميل المنتجات'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      // The error's own detail is shown under the title as it came.
      expectNoEnglishText(tester, allowed: [..._data, 'boom']);
    });
  });

  group('product form in Arabic', () {
    testWidgets('adding: labels and required-field errors', (tester) async {
      await _pump(tester, const ProductFormScreen());

      expect(find.text('إضافة منتج'), findsWidgets);
      expect(find.text('التسعير (دولار)'), findsOneWidget);
      expect(find.text('مدة الإرجاع (أيام)'), findsOneWidget);
      expectNoEnglishText(tester, allowed: _data);

      final save = find.widgetWithText(ElevatedButton, 'إضافة منتج');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pump();
      expect(find.text('هذا الحقل مطلوب'), findsWidgets);
      expectNoEnglishText(tester, allowed: _data);
    });

    testWidgets('editing, with categories', (tester) async {
      await _pump(
        tester,
        ProductFormScreen(product: _products[2]),
        overrides: _overrides(categories: const ['Drinks']),
      );

      expect(find.text('المنتج'), findsOneWidget);
      expect(find.text('تحديث المنتج'), findsOneWidget);
      expect(
        find.text('استخدم تعديل المخزون (في الأعلى) للتغيير'),
        findsOneWidget,
      );
      expectNoEnglishText(tester, allowed: _data);
    });
  });

  testWidgets('stock adjust dialog in Arabic, with a signed confirm', (
    tester,
  ) async {
    await _pump(
      tester,
      _opener(
        (context, _) => showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          builder: (_) => StockAdjustDialog(product: _products[2]),
        ),
      ),
    );
    await _open(tester);

    expect(find.text('تعديل المخزون'), findsOneWidget);
    expect(find.text('الحالي'), findsOneWidget);
    expect(find.text('بلا تغيير'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);

    await tester.tap(find.text('+1'));
    await tester.pump();
    final confirm = find.textContaining('تأكيد');
    expect(confirm, findsOneWidget);
    // The "+1" keeps its sign in front, inside the Arabic sentence.
    expect(tester.widget<Text>(confirm).data, 'تأكيد (\u2066+1\u2069)');
  });

  testWidgets('location switcher in Arabic', (tester) async {
    await _pump(
      tester,
      _opener((context, _) => showInventorySwitcher(context)),
    );
    await _open(tester);

    expect(find.text('اختر الفرع'), findsOneWidget);
    expect(find.text('نقل البضاعة بين الفروع'), findsOneWidget);
    expect(find.text('رئيسي'), findsOneWidget);
    expect(find.text('صنفان مخزونهما منخفض'), findsOneWidget);
    expect(find.text('لا مخزون بعد'), findsOneWidget);
    expect(find.text('3 منتجات • 52 وحدة'), findsOneWidget);
    expect(find.text('إضافة مستودع / فرع جديد'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);
  });

  testWidgets('switch confirmation in Arabic (POS uses it too)', (
    tester,
  ) async {
    await _pump(
      tester,
      _opener(
        (context, ref) =>
            switchInventoryWithConfirm(context, ref, _inventories[1]),
      ),
    );
    await _open(tester);

    expect(find.text('تبديل الفرع؟'), findsOneWidget);
    expect(find.text('تبديل وإفراغ'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);
  });

  group('plurals', () {
    for (final (n, low, products, units) in [
      (1, 'صنف واحد مخزونه منخفض', 'منتج واحد', 'وحدة واحدة'),
      (2, 'صنفان مخزونهما منخفض', 'منتجان', 'وحدتان'),
      (3, '3 أصناف مخزونها منخفض', '3 منتجات', '3 وحدات'),
      (11, '11 صنفًا مخزونه منخفض', '11 منتجًا', '11 وحدة'),
    ]) {
      test('$n', () {
        expect(_ar.locationSwitchLowStock(n), low);
        expect(_ar.locationSwitchProducts(n), products);
        expect(_ar.locationSwitchUnits(n), units);
        expect(
          _en.locationSwitchLowStock(n),
          n == 1 ? '1 Item Low Stock' : '$n Items Low Stock',
        );
        expect(
          _en.locationSwitchProducts(n),
          n == 1 ? '1 Product' : '$n Products',
        );
      });
    }
  });

  testWidgets('English stays word for word', (tester) async {
    await _pump(tester, const ProductListScreen(), language: 'en');
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('2 Active'), findsOneWidget);
    expect(find.text('Low (2)'), findsOneWidget);
    expect(find.text('Search products in Main...'), findsOneWidget);
  });
}
