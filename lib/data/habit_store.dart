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
    var habits = <Habit>[];
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        habits = (jsonDecode(raw) as List).map((e) => Habit.fromJson(e as Map<String, dynamic>)).toList();
      } on Object {
        // A corrupt save should not stop the app from opening.
        habits = [];
      }
    }
    return HabitStore._(prefs, habits);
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

  void save(Habit habit) {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index < 0) {
      _habits.add(habit);
    } else {
      _habits[index] = habit;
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
