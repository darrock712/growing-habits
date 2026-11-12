import 'package:flutter_test/flutter_test.dart';
import 'package:growing_habits/data/habit_store.dart';
import 'package:growing_habits/logic/streaks.dart';
import 'package:growing_habits/models/habit.dart';

/// A habit created on Monday 2 November 2026 with the given days checked off.
Habit habit({Set<int> weekdays = const {1, 2, 3, 4, 5, 6, 7}, List<int> doneDays = const []}) {
  return Habit(
    id: 'h',
    name: 'Read',
    emoji: '📖',
    createdOn: '2026-11-02',
    weekdays: weekdays,
    done: {for (final d in doneDays) dateKey(DateTime(2026, 11, d))},
  );
}

void main() {
  group('dateKey', () {
    test('pads month and day', () => expect(dateKey(DateTime(2026, 1, 5)), '2026-01-05'));
    test('round-trips through parseKey', () => expect(parseKey('2026-11-02'), DateTime(2026, 11, 2)));
  });

  group('currentStreak', () {
    test('counts checked days in a row up to today', () {
      expect(currentStreak(habit(doneDays: [2, 3, 4]), DateTime(2026, 11, 4)), 3);
    });

    test('today not done yet keeps the streak alive', () {
      expect(currentStreak(habit(doneDays: [2, 3]), DateTime(2026, 11, 4)), 2);
    });

    test('a missed day before today resets it', () {
      expect(currentStreak(habit(doneDays: [2, 4]), DateTime(2026, 11, 4)), 1);
    });

    test('rest days neither count nor break it', () {
      // Weekdays only: Friday 6th and Monday 9th are neighbours.
      final h = habit(weekdays: {1, 2, 3, 4, 5}, doneDays: [5, 6, 9]);
      expect(currentStreak(h, DateTime(2026, 11, 9)), 3);
    });

    test('is zero for a brand new habit', () {
      expect(currentStreak(habit(), DateTime(2026, 11, 2)), 0);
    });
  });

  group('flowers', () {
    test('best streak survives a later miss', () {
      final h = habit(doneDays: [2, 3, 4, 6]);
      expect(bestStreak(h, DateTime(2026, 11, 6)), 3);
      expect(flowersEarned(h, DateTime(2026, 11, 6)), [3]);
    });

    test('next milestone steps up the ladder', () {
      expect(nextMilestone(0), 3);
      expect(nextMilestone(3), 7);
      expect(nextMilestone(365), isNull);
    });

    test('the plant grows with the best streak', () {
      expect(growthStage(habit(), DateTime(2026, 11, 2)), 0);
      expect(growthStage(habit(doneDays: [2]), DateTime(2026, 11, 2)), 1);
      expect(growthStage(habit(doneDays: [2, 3, 4]), DateTime(2026, 11, 4)), 2);
      expect(growthStage(habit(doneDays: [2, 3, 4, 5, 6, 7, 8]), DateTime(2026, 11, 8)), 3);
    });
  });

  group('HabitStore', () {
    test('toggle checks a day on and off', () {
      final store = HabitStore.memory([habit()]);
      store.toggle('h', DateTime(2026, 11, 2), today: DateTime(2026, 11, 2));
      expect(isDone(store.habits.single, DateTime(2026, 11, 2)), isTrue);
      store.toggle('h', DateTime(2026, 11, 2), today: DateTime(2026, 11, 2));
      expect(isDone(store.habits.single, DateTime(2026, 11, 2)), isFalse);
    });

    test('toggle reports the milestone only when a new flower is earned', () {
      final store = HabitStore.memory([habit(doneDays: [2, 3])]);
      final today = DateTime(2026, 11, 4);
      expect(store.toggle('h', today, today: today), 3);
      expect(store.toggle('h', today, today: today), isNull, reason: 'unchecking earns nothing');
    });

    test('habits survive a trip through JSON', () {
      final original = habit(weekdays: {1, 3, 5}, doneDays: [2, 4]).copyWith(goal: 'Finish a book a month', kind: HabitKind.quit);
      final copy = Habit.fromJson(original.toJson());
      expect(copy.weekdays, original.weekdays);
      expect(copy.done, original.done);
      expect(copy.goal, original.goal);
      expect(copy.kind, HabitKind.quit);
    });

    test('dayProgress is the share of planned habits done', () {
      final a = habit(doneDays: [2]);
      const b = Habit(id: 'b', name: 'Walk', emoji: '🏃', createdOn: '2026-11-02');
      expect(dayProgress([a, b], DateTime(2026, 11, 2)), 0.5);
    });
  });
}
