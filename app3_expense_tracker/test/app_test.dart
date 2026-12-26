import 'dart:io';

import 'package:app3_expense_tracker/app.dart';
import 'package:app3_expense_tracker/models/repeating_transaction.dart';
import 'package:app3_expense_tracker/models/transaction.dart';
import 'package:app3_expense_tracker/models/transaction_filter.dart';
import 'package:app3_expense_tracker/screens/app_shell.dart';
import 'package:app3_expense_tracker/services/budget_storage.dart';
import 'package:app3_expense_tracker/services/settings_storage.dart';
import 'package:app3_expense_tracker/services/transaction_sheet.dart';
import 'package:app3_expense_tracker/state/budget_store.dart';
import 'package:app3_expense_tracker/state/settings_store.dart';
import 'package:app3_expense_tracker/utils/formatters.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> startApp(WidgetTester tester, {bool keepData = false}) async {
  if (!keepData) SharedPreferences.setMockInitialValues({});
  final store = BudgetStore(BudgetStorage());
  final settings = SettingsStore(SettingsStorage());
  await Future.wait([store.load(), settings.load()]);
  await tester.pumpWidget(
    HolidayBudgetApp(key: UniqueKey(), store: store, settings: settings),
  );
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

Future<void> openTab(WidgetTester tester, String label) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  final isWide = find.byType(NavigationRail).evaluate().isNotEmpty;
  await tester.tap(
    find.descendant(
      of: find.byType(isWide ? NavigationRail : NavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

void mockClipboard(WidgetTester tester, ValueChanged<String> onCopied) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.setData') {
        onCopied((call.arguments as Map)['text'] as String);
      }
      return null;
    },
  );
}

void mockShare(
  WidgetTester tester,
  ValueChanged<Map<Object?, Object?>> onShare,
) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/share'),
    (call) async {
      onShare(call.arguments as Map<Object?, Object?>);
      return 'done';
    },
  );
}

Future<void> openNewTransaction(WidgetTester tester) async {
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();
}

Future<void> addTransaction(
  WidgetTester tester,
  String title,
  String amount, {
  bool income = false,
}) async {
  await openNewTransaction(tester);
  if (income) await tapVisible(tester, find.text('Income').last);
  await tester.enterText(find.byKey(const Key('amount-input')), amount);
  await tester.enterText(find.byKey(const Key('title-input')), title);
  await tapVisible(tester, find.byType(FilledButton));
}

String balance(WidgetTester tester) {
  return tester.widget<Text>(find.byKey(const Key('balance'))).data!;
}

