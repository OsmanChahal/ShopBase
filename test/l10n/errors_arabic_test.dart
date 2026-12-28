import 'package:crm_pos/app.dart';
import 'package:crm_pos/database/app_database.dart';
import 'package:crm_pos/database/local_inventory_repository.dart';
import 'package:crm_pos/database/local_refund_repository.dart';
import 'package:crm_pos/database/sync_queue_repository.dart';
import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/product.dart';
import 'package:crm_pos/models/refund.dart';
import 'package:crm_pos/providers/cart_provider.dart';
import 'package:crm_pos/providers/product_provider.dart';
import 'package:crm_pos/sync/sync_engine.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:crm_pos/utils/app_error.dart';
import 'package:crm_pos/utils/error_text.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';

const ar = Locale('ar');
const en = Locale('en');

/// An app wired to the root ScaffoldMessenger, as `CrmPosApp` is, so
/// `errorText` and the sync snackbars follow its language.
Widget messengerApp(Locale locale) => MaterialApp(
  locale: locale,
  localizationsDelegates: l10nDelegates,
  supportedLocales: l10nLocales,
  scaffoldMessengerKey: rootScaffoldMessengerKey,
  home: const Scaffold(body: SizedBox()),
);

/// The error [call] throws.
Future<Object> caught(Future<void> Function() call) async {
  try {
    await call();
  } catch (e) {
    return e;
  }
  fail('expected an error');
}

Object caughtSync(void Function() call) {
  try {
    call();
  } catch (e) {
    return e;
  }
  fail('expected an error');
}

const cola = Product(
  id: 'p1',
  businessId: 'b',
  name: 'Cola',
  costPriceUsd: 0.5,
  sellPriceUsd: 1,
  quantity: 2,
);

class _FakeEngine implements SyncEngine {
  List<AppError> next = [];

  @override
  Future<void> sync(String businessId) async {}

