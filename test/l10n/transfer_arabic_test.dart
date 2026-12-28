import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/local_product_repository.dart';
import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/inventory_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/widgets/transfer_stock_sheet.dart';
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

final _main = _inventory('inv0', 'Main');
final _branch = _inventory('inv1', 'Branch');

/// Cola: 10 at Main (healthy), 2 at Branch (low, threshold 5).
class _FakeProductRepository implements LocalProductRepository {
  @override
  Future<List<ProductWithStock>> getProductsForInventory(
    String businessId,
    String inventoryId,
  ) async => [
    ProductWithStock(
      const LocalProduct(
        id: 'p1',
        businessId: 'b1',
        name: 'Cola',
        sku: 'C-1',
        costPriceUsd: 1,
        sellPriceUsd: 2.5,
        quantity: 10,
        lowStockThreshold: 5,
      ),
      LocalStockRow(
        productId: 'p1',
        inventoryId: inventoryId,
        quantity: inventoryId == 'inv0' ? 10 : 2,
        sellPriceUsd: 2.5,
        costPriceUsd: 1,
        lowStockThreshold: 5,
      ),
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Names typed by the shop, the SKU label and code, which stay as they are.
const _data = ['Main', 'Branch', 'Cola', 'SKU', 'C-1'];

Future<void> _open(
  WidgetTester tester, {
  String language = 'ar',
  List<LocalInventory>? editable,
  List<String> productIds = const ['p1'],
}) async {
  tester.view.physicalSize = const Size(412, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currentBusinessProvider.overrideWithValue(
          Business(
            id: 'b1',
            ownerId: 'o1',
            name: 'Acme',
            currencyRate: 89500,
            createdAt: DateTime(2026),
          ),
        ),
        isAdminProvider.overrideWithValue(true),
        editableInventoriesProvider.overrideWith(
          (ref) async => editable ?? [_main, _branch],
        ),
        primaryInventoryIdProvider.overrideWith((ref) async => 'inv0'),
        currentInventoryIdProvider.overrideWith((ref) async => 'inv0'),
        localProductRepositoryProvider.overrideWithValue(
          _FakeProductRepository(),
        ),
      ],
      child: localizedApp(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: IconButton(
                key: const Key('open'),
                icon: const Icon(Icons.open_in_new),
                onPressed: () => showTransferStockSheet(
                  context,
                  fromInventoryId: 'inv0',
                  toInventoryId: 'inv1',
                  productIds: productIds,
                ),
              ),
            ),
          ),
        ),
        locale: Locale(language),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open')));
  await tester.pumpAndSettle();
}

/// Taps the stepper's + [times] times.
Future<void> _plus(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.text('+'));
    await tester.pump();
  }
}

AppLocalizations get _ar => lookupAppLocalizations(const Locale('ar'));
AppLocalizations get _en => lookupAppLocalizations(const Locale('en'));

void main() {
  testWidgets('a product line, a quantity and the projection in Arabic', (
    tester,
  ) async {
    await _open(tester);
    await _plus(tester, 2);

    expect(find.text('نقل البضاعة'), findsOneWidget);
    expect(find.text('الفرع المصدر (من)'), findsOneWidget);
    expect(find.text('رئيسي • منتج واحد • 10 وحدات'), findsOneWidget);
    expect(find.text('تنبيه مخزون منخفض (صنف واحد)'), findsOneWidget);
    expect(find.textContaining('/ وحدة • SKU C-1'), findsOneWidget);
    expect(find.text('الكمية المنقولة'), findsOneWidget);
    expect(find.text('الحد الأقصى (10)'), findsOneWidget);
    expect(find.text('7 وحدات'), findsOneWidget);
    expect(find.text('لا يزال جيداً'), findsOneWidget);
    expect(find.text('صنف واحد منخفض'), findsOneWidget);
    expect(find.text('تأكيد النقل (3 وحدات)'), findsOneWidget);
    expect(find.text('إلغاء والعودة إلى المخزون'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);
  });

  testWidgets('the change keeps its sign in front', (tester) async {
    await _open(tester);
    await _plus(tester, 2);
    expect(find.text('\u2066(-3)\u2069'), findsOneWidget);
    expect(find.text('\u2066(+3)\u2069'), findsOneWidget);
  });

  testWidgets('nothing picked yet', (tester) async {
    await _open(tester, productIds: const []);
    expect(find.text('اضغط لاختيار منتج'), findsOneWidget);
    expect(find.text('تأكيد النقل'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);
  });

  testWidgets('fewer than two locations', (tester) async {
    await _open(tester, editable: [_main]);
    expect(find.textContaining('تحتاج إلى فرعين على الأقل'), findsOneWidget);
    expectNoEnglishText(tester, allowed: _data);
  });

  group('plurals', () {
    for (final (n, units, low, confirm) in [
      (1, 'وحدة واحدة', 'صنف واحد منخفض', 'تأكيد النقل (وحدة واحدة)'),
      (2, 'وحدتان', 'صنفان منخفضان', 'تأكيد النقل (وحدتان)'),
      (3, '3 وحدات', '3 أصناف منخفضة', 'تأكيد النقل (3 وحدات)'),
      (11, '11 وحدة', '11 صنفًا منخفضًا', 'تأكيد النقل (11 وحدة)'),
    ]) {
      test('$n', () {
        expect(_ar.transferUnits(n), units);
        expect(_ar.transferItemsLow(n), low);
        expect(_ar.transferConfirmUnits(n), confirm);
        expect(
          _en.transferConfirmUnits(n),
          n == 1 ? 'Confirm Transfer (1 Unit)' : 'Confirm Transfer ($n Units)',
        );
      });
    }
  });

  testWidgets('English stays word for word', (tester) async {
    await _open(tester, language: 'en');
    await _plus(tester, 2);
    expect(find.text('Transfer Stock'), findsOneWidget);
    expect(find.text('Primary • 1 products • 10 units'), findsOneWidget);
    expect(find.text('Low Stock Alert (1 item)'), findsOneWidget);
    expect(find.text('\$2.50 / unit • SKU C-1'), findsOneWidget);
    expect(find.text('7 units'), findsOneWidget);
    expect(find.text('(+3)'), findsOneWidget);
    expect(find.text('Confirm Transfer (3 Units)'), findsOneWidget);
  });
}
