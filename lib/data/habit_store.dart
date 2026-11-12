import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/streaks.dart';
import '../models/habit.dart';

/// Holds the habits and saves them on the device after every change.
class HabitStore extends ChangeNotifier {
  HabitStore._(this._prefs, this._habits);

  /// A store that never touches the disk. Used by tests.
  HabitStore.memory([List<Habit> habits = const []])
      : _prefs = null,
        _habits = List.of(habits);

  static const _key = 'habits_v1';

  final SharedPreferences? _prefs;
  final List<Habit> _habits;

  static Future<HabitStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    return HabitStore._(prefs, raw == null ? [] : decodeHabits(raw));
  }

  /// Reads a saved list. A corrupt save should not stop the app from
  /// opening, and one bad entry should not cost the rest of the garden.
  @visibleForTesting
  static List<Habit> decodeHabits(String raw) {
    final habits = <Habit>[];
    try {
      for (final entry in jsonDecode(raw) as List) {
        try {
          habits.add(Habit.fromJson(entry as Map<String, dynamic>));
        } on Object {
          // Skip the entry that can't be read and keep the others.
        }
      }
    } on Object {
      // Not a list of habits at all: start with whatever was read.
    }
    return habits;
  }

  List<Habit> get habits => List.unmodifiable(_habits);

  /// Checks [day] on or off for a habit. Returns the milestone when this
  /// check-in plants a new flower, otherwise null.
  int? toggle(String id, DateTime day, {DateTime? today}) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index < 0) return null;
    final now = today ?? DateTime.now();
    final habit = _habits[index];
    final before = flowersEarned(habit, now).length;

    final done = Set.of(habit.done);
    final key = dateKey(day);
    if (!done.remove(key)) done.add(key);
    final updated = habit.copyWith(done: done);
    _habits[index] = updated;
    _changed();

    final after = flowersEarned(updated, now);
    return after.length > before ? after.last : null;
  }

  /// Adds a habit or replaces the one with the same id. When an edit changes
  /// the planned days, the best streak so far is banked first, so the new
  /// schedule can never dig up a flower or shrink the plant.
  void save(Habit habit, {DateTime? today}) {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index < 0) {
      _habits.add(habit);
    } else {
      final old = _habits[index];
      final sameDays = old.weekdays.length == habit.weekdays.length && old.weekdays.containsAll(habit.weekdays);
      _habits[index] = sameDays ? habit : habit.copyWith(banked: bestStreak(old, today ?? DateTime.now()));
    }
    _changed();
  }

  void remove(String id) {
    _habits.removeWhere((h) => h.id == id);
    _changed();
  }

  void _changed() {
    notifyListeners();
    _prefs?.setString(_key, jsonEncode(_habits.map((h) => h.toJson()).toList()));
  }
}
