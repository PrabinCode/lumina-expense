import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumina_expense/core/widgets/animated_progress_bar.dart';
import 'package:lumina_expense/core/widgets/confetti_burst.dart';
import 'package:lumina_expense/core/widgets/new_item_reveal.dart';
import 'package:lumina_expense/core/widgets/rolling_ticker.dart';
import 'package:lumina_expense/core/widgets/sonner_toast.dart';

void main() {
  Widget app(Widget child) => MaterialApp(home: Scaffold(body: Center(child: child)));

  group('RollingTicker', () {
    Widget ticker(String text, double value) =>
        app(RollingTicker(text: text, value: value, style: const TextStyle(fontSize: 32)));

    String digitsOnScreen(WidgetTester tester) => tester
        .widgetList<Text>(find.descendant(of: find.byType(RollingTicker), matching: find.byType(Text)))
        .map((t) => t.data)
        .join();

    testWidgets('settles on the new amount when a digit is lost or gained', (tester) async {
      await tester.pumpWidget(ticker(r'$10,023.00', 10023));
      expect(digitsOnScreen(tester), r'$10,023.00');

      await tester.pumpWidget(ticker(r'$9,980.20', 9980.2));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(digitsOnScreen(tester), r'$9,980.20');

      await tester.pumpWidget(ticker(r'$10,830.20', 10830.2));
      await tester.pumpAndSettle();
      expect(digitsOnScreen(tester), r'$10,830.20');
    });

    testWidgets('new digits come from below when rising and from above when falling', (tester) async {
      double startOf(String digit) => tester
          .widget<FractionalTranslation>(
            find.ancestor(of: find.text(digit), matching: find.byType(FractionalTranslation)).first,
          )
          .translation
          .dy;

      await tester.pumpWidget(ticker(r'$5', 5));
      await tester.pumpWidget(ticker(r'$7', 7));
      await tester.pump(const Duration(milliseconds: 150));
      expect(startOf('7'), greaterThan(0));
      expect(startOf('5'), lessThan(0));
      await tester.pumpAndSettle();

      await tester.pumpWidget(ticker(r'$2', 2));
      await tester.pump(const Duration(milliseconds: 150));
      expect(startOf('2'), lessThan(0));
      expect(startOf('7'), greaterThan(0));
      await tester.pumpAndSettle();
    });

    testWidgets('hides the balance at once, even in the middle of a roll', (tester) async {
      await tester.pumpWidget(ticker(r'$100.00', 100));
      await tester.pumpWidget(ticker(r'$250.00', 250));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(ticker(r'$••••', 250));
      expect(digitsOnScreen(tester), r'$••••');
    });

    testWidgets('handles negative amounts, suffix currencies and changed decimals', (tester) async {
      await tester.pumpWidget(ticker('1,00,000 Rs.', 100000));
      await tester.pumpWidget(ticker('-99.50 Rs.', -99.5));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(digitsOnScreen(tester), '-99.50 Rs.');
    });

    testWidgets('reads out the whole amount', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(ticker(r'$1,250.00', 1250));
      expect(find.bySemanticsLabel(r'$1,250.00'), findsOneWidget);
      handle.dispose();
    });
  });

  group('AnimatedProgressBar', () {
    Widget bar(double value, {bool visible = true}) => app(
          TickerMode(
            enabled: visible,
            child: AnimatedProgressBar(value: value, color: Colors.green, backgroundColor: Colors.grey),
          ),
        );
    double shown(WidgetTester tester) =>
        tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value!;

    testWidgets('shows the first value as is, then glides', (tester) async {
      await tester.pumpWidget(bar(0.2));
      expect(shown(tester), 0.2);

      await tester.pumpWidget(bar(0.8));
      expect(shown(tester), closeTo(0.2, 0.001));
      await tester.pump(const Duration(milliseconds: 250));
      expect(shown(tester), inExclusiveRange(0.2, 0.8));
      await tester.pumpAndSettle();
      expect(shown(tester), closeTo(0.8, 0.0001));
    });

    testWidgets('waits while its tab is hidden, then plays', (tester) async {
      await tester.pumpWidget(bar(0.2));
      await tester.pumpWidget(bar(0.8, visible: false));
      await tester.pump(const Duration(seconds: 5));
      expect(shown(tester), closeTo(0.2, 0.001));

      await tester.pumpWidget(bar(0.8));
      await tester.pump(const Duration(milliseconds: 250));
      expect(shown(tester), inExclusiveRange(0.2, 0.8));
      await tester.pumpAndSettle();
      expect(shown(tester), closeTo(0.8, 0.0001));
    });

    testWidgets('waits while another route covers it', (tester) async {
      final value = ValueNotifier(0.2);
      late BuildContext page;
      await tester.pumpWidget(
        app(
          Builder(builder: (context) {
            page = context;
            return ValueListenableBuilder(
              valueListenable: value,
              builder: (_, v, _) =>
                  AnimatedProgressBar(value: v, color: Colors.green, backgroundColor: Colors.grey),
            );
          }),
        ),
      );
      showModalBottomSheet<void>(context: page, builder: (_) => const SizedBox(height: 100));
      await tester.pumpAndSettle();
      value.value = 0.9;
      await tester.pumpAndSettle();
      expect(shown(tester), closeTo(0.2, 0.001));

      Navigator.pop(page);
      await tester.pumpAndSettle();
      expect(shown(tester), closeTo(0.9, 0.0001));
      value.dispose();
    });
  });

  group('NewItemReveal', () {
    testWidgets('opens a new row and reports it once', (tester) async {
      var revealed = 0;
      Widget row({required bool isNew}) => app(
            NewItemReveal(
              isNew: isNew,
              onRevealed: () => revealed++,
              child: const SizedBox(height: 60, width: 200),
            ),
          );
      double height() => tester.getSize(find.byType(NewItemReveal)).height;

      await tester.pumpWidget(row(isNew: true));
      expect(height(), 0);
      await tester.pump(const Duration(milliseconds: 200));
      expect(height(), inExclusiveRange(0, 60));

      // The owner stops marking it as new; the animation still finishes.
      await tester.pumpWidget(row(isNew: false));
      await tester.pumpAndSettle();
      expect(height(), 60);
      expect(revealed, 1);
    });

    testWidgets('shows existing rows at full size straight away', (tester) async {
      await tester.pumpWidget(app(const NewItemReveal(isNew: false, child: SizedBox(height: 60, width: 200))));
      expect(tester.getSize(find.byType(NewItemReveal)).height, 60);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('Sonner', () {
    Future<void> host(WidgetTester tester) => tester.pumpWidget(
          MaterialApp(
            builder: (_, child) => SonnerToastHost(child: child!),
            home: const Scaffold(),
          ),
        );

    testWidgets('slides in, stays, then slides out and is gone', (tester) async {
      await host(tester);
      Sonner.success('Saved');
      await tester.pump();
      final start = tester.getTopLeft(find.text('Saved')).dy;
      await tester.pump(const Duration(milliseconds: 500));
      final resting = tester.getTopLeft(find.text('Saved')).dy;
      expect(start, lessThan(resting));

      await tester.pump(const Duration(milliseconds: 3600));
      await tester.pump(const Duration(milliseconds: 130));
      expect(tester.getTopLeft(find.text('Saved')).dy, lessThan(resting));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('keeps at most three when many arrive in the same instant', (tester) async {
      await host(tester);
      for (var i = 0; i < 5; i++) {
        Sonner.info('Toast $i');
      }
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Toast'), findsNWidgets(3));
      expect(find.text('Toast 4'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.textContaining('Toast'), findsNothing);
    });

    testWidgets('undo runs once and dismisses the toast', (tester) async {
      await host(tester);
      var undone = 0;
      Sonner.success('Deleted', onUndo: () => undone++);
      await tester.pumpAndSettle();
      await tester.tap(find.text('UNDO'));
      await tester.pump();
      await tester.tap(find.text('UNDO'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Deleted'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('can be swiped away', (tester) async {
      await host(tester);
      Sonner.success('Saved');
      await tester.pumpAndSettle();
      await tester.fling(find.text('Saved'), const Offset(0, -200), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    });
  });

  group('ConfettiBurst', () {
    Future<void> fire(WidgetTester tester, {required bool reduceMotion}) async {
      late BuildContext target;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          home: Center(
            child: Builder(builder: (context) {
              target = context;
              return const SizedBox(width: 100, height: 40);
            }),
          ),
        ),
      );
      ConfettiBurst.fireFrom(target, colors: const [Colors.green]);
      await tester.pump();
    }

    testWidgets('plays once and removes itself', (tester) async {
      await fire(tester, reduceMotion: false);
      expect(find.byType(ConfettiBurst), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(ConfettiBurst), findsNothing);
    });

    testWidgets('does nothing when animations are turned off', (tester) async {
      await fire(tester, reduceMotion: true);
      expect(find.byType(ConfettiBurst), findsNothing);
    });
  });
}
