import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumina_expense/core/database/app_database.dart';
import 'package:lumina_expense/core/providers/database_provider.dart';
import 'package:lumina_expense/core/widgets/confetti_burst.dart';
import 'package:lumina_expense/core/widgets/sonner_toast.dart';
import 'package:lumina_expense/features/goals/data/goal_repository.dart';
import 'package:lumina_expense/features/goals/presentation/screens/goals_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

  Future<void> openGoals(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    final repository = GoalRepository(db);
    for (final (id, name, saved) in [('g1', 'New Laptop', 1050.0), ('g2', 'Trip', 100.0)]) {
      await repository.createGoal(
        GoalsCompanion.insert(id: id, name: name, targetAmount: 1200, currentAmount: drift.Value(saved)),
      );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          builder: (_, child) => SonnerToastHost(child: child!),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const GoalsScreen()),
              ),
              child: const Text('Open goals'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open goals'));
    await tester.pumpAndSettle();
  }

  /// Deposits into the goal shown on the card named [goal].
  Future<void> deposit(WidgetTester tester, String goal, String amount) async {
    final card = find.ancestor(of: find.text(goal), matching: find.byType(InkWell)).first;
    await tester.tap(find.descendant(of: card, matching: find.text('Deposit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, amount);
    await tester.tap(find.text('Confirm Deposit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }

  testWidgets('reaching a goal celebrates, then the goal leaves In Progress', (tester) async {
    await openGoals(tester);
    await deposit(tester, 'New Laptop', '150');

    // Bar still filling: card stays, no message yet.
    expect(find.text('New Laptop'), findsOneWidget);
    expect(find.textContaining('Goal reached'), findsNothing);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Goal reached: "New Laptop"'), findsOneWidget);
    expect(find.textContaining('Deposited to'), findsNothing);
    expect(find.byType(ConfettiBurst), findsOneWidget);
    expect(find.text('New Laptop'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pumpAndSettle();
    expect(find.byType(ConfettiBurst), findsNothing);
    expect(find.text('New Laptop'), findsNothing);
    expect(find.text('Trip'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('an ordinary deposit keeps the ordinary message', (tester) async {
    await openGoals(tester);
    await deposit(tester, 'New Laptop', '50');
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Deposited to "New Laptop"'), findsOneWidget);
    expect(find.textContaining('Goal reached'), findsNothing);
    expect(find.byType(ConfettiBurst), findsNothing);
    expect(find.text('New Laptop'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('leaving the screen mid-celebration is safe and still tells you', (tester) async {
    await openGoals(tester);
    await deposit(tester, 'New Laptop', '150');
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(GoalsScreen), findsNothing);
    expect(tester.takeException(), isNull);
    expect(find.text('Goal reached: "New Laptop"'), findsOneWidget);
    await finish(tester);
  });
}
