import 'package:crm_pos/l10n/app_localizations.dart';
import 'package:crm_pos/models/expense.dart';
import 'package:crm_pos/providers/expense_provider.dart';
import 'package:crm_pos/screens/expense_form_screen.dart';
import 'package:crm_pos/screens/expense_list_screen.dart';
import 'package:crm_pos/sync/sync_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n.dart';

const _ar = Locale('ar');
AppLocalizations get _enL => lookupAppLocalizations(const Locale('en'));

const _expenses = [
  Expense(
    id: 'e1',
    businessId: 'b1',
    label: 'Rent',
    amountUsd: 500,
    isRecurring: true,
  ),
  Expense(
    id: 'e2',
    businessId: 'b1',
    label: 'Salary',
    amountUsd: 300,
    isRecurring: true,
  ),
  Expense(
    id: 'e3',
    businessId: 'b1',
    label: 'Paint',
    amountUsd: 40,
    isRecurring: false,
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  List<Override> overrides = const [],
  bool online = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isOnlineProvider.overrideWith((ref) => online),
        isSyncingProvider.overrideWith((ref) => false),
        ...overrides,
      ],
      child: localizedApp(screen, locale: _ar),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  group('Expenses list in Arabic', () {
    testWidgets('section headers with counts and row tags', (tester) async {
      await _pump(
        tester,
        const ExpenseListScreen(),
        overrides: [expenseListProvider.overrideWith((ref) async => _expenses)],
      );

      expect(find.text('المصاريف'), findsOneWidget);
      expect(find.text('مصاريف شهرية دورية (2)'), findsOneWidget);
      expect(find.text('مصاريف لمرة واحدة (1)'), findsOneWidget);
      expect(find.text('شهري'), findsNWidgets(2));
      expect(find.text('لمرة واحدة'), findsOneWidget);
      expectNoEnglishText(tester, allowed: const ['Rent', 'Salary', 'Paint']);
    });

    testWidgets('empty', (tester) async {
      await _pump(
        tester,
        const ExpenseListScreen(),
        overrides: [expenseListProvider.overrideWith((ref) async => [])],
      );

      expect(find.text('لا مصاريف بعد'), findsOneWidget);
      expect(find.text('اضغط + لإضافة أول مصروف'), findsOneWidget);
      expectNoEnglishText(tester);
    });

    testWidgets('error', (tester) async {
      await _pump(
        tester,
        const ExpenseListScreen(),
        overrides: [
          expenseListProvider.overrideWith(
            (ref) => Future<List<Expense>>.error(Exception('boom')),
          ),
        ],
      );

      expect(find.text('تعذّر تحميل المصاريف'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
    });

    testWidgets('offline notice', (tester) async {
      await _pump(tester, const ExpenseListScreen(), online: false);

      expect(
        find.text('تحتاج هذه الصفحة إلى اتصال بالإنترنت لتحميلها'),
        findsOneWidget,
      );
      expect(find.text('اتصل بالإنترنت للوصول إلى هذه الصفحة'), findsOneWidget);
      expectNoEnglishText(tester);
    });
  });

  group('Expense form in Arabic', () {
    testWidgets('add: fields, switch text and errors', (tester) async {
      await _pump(tester, const ExpenseFormScreen());

      expect(find.text('إضافة مصروف'), findsNWidgets(2)); // title and button
      expect(find.text('اسم المصروف *'), findsOneWidget);
      expect(find.text('مثلاً: إيجار المحل، راتب موظف - علي'), findsOneWidget);
      expect(find.text('المبلغ (دولار) *'), findsOneWidget);
      expect(find.text('مصروف شهري دوري؟'), findsOneWidget);
      expect(
        find.text('هذه تكلفة شهرية ثابتة (مثل الإيجار أو الراتب)'),
        findsOneWidget,
      );

      // New expenses start as monthly; switch to one-off.
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(find.text('هذا مصروف لمرة واحدة'), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(find.text('هذا الحقل مطلوب'), findsNWidgets(2));

      await tester.enterText(find.byType(TextFormField).last, '0');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(find.text('أدخل رقماً موجباً صحيحاً'), findsOneWidget);
    });

    testWidgets('edit: title, button and the delete dialog', (tester) async {
      await _pump(tester, ExpenseFormScreen(expense: _expenses.first));

      expect(find.text('تعديل المصروف'), findsOneWidget);
      expect(find.text('تحديث المصروف'), findsOneWidget);

      await tester.tap(find.byTooltip('حذف المصروف'));
      await tester.pumpAndSettle();
      expect(find.text('حذف المصروف'), findsWidgets);
      expect(
        find.text('حذف هذا المصروف؟ لا يمكن التراجع عن ذلك.'),
        findsOneWidget,
      );
      expect(find.text('إلغاء'), findsOneWidget);
      expect(find.text('حذف'), findsOneWidget);
    });
  });

  test('English wording is unchanged', () {
    expect(_enL.expenseRecurringSection(3), 'Recurring Monthly (3)');
    expect(_enL.expenseOneOffSection(1), 'One-Off (1)');
    expect(
      _enL.expenseDeleteBody,
      "Delete this expense? This can't be undone.",
    );
    expect(_enL.offlineTitle, 'This needs an internet connection to load');
    expect(
      _enL.offlineSubtitle,
      'Connect to the internet to access this screen',
    );
  });
}
