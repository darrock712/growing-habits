import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growing_habits/data/habit_store.dart';
import 'package:growing_habits/main.dart';

void main() {
  testWidgets('a starter habit can be planted and checked off', (tester) async {
    final store = HabitStore.memory();
    await tester.pumpWidget(GrowingHabitsApp(store: store));

    expect(find.text('Plant your first habit'), findsOneWidget);

    await tester.tap(find.textContaining('Drink water'));
    await tester.pumpAndSettle();
    expect(store.habits.single.name, 'Drink water');
    expect(find.text('0 of 1 watered'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(store.habits.single.done, hasLength(1));
    expect(find.text('All watered!'), findsOneWidget);
  });

  testWidgets('the garden lists a plot for each habit', (tester) async {
    final store = HabitStore.memory();
    await tester.pumpWidget(GrowingHabitsApp(store: store));
    final starter = find.textContaining('Read 10 pages');
    await tester.ensureVisible(starter);
    await tester.pumpAndSettle();
    await tester.tap(starter);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Garden'));
    await tester.pumpAndSettle();
    expect(find.text('Your garden'), findsOneWidget);
    expect(find.textContaining('to your 3-day flower'), findsOneWidget);
  });
}
