import '../models/habit.dart';

/// Streak lengths that plant a flower in the garden.
const milestones = [3, 7, 14, 30, 60, 100, 200, 365];

String _two(int n) => n.toString().padLeft(2, '0');

/// Calendar day as `yyyy-mm-dd`. Sorting the strings sorts the dates.
String dateKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime parseKey(String key) {
  final parts = key.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

/// Steps by calendar days through the constructor, so a 23- or 25-hour
/// daylight-saving day can never skip or repeat a date.
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

/// True when the habit is planned for [day] and already existed then.
bool isScheduled(Habit habit, DateTime day) {
  return habit.weekdays.contains(day.weekday) && !dateOnly(day).isBefore(parseKey(habit.createdOn));
}

bool isDone(Habit habit, DateTime day) => habit.done.contains(dateKey(day));

/// Planned days in a row that were checked off, ending at [today].
/// Rest days don't count and don't break the streak, and today only
/// breaks it once the day is over.
int currentStreak(Habit habit, DateTime today) {
  final start = parseKey(habit.createdOn);
  var streak = 0;
  for (var day = dateOnly(today); !day.isBefore(start); day = addDays(day, -1)) {
    if (!isScheduled(habit, day)) continue;
    if (isDone(habit, day)) {
      streak++;
    } else if (day != dateOnly(today)) {
      break;
    }
  }
  return streak;
}

/// The longest streak the habit has ever had, counting one banked from
/// before a change of schedule.
int bestStreak(Habit habit, DateTime today) {
  var best = habit.banked;
  var run = 0;
  for (var day = parseKey(habit.createdOn); !day.isAfter(dateOnly(today)); day = addDays(day, 1)) {
    if (!isScheduled(habit, day)) continue;
    if (isDone(habit, day)) {
      run++;
      if (run > best) best = run;
    } else {
      run = 0;
    }
  }
  return best;
}

/// Milestones this habit has reached. Flowers are earned by the best streak,
/// so a missed day never digs one up.
List<int> flowersEarned(Habit habit, DateTime today) {
  final best = bestStreak(habit, today);
  return milestones.where((m) => m <= best).toList();
}

/// The next streak length that plants a flower, or null after the last one.
int? nextMilestone(int streak) {
  for (final m in milestones) {
    if (m > streak) return m;
  }
  return null;
}

/// A short line for the Today card, picked from where the streaks stand:
/// a flower one check-in away, a streak worth keeping, or a kind word after
/// a miss. Only looks at habits still open today.
String encouragement(List<Habit> habits, DateTime today) {
  final open = habits.where((h) => isScheduled(h, today) && !isDone(h, today)).toList();

  Habit? leader;
  var longest = 0;
  for (final habit in open) {
    final streak = currentStreak(habit, today);
    // Only a streak at its all-time best is about to plant a new flower.
    if (nextMilestone(streak) == streak + 1 && bestStreak(habit, today) == streak) {
      return 'One more for “${habit.name}” and a flower blooms.';
    }
    if (streak > longest) {
      longest = streak;
      leader = habit;
    }
  }
  if (leader != null && longest >= 2) {
    return '$longest days in a row on “${leader.name}”. Keep it going.';
  }
  if (open.any((h) => h.done.isNotEmpty && currentStreak(h, today) == 0)) {
    return 'A fresh start today. Everything you grew is still here.';
  }
  return 'Small steps. One tap at a time.';
}

/// How grown the habit's own plant is, 0 (seed) to 4 (in bloom).
int growthStage(Habit habit, DateTime today) {
  if (habit.done.isEmpty) return 0;
  final best = bestStreak(habit, today);
  if (best >= 14) return 4;
  if (best >= 7) return 3;
  if (best >= 3) return 2;
  return 1;
}

/// Share of the habits planned for [day] that are checked off, 0 to 1.
double dayProgress(List<Habit> habits, DateTime day) {
  final planned = habits.where((h) => isScheduled(h, day)).toList();
  if (planned.isEmpty) return 0;
  return planned.where((h) => isDone(h, day)).length / planned.length;
}
