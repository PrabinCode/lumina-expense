import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumina_expense/core/database/app_database.dart';
import 'package:lumina_expense/core/providers/database_provider.dart';
import 'package:lumina_expense/core/widgets/new_item_reveal.dart';
import 'package:lumina_expense/features/transactions/data/transaction_repository.dart';
import 'package:lumina_expense/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'is_onboarded': true});
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db)]);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const LuminaExpenseApp()),
    );
    await tester.pump();
    await tester.pumpAndSettle();
  }

  Future<void> addExpense(String id, String title) async {
    final account = (await db.select(db.accounts).get()).first;
    await container.read(transactionRepositoryProvider).createTransaction(
          TransactionsCompanion.insert(id: id, title: title, amount: 42.8, type: 'expense', accountId: account.id),
        );
  }

  Future<void> closeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  /// Lets the database stream deliver, without letting animations play out.
  Future<void> deliver(WidgetTester tester, String title) async {
    for (var i = 0; i < 40 && find.text(title, skipOffstage: false).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
  }

  double rowHeight(WidgetTester tester, String title) => tester
      .getSize(
        // A row that is still closed has no height, so the finder calls it offstage.
        find.ancestor(
          of: find.text(title, skipOffstage: false),
          matching: find.byType(NewItemReveal, skipOffstage: false),
        ),
      )
      .height;

  testWidgets('a saved transaction opens up in the recent list', (tester) async {
    await openApp(tester);
    await addExpense('t1', 'Groceries');
    await deliver(tester, 'Groceries');
    final early = rowHeight(tester, 'Groceries');
    await tester.pumpAndSettle();
    final full = rowHeight(tester, 'Groceries');
    expect(early, lessThan(full));
    expect(full, greaterThan(40));

    // A second one pushes the first down without replaying it.
    await addExpense('t2', 'Coffee');
    await deliver(tester, 'Coffee');
    expect(rowHeight(tester, 'Coffee'), lessThan(full));
    expect(rowHeight(tester, 'Groceries'), full);
    await tester.pumpAndSettle();
    expect(rowHeight(tester, 'Coffee'), full);
    await closeApp(tester);
  });

  testWidgets('switching tabs fades in with one light haptic', (tester) async {
    await openApp(tester);
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    int selected() => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

    final budgets = find.descendant(of: find.byType(NavigationBar), matching: find.text('Budgets'));
    await tester.tap(budgets);
    await tester.pumpAndSettle();
    expect(selected(), 2);
    expect(haptics, ['HapticFeedbackType.selectionClick']);

    // Tapping the current tab again does nothing.
    await tester.tap(budgets);
    await tester.pumpAndSettle();
    expect(haptics, hasLength(1));

    // A row added while Home is hidden still opens when you go back.
    await addExpense('t1', 'Groceries');
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')));
    await tester.pump();
    await deliver(tester, 'Groceries');
    final early = rowHeight(tester, 'Groceries');
    await tester.pumpAndSettle();
    expect(early, lessThan(rowHeight(tester, 'Groceries')));
    await closeApp(tester);
  });
}
