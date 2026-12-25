import 'package:app3_expense_tracker/app.dart';
import 'package:app3_expense_tracker/models/transaction.dart';
import 'package:app3_expense_tracker/services/budget_storage.dart';
import 'package:app3_expense_tracker/state/budget_store.dart';
import 'package:app3_expense_tracker/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> startApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final store = BudgetStore(BudgetStorage());
  await store.load();
  await tester.pumpWidget(HolidayBudgetApp(store: store));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> addTransaction(
  WidgetTester tester,
  String title,
  String amount, {
  bool income = false,
}) async {
  await tester.tap(find.text('Add transaction'));
  await tester.pumpAndSettle();
  if (income) await tapVisible(tester, find.text('Income').last);
  await tester.enterText(find.byKey(const Key('amount-input')), amount);
  await tester.enterText(find.byKey(const Key('title-input')), title);
  await tapVisible(tester, find.byType(FilledButton));
}

String balance(WidgetTester tester) {
  return tester.widget<Text>(find.byKey(const Key('balance'))).data!;
}

void main() {
  testWidgets('adds transactions and updates the balance', (tester) async {
    await startApp(tester);
    expect(find.text('No transactions yet'), findsOneWidget);

    await addTransaction(tester, 'Pocket money', '20000', income: true);
    expect(find.textContaining('last 7 days'), findsNothing);
    await addTransaction(tester, 'Jollof rice', '2500');
    expect(find.textContaining('last 7 days'), findsOneWidget);
    expect(balance(tester), '₦17,500');
  });

  testWidgets('swipes to delete and restores with undo', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Bus fare', '800');

    await tester.ensureVisible(find.text('Bus fare'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Bus fare'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Bus fare'), findsNothing);
    expect(balance(tester), '₦0');

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Bus fare'), findsOneWidget);
    expect(balance(tester), '−₦800');
  });

  testWidgets('filters by type and category', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Pocket money', '20000', income: true);
    await addTransaction(tester, 'Jollof rice', '2500');

    await tapVisible(tester, find.text('Expense'));
    expect(find.text('Jollof rice'), findsOneWidget);
    expect(find.text('Pocket money'), findsNothing);

    await tapVisible(tester, find.text('Transport'));
    expect(find.text('Jollof rice'), findsNothing);
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('selects a day on the chart', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Jollof rice', '2500');
    final today = Formatters.weekday(DateTime.now());

    await tapVisible(tester, find.text(today));
    expect(find.text('₦2,500 spent, Today'), findsOneWidget);
    await tapVisible(tester, find.text(today));
    expect(find.text('₦2,500 spent in the last 7 days'), findsOneWidget);
  });

  testWidgets('edits a transaction', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Jollof rice', '2500');
    await tapVisible(tester, find.text('Jollof rice'));
    await tester.enterText(find.byKey(const Key('amount-input')), '3000');
    await tapVisible(tester, find.text('Save changes'));
    expect(balance(tester), '−₦3,000');
  });

  testWidgets('shows a monthly report', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Jollof rice', '2500');
    await tester.tap(find.byTooltip('Monthly report'));
    await tester.pumpAndSettle();
    expect(find.text('Where it went'), findsOneWidget);
    expect(find.textContaining('100%'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing recorded this month'), findsOneWidget);
  });

  testWidgets('blocks invalid transactions', (tester) async {
    await startApp(tester);
    await addTransaction(tester, '', '-20');
    expect(find.text('Enter a title'), findsOneWidget);
    expect(find.text('Amount must be more than zero'), findsOneWidget);
  });

  testWidgets('sets a budget', (tester) async {
    await startApp(tester);
    await tapVisible(tester, find.text('Set a budget'));
    await tester.enterText(find.byKey(const Key('budget-input')), '30000');
    await tester.tap(find.text('Save budget'));
    await tester.pumpAndSettle();
    expect(find.text('₦30,000 left'), findsOneWidget);
    expect(find.text('₦30,000 a month'), findsOneWidget);
  });

  testWidgets('the budget starts again every month', (tester) async {
    await startApp(tester);
    final now = DateTime.now();
    final store = tester
        .widget<HolidayBudgetApp>(find.byType(HolidayBudgetApp))
        .store;
    Transaction spent(String id, double amount, DateTime date) => Transaction(
      id: id,
      title: id,
      amount: amount,
      category: TransactionCategory.food,
      date: date,
    );
    await store.setBudget(10000);
    await store.save(spent('Old', 9000, DateTime(now.year, now.month, 0)));
    await store.save(spent('New', 4000, DateTime(now.year, now.month, 1)));
    await tester.pumpAndSettle();
    expect(find.text('₦6,000 left'), findsOneWidget);
    expect(balance(tester), '−₦13,000');
  });

  testWidgets('shows the amount in naira while it is typed', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    for (final (typed, shown) in [
      ('2500000', '₦2,500,000'),
      ('1200.5', '₦1,200.50'),
      ('abc', 'Amount in naira'),
      ('-5', 'Amount in naira'),
    ]) {
      await tester.enterText(find.byKey(const Key('amount-input')), typed);
      await tester.pump();
      expect(find.text(shown), findsOneWidget);
    }
  });

  testWidgets('saves towards a goal', (tester) async {
    await startApp(tester);
    await tapVisible(tester, find.text('Set a goal'));
    await tester.enterText(find.byKey(const Key('goal-name')), 'New laptop');
    await tester.enterText(find.byKey(const Key('goal-target')), '50000');
    await tapVisible(tester, find.text('Save goal'));

    await tester.enterText(find.byKey(const Key('goal-amount')), '20000');
    await tapVisible(tester, find.text('Add money'));
    expect(find.text('₦30,000 to go'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('goal-amount')), '30000');
    await tapVisible(tester, find.text('Take money out'));
    expect(find.text('You have ₦20,000 saved'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('₦20,000 saved'), findsOneWidget);
  });

  testWidgets('keeps kobo when the budget is edited', (tester) async {
    await startApp(tester);
    await tapVisible(tester, find.text('Set a budget'));
    final input = find.byKey(const Key('budget-input'));
    await tester.enterText(input, '45000.5');
    await tapVisible(tester, find.text('Save budget'));
    await tapVisible(tester, find.text('₦45,000.50 a month'));
    expect(
      tester
          .widget<EditableText>(
            find.descendant(of: input, matching: find.byType(EditableText)),
          )
          .controller
          .text,
      '45000.5',
    );

    await tapVisible(tester, find.byTooltip('Remove budget'));
    expect(find.text('Set a budget'), findsOneWidget);
  });

  testWidgets('withdraws every kobo and cancels a goal edit', (tester) async {
    await startApp(tester);
    await tapVisible(tester, find.text('Set a goal'));
    await tester.enterText(find.byKey(const Key('goal-name')), 'Shoes');
    await tester.enterText(find.byKey(const Key('goal-target')), '10');
    await tapVisible(tester, find.text('Save goal'));
    for (final amount in ['0.7', '0.1']) {
      await tester.enterText(find.byKey(const Key('goal-amount')), amount);
      await tapVisible(tester, find.text('Add money'));
    }
    await tester.enterText(find.byKey(const Key('goal-amount')), '0.8');
    await tapVisible(tester, find.text('Take money out'));
    expect(find.text('₦10 to go'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('₦10 to go'), findsOneWidget);
  });

  testWidgets('undo updates an open report', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Bus fare', '800');
    await tester.ensureVisible(find.text('Bus fare'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Bus fare'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Monthly report'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing recorded this month'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Biggest expense'), findsOneWidget);
  });

  for (final size in const [Size(320, 568), Size(844, 390), Size(1280, 800)]) {
    testWidgets('fits ${size.width}x${size.height} with large text', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await startApp(tester);
      await addTransaction(tester, 'A very long title for a purchase', '99999');
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Monthly report'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Set a goal'));
      await tester.enterText(find.byKey(const Key('goal-name')), 'Laptop');
      await tester.enterText(find.byKey(const Key('goal-target')), '900000');
      await tapVisible(tester, find.text('Save goal'));
      expect(tester.takeException(), isNull);
    });
  }
}
