import 'package:crm_pos/models/business.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/providers/auth_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/screens/product_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/l10n.dart';

final _business = Business(
  id: 'b1',
  ownerId: 'o1',
  name: 'Shop',
  currencyRate: 89500,
  createdAt: DateTime(2026),
);

/// Records the product the form saves instead of writing it anywhere.
class _RecordingActions extends ProductActions {
  _RecordingActions(super.ref);

  Product? added;
  Product? updated;

  @override
  Future<Product> addProduct(Product product) async => added = product;

  @override
  Future<Product> updateProduct(Product product) async => updated = product;
}

const _product = Product(
  id: 'p1',
  inventoryId: 'inv1',
  businessId: 'b1',
  name: 'Cola',
  costPriceUsd: 0.5,
  sellPriceUsd: 1,
  quantity: 10,
  returnDays: 21,
);

void main() {
  late _RecordingActions actions;

  /// Opens the form from a home screen, so saving can pop back to it.
  Future<void> openForm(WidgetTester tester, {Product? product}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentBusinessProvider.overrideWithValue(_business),
          productCategoryProvider.overrideWith((ref) async => const []),
          productActionsProvider.overrideWith(
            (ref) => actions = _RecordingActions(ref),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: l10nDelegates,
          supportedLocales: l10nLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProductFormScreen(product: product),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder returnField() =>
      find.widgetWithText(TextFormField, 'Return period (days)');

  Future<void> fillNewProduct(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Product Name *'),
      'Cola',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cost Price *'),
      '0.5',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Sell Price *'),
      '1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Quantity *'),
      '10',
    );
  }

  Future<void> setReturnDays(WidgetTester tester, String text) async {
    await tester.ensureVisible(returnField());
    await tester.enterText(returnField(), text);
  }

  Future<void> save(WidgetTester tester, String label) async {
    // The add screen's title is also "Add Product": find the button itself.
    final button = find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((w) => w is ElevatedButton),
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('shows the field in a Returns section with help', (tester) async {
    await openForm(tester);
    await tester.ensureVisible(returnField());

    expect(find.text('RETURNS'), findsOneWidget);
    expect(returnField(), findsOneWidget);
    expect(
      find.text("Leave empty for 14 days. 0 = can't be returned."),
      findsOneWidget,
    );
  });

  group('adding a product', () {
    testWidgets('empty saves no period (14 days)', (tester) async {
      await openForm(tester);
      await fillNewProduct(tester);

      await save(tester, 'Add Product');

      expect(actions.added, isNotNull);
      expect(actions.added!.returnDays, isNull);
    });

    testWidgets('0 saves 0 (not returnable)', (tester) async {
      await openForm(tester);
      await fillNewProduct(tester);
      await setReturnDays(tester, '0');

      await save(tester, 'Add Product');

      expect(actions.added!.returnDays, 0);
    });

    testWidgets('30 saves 30', (tester) async {
      await openForm(tester);
      await fillNewProduct(tester);
      await setReturnDays(tester, '30');

      await save(tester, 'Add Product');

      expect(actions.added!.returnDays, 30);
    });

    testWidgets('more than 3650 days is refused', (tester) async {
      await openForm(tester);
      await fillNewProduct(tester);
      await setReturnDays(tester, '4000');

      await save(tester, 'Add Product');

      // Not saved: the form stays open with the error under the field.
      expect(find.byType(ProductFormScreen), findsOneWidget);
      expect(find.text('Enter 0 to 3650 days'), findsOneWidget);
    });
  });

  group('editing a product', () {
    testWidgets('shows the saved period', (tester) async {
      await openForm(tester, product: _product);
      await tester.ensureVisible(returnField());

      expect(
        tester.widget<TextFormField>(returnField()).controller!.text,
        '21',
      );
    });

    testWidgets('clearing it saves no period', (tester) async {
      await openForm(tester, product: _product);
      await setReturnDays(tester, '');

      await save(tester, 'Update Product');

      expect(actions.updated, isNotNull);
      expect(actions.updated!.returnDays, isNull);
    });

    testWidgets('a new value is saved', (tester) async {
      await openForm(tester, product: _product);
      await setReturnDays(tester, '7');

      await save(tester, 'Update Product');

      expect(actions.updated!.returnDays, 7);
    });
  });
}