  @override
  List<AppError> takeRejections() {
    final out = next;
    next = [];
    return out;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeQueue implements SyncQueueRepository {
  bool failed = false;

  @override
  Future<bool> hasFailedEntries() async => failed;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _orchestrator = Provider((ref) => SyncOrchestrator(ref));

void main() {
  group('AppError and errorText', () {
    test('toString is English and errorText without an app is English', () {
      final e = AppError((l) => l.errorOnlyLeftInStock(2));
      expect(e.toString(), 'Only 2 left in stock');
      expect(errorText(e), 'Only 2 left in stock');
    });

    test('a plain Exception keeps its text without the prefix', () {
      expect(errorText(Exception('Boom')), 'Boom');
    });

    testWidgets('errorText follows an Arabic app', (tester) async {
      await tester.pumpWidget(messengerApp(ar));
      expect(
        errorText(AppError((l) => l.errorOnlyLeftInStock(2))),
        'تبقّى 2 فقط في المخزون',
      );
    });
  });

  group('serverMessageText', () {
    final arL = lookupAppLocalizations(ar);
    final enL = lookupAppLocalizations(en);
    const known = {
      'Insufficient stock: have 3, need 5':
          'الكمية غير كافية: المتوفر 3، المطلوب 5',
      'Not allowed to refund this sale': 'غير مسموح بإرجاع هذا البيع',
      'Product and inventory do not belong to the same business':
          'المنتج والفرع لا يتبعان المتجر نفسه',
      'Refund does not belong to the sale': 'هذا الإرجاع لا يخص هذا البيع',
      'Refund is more than was sold': 'الإرجاع أكثر مما تم بيعه',
      'Refunded item is not part of this sale':
          'الصنف المُرجَع ليس من هذا البيع',
      'Sale item not found for refund': 'لم يُعثر على صنف البيع المراد إرجاعه',
      'Sale not found for refund': 'لم يُعثر على البيع المراد إرجاعه',
      'Unknown stock reason: gift': 'سبب غير معروف لحركة المخزون: gift',
    };

    test('translates each of the server\'s messages', () {
      known.forEach((english, arabic) {
        expect(serverMessageText(arL, english), arabic, reason: english);
        expect(serverMessageText(enL, english), english, reason: english);
      });
    });

    test('leaves an unknown message as it came', () {
      expect(serverMessageText(arL, 'Something new'), 'Something new');
    });
  });

  group('offline errors in Arabic', () {
    late AppDatabase db;
    late SyncQueueRepository queue;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      queue = SyncQueueRepository(db);
    });

    tearDown(() => db.close());

    testWidgets('cart: past the stock and out of stock', (tester) async {
      await tester.pumpWidget(messengerApp(ar));
      final cart = CartNotifier()
        ..addToCart(cola)
        ..addToCart(cola);
      expect(
        errorText(caughtSync(() => cart.addToCart(cola))),
        'تبقّى 2 فقط في المخزون',
      );
      expect(
        errorText(
          caughtSync(
            () => CartNotifier().addToCart(
              const Product(
                businessId: 'b',
                name: 'Cola',
                costPriceUsd: 0.5,
                sellPriceUsd: 1,
                quantity: 0,
              ),
            ),
          ),
        ),
        'Cola غير متوفر في المخزون',
      );
    });

    testWidgets('locations: last active one and same-place transfer', (
      tester,
    ) async {
      await tester.pumpWidget(messengerApp(ar));
      final repo = LocalInventoryRepository(db, queue);
      final main = await tester.runAsync(
        () => repo.createInventory(businessId: 'b', name: 'Main'),
      );
      final archive = await tester.runAsync(
        () => caught(() => repo.archiveInventory(main!)),
      );
      expect(errorText(archive!), 'لا يمكن أرشفة آخر فرع نشط');
      final transfer = await tester.runAsync(
        () => caught(
          () => repo.transferStock(
            businessId: 'b',
            fromInventoryId: main!,
            toInventoryId: main,
            items: const [TransferLine('p1', 1)],
          ),
        ),
      );
      expect(errorText(transfer!), 'يجب أن يختلف الفرع المصدر عن الوجهة');
    });

    testWidgets('refund: nothing to refund', (tester) async {
      await tester.pumpWidget(messengerApp(ar));
      final refunds = LocalRefundRepository(db, queue);
      final e = await tester.runAsync(
        () => caught(
          () => refunds.createRefund(
            saleId: 's',
            lines: const [],
            refundMethod: RefundMethod.cash,
          ),
        ),
      );
      expect(e, isA<RefundException>());
      expect((e! as RefundException).message, 'Nothing to refund');
      expect(errorText(e), 'لا شيء لإرجاعه');
    });

    test('the same errors stay English word for word', () async {
      final repo = LocalInventoryRepository(db, queue);
      final main = await repo.createInventory(businessId: 'b', name: 'Main');
      expect(
        errorText(await caught(() => repo.archiveInventory(main))),
        'Cannot archive the last active inventory',
      );
      expect(
        errorText(
          caughtSync(
            () => CartNotifier()
              ..addToCart(cola)
              ..addToCart(cola)
              ..addToCart(cola),
          ),
        ),
        'Only 2 left in stock',
      );
    });
  });

  group('sync snackbars', () {
    late _FakeEngine engine;
    late _FakeQueue queue;
    late ProviderContainer container;

    setUp(() {
      engine = _FakeEngine();
      queue = _FakeQueue();
      container = ProviderContainer(
        overrides: [
          syncEngineProvider.overrideWithValue(engine),
          syncQueueRepositoryProvider.overrideWithValue(queue),
        ],
      );
    });

    tearDown(() => container.dispose());

    Future<void> sync(WidgetTester tester) async {
      await tester.runAsync(
        () => container.read(_orchestrator).runSync(businessId: 'b'),
      );
      await tester.pump();
    }

    testWidgets('all synced, pending, and rejections in Arabic', (
      tester,
    ) async {
      await tester.pumpWidget(messengerApp(ar));

      await sync(tester);
      expect(find.text('تمت مزامنة كل التغييرات'), findsOneWidget);

      queue.failed = true;
      await sync(tester);
      expect(
        find.text('بعض التغييرات بانتظار المزامنة وستُزامَن تلقائياً'),
        findsOneWidget,
      );

      queue.failed = false;
      engine.next = [
        AppError((l) => serverMessageText(l, 'Refund is more than was sold')),
      ];
      await sync(tester);
      expect(
        find.text('تم رفض تغيير: الإرجاع أكثر مما تم بيعه'),
        findsOneWidget,
      );

      engine.next = [
        AppError((l) => l.errorAlreadyExists),
        AppError((l) => l.errorNoPermission),
        AppError((l) => l.errorAlreadyExists),
      ];
      await sync(tester);
      expect(
        find.text('تم رفض 3 تغييرات. آخرها: هذا موجود مسبقاً'),
        findsOneWidget,
      );
    });

    testWidgets('English word for word', (tester) async {
      await tester.pumpWidget(messengerApp(en));

      await sync(tester);
      expect(find.text('All changes synced'), findsOneWidget);

      engine.next = [AppError((l) => l.errorNoPermission)];
      await sync(tester);
      expect(
        find.text(
          "A change was rejected: You don't have permission for this change",
        ),
        findsOneWidget,
      );

      engine.next = [
        AppError((l) => l.errorNoPermission),
        AppError((l) => l.errorAlreadyExists),
      ];
      await sync(tester);
      expect(
        find.text('2 changes were rejected. Last: That already exists'),
        findsOneWidget,
      );
    });

    test('Arabic plural forms of the rejection count', () {
      final l = lookupAppLocalizations(ar);
      expect(l.syncRejectedMany(2, 'x'), 'تم رفض تغييرين. آخرها: x');
      expect(l.syncRejectedMany(11, 'x'), 'تم رفض 11 تغييراً. آخرها: x');
      expect(l.syncRejectedMany(100, 'x'), 'تم رفض 100 تغيير. آخرها: x');
    });
  });
}