Future<void> addDebt(
  WidgetTester tester,
  String person,
  String amount, {
  bool isOwedToMe = true,
}) async {
  await tester.tap(find.text('Add money owed'));
  await tester.pumpAndSettle();
  if (!isOwedToMe) await tapVisible(tester, find.text('I owe them'));
  await tester.enterText(find.byKey(const Key('debt-person')), person);
  await tester.enterText(find.byKey(const Key('debt-amount')), amount);
  await tapVisible(tester, find.text('Add'));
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
    await openTab(tester, 'Report');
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
    await tapVisible(tester, find.text('Everything'));
    await tester.enterText(find.byKey(const Key('budget-input')), '30000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('₦30,000 left'), findsOneWidget);
    final now = DateTime.now();
    final daysLeft = DateTime(now.year, now.month + 1, 0).day - now.day + 1;
    expect(
      find.text('${Formatters.money((30000 ~/ daysLeft).toDouble())} a day'),
      findsOneWidget,
    );
    await openTab(tester, 'Home');
    expect(find.textContaining('a day'), findsOneWidget);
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
    await openNewTransaction(tester);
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
    await tapVisible(tester, find.text('Everything'));
    final input = find.byKey(const Key('budget-input'));
    await tester.enterText(input, '45000.5');
    await tapVisible(tester, find.text('Save'));
    await tapVisible(tester, find.text('₦45,000.50 left'));
    expect(
      tester
          .widget<EditableText>(
            find.descendant(of: input, matching: find.byType(EditableText)),
          )
          .controller
          .text,
      '45000.5',
    );

    await tapVisible(tester, find.byTooltip('Remove amount'));
    await openTab(tester, 'Home');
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
    await openTab(tester, 'Report');
    expect(find.text('Nothing recorded this month'), findsOneWidget);
    await openTab(tester, 'Home');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await openTab(tester, 'Report');
    expect(find.text('Biggest expense'), findsOneWidget);
  });

  testWidgets('searches transactions while typing', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Pocket money', '20000', income: true);
    await addTransaction(tester, 'Jollof rice', '2500');

    await tester.ensureVisible(find.byKey(const Key('search-input')));
    await tester.enterText(find.byKey(const Key('search-input')), 'jol');
    await tester.pumpAndSettle();
    expect(find.text('Jollof rice'), findsOneWidget);
    expect(find.text('Pocket money'), findsNothing);

    await tapVisible(tester, find.text('Income').last);
    expect(find.text('Nothing here yet'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Clear search'));
    expect(find.text('Pocket money'), findsOneWidget);
  });

  testWidgets('repeats a transaction until it is stopped', (tester) async {
    await startApp(tester);
    await openNewTransaction(tester);
    await tester.enterText(find.byKey(const Key('amount-input')), '5000');
    await tester.enterText(find.byKey(const Key('title-input')), 'Data plan');
    await tapVisible(tester, find.text('Monthly'));
    await tapVisible(tester, find.text('Save expense'));

    await tester.tap(find.byTooltip('Repeating transactions'));
    await tester.pumpAndSettle();
    expect(find.text('₦5,000 every month'), findsOneWidget);
    await tester.tap(find.byTooltip('Stop repeating Data plan'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing repeats yet'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('₦5,000 every month'), findsOneWidget);
  });

  testWidgets('warns when a category goes over its limit', (tester) async {
    await startApp(tester);
    await tapVisible(tester, find.text('Set a budget'));
    await tapVisible(tester, find.text('Food'));
    await tester.enterText(find.byKey(const Key('budget-input')), '2000');
    await tapVisible(tester, find.text('Save'));
    await openTab(tester, 'Home');

    await addTransaction(tester, 'Jollof rice', '1500');
    expect(find.textContaining('over its limit'), findsNothing);
    await addTransaction(tester, 'Suya', '1200');
    expect(find.text('Food is ₦700 over its limit'), findsOneWidget);
    await tester.tap(find.text('See budgets'));
    await tester.pumpAndSettle();
    expect(find.text('₦700 over'), findsOneWidget);
    expect(find.text('₦2,700 of ₦2,000 spent'), findsOneWidget);
  });

  testWidgets('moves money between accounts', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Allowance', '20000', income: true);
    await tapVisible(tester, find.text('Mobile'));
    await tapVisible(tester, find.text('Move money'));
    await tester.enterText(find.byKey(const Key('transfer-amount')), '25000');
    await tapVisible(tester, find.text('Move'));
    expect(find.text('Bank has ₦20,000'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('transfer-amount')), '5000');
    await tapVisible(tester, find.text('Move'));
    expect(find.text('Bank to cash'), findsOneWidget);
    expect(find.text('₦15,000'), findsOneWidget);
    expect(find.text('₦5,000'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Remove this move'));
    await tester.pumpAndSettle();
    expect(find.text('₦20,000'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(balance(tester), '₦20,000');
    expect(find.text('₦15,000'), findsOneWidget);
  });

  testWidgets('shows the transactions of one account', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Jollof rice', '2500');
    await openNewTransaction(tester);
    await tester.enterText(find.byKey(const Key('amount-input')), '800');
    await tester.enterText(find.byKey(const Key('title-input')), 'Bus fare');
    await tapVisible(tester, find.text('Cash'));
    await tapVisible(tester, find.text('Save expense'));
    expect(find.text('Food, cash'), findsOneWidget);

    await tapVisible(tester, find.text('Mobile'));
    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    expect(find.text('Bus fare'), findsOneWidget);
    expect(find.text('Jollof rice'), findsNothing);
    await tapVisible(tester, find.byTooltip('Show every account'));
    expect(find.text('Jollof rice'), findsOneWidget);
  });

  testWidgets('hides the amounts until they are shown again', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Pocket money', '20000', income: true);
    await tapVisible(tester, find.byTooltip('Hide amounts'));
    expect(find.textContaining('20,000'), findsNothing);

    await startApp(tester, keepData: true);
    expect(find.textContaining('20,000'), findsNothing);
    await tapVisible(tester, find.byTooltip('Show amounts'));
    expect(balance(tester), '₦20,000');
  });

  testWidgets('uses a past transaction again', (tester) async {
    await startApp(tester);
    await openNewTransaction(tester);
    expect(find.text('Use again'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await addTransaction(tester, 'Jollof rice', '2500');
    await openNewTransaction(tester);
    await tapVisible(tester, find.text('Jollof rice, ₦2,500'));
    await tapVisible(tester, find.text('Save expense'));
    expect(find.text('Jollof rice'), findsNWidgets(2));
    expect(balance(tester), '−₦5,000');
  });

  testWidgets('opens a month from the six month chart', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Jollof rice', '2500');
    await openTab(tester, 'Report');
    expect(find.text('Last 6 months'), findsOneWidget);
    final now = DateTime.now();
    final month = DateTime(now.year, now.month - 2);
    await tapVisible(tester, find.text(Formatters.shortMonth(month)));
    expect(find.text(Formatters.month(month)), findsOneWidget);
    expect(find.text('Nothing recorded this month'), findsOneWidget);
  });

  testWidgets('shrinks the add button while scrolling', (tester) async {
    await startApp(tester);
    for (var i = 1; i <= 6; i++) {
      await addTransaction(tester, 'Item $i', '${i}00');
    }
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Add transaction'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Add transaction'), findsNothing);
    expect(find.byTooltip('Add transaction'), findsOneWidget);
  });

  testWidgets('tracks money owed without changing the balance', (tester) async {
    await startApp(tester);
    await openTab(tester, 'Owed');
    expect(find.text('Nothing owed'), findsOneWidget);
    await tester.tap(find.text('Add money owed'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Add'));
    expect(find.text('Enter a name'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('debt-person')), 'Tolu');
    await tester.enterText(find.byKey(const Key('debt-amount')), '-5');
    await tapVisible(tester, find.text('Add'));
    expect(find.byKey(const Key('debt-amount')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('debt-amount')), '3000');
    await tapVisible(tester, find.text('Add'));
    await addDebt(tester, 'Bisi', '1200', isOwedToMe: false);
    expect(find.text('₦3,000'), findsNWidgets(2));
    expect(find.text('₦1,200'), findsNWidgets(2));
    expect(find.text('Owes you'), findsOneWidget);

    await startApp(tester, keepData: true);
    expect(balance(tester), '₦0');
    await openTab(tester, 'Owed');
    await tapVisible(tester, find.byType(Checkbox).last);
    expect(find.text('Settled'), findsOneWidget);
    expect(find.text('Paid you back'), findsOneWidget);
    expect(find.text('₦3,000'), findsOneWidget);

    await tapVisible(tester, find.byTooltip('Remove Bisi'));
    expect(find.text('Bisi'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Bisi'), findsOneWidget);
  });

  testWidgets('exports the transactions as a spreadsheet', (tester) async {
    Map<Object?, Object?>? shared;
    mockShare(tester, (arguments) => shared = arguments);
    await startApp(tester);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => Directory.systemTemp.path,
    );
    await addTransaction(tester, 'Jollof rice', '2500');
    await openTab(tester, 'Report');
    await tester.runAsync(() async {
      await tester.tap(find.byTooltip('Export transactions'));
      while (shared == null) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect('${shared!['paths']}', contains('holiday-budget.csv'));
    expect(find.text('The share menu could not open'), findsNothing);
  }, timeout: const Timeout(Duration(seconds: 30)));

  test('writes transactions as spreadsheet rows', () {
    final sheet = TransactionSheet.build([
      Transaction(
        id: '1',
        title: 'Rice, "party" pack',
        amount: 2500,
        category: TransactionCategory.food,
        date: DateTime(2026, 12, 25),
      ),
    ]);
    expect(sheet.split('\r\n'), [
      'Date,Title,Type,Category,Account,Amount',
      '2026-12-25,"Rice, ""party"" pack",Expense,Food,Bank,2500.00',
    ]);
  });

  testWidgets('remembers the chosen appearance', (tester) async {
    await startApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Dark'));
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold).last)).brightness;
    expect(brightness(), Brightness.dark);

    await startApp(tester, keepData: true);
    expect(brightness(), Brightness.dark);
  });

  testWidgets('keeps the data when a backup is damaged', (tester) async {
    await startApp(tester);
    await addTransaction(tester, 'Pocket money', '20000', income: true);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Restore a backup'));
    await tester.enterText(
      find.byKey(const Key('backup-input')),
      '{"app":"holiday-budget","data":{"budget":"lots"}}',
    );
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    expect(find.textContaining('This backup is damaged'), findsOneWidget);

    await startApp(tester, keepData: true);
    expect(balance(tester), '₦20,000');
  });

  testWidgets('copies, erases and restores a backup', (tester) async {
    var copied = '';
    mockClipboard(tester, (text) => copied = text);
    await startApp(tester);
    await addTransaction(tester, 'Pocket money', '20000', income: true);
    await tester
        .widget<HolidayBudgetApp>(find.byType(HolidayBudgetApp))
        .store
        .setBudget(30000);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Copy a backup'));
    expect(find.textContaining('Backup copied'), findsOneWidget);
    await tapVisible(tester, find.text('Erase everything'));
    await tester.tap(find.text('Erase'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('No transactions yet'), findsOneWidget);
    expect(find.text('Set a budget'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Restore a backup'));
    await tester.enterText(find.byKey(const Key('backup-input')), 'hello');
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    expect(find.text('This is not a backup from this app'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('backup-input')), copied);
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(balance(tester), '₦20,000');
    expect(find.textContaining('a day'), findsOneWidget);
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
      await openTab(tester, 'Report');
      expect(tester.takeException(), isNull);
      await openTab(tester, 'Owed');
      await addDebt(tester, 'A friend with a very long name', '999999');
      expect(tester.takeException(), isNull);
      await openTab(tester, 'Home');
      await tapVisible(tester, find.byTooltip('Settings'));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final store = tester
          .widget<HolidayBudgetApp>(find.byType(HolidayBudgetApp))
          .store;
      await store.setBudget(1000000);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 3000));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Mobile'));
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Move money'));
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await openNewTransaction(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await store.setLimit(TransactionCategory.food, 2000);
      await store.repeat(
        store.filtered(const TransactionFilter()).first,
        RepeatInterval.monthly,
      );
      await tester.tap(find.byTooltip('Repeating transactions'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.textContaining('a day'));
      expect(tester.takeException(), isNull);
      await openTab(tester, 'Home');
      await tapVisible(tester, find.text('Set a goal'));
      await tester.enterText(find.byKey(const Key('goal-name')), 'Laptop');
      await tester.enterText(find.byKey(const Key('goal-target')), '900000');
      await tapVisible(tester, find.text('Save goal'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('refreshes the pages when the app is opened again', (
    tester,
  ) async {
    var builds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          pages: [
            for (final label in ['One', 'Two'])
              (
                icon: Icons.circle_outlined,
                selectedIcon: Icons.circle,
                label: label,
                build: (_) => Builder(
                  builder: (_) {
                    builds++;
                    return Text('Page $label');
                  },
                ),
              ),
          ],
        ),
      ),
    );
    final before = builds;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(builds, before + 2);
  });
}
