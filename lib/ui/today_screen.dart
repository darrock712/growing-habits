import 'package:flutter/material.dart';

import '../data/habit_store.dart';
import '../logic/streaks.dart';
import '../models/habit.dart';
import 'check_button.dart';
import 'habit_editor.dart';
import 'plant.dart';
import 'theme.dart';

const _weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _monthNames = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

/// Habits people most often start with. Shown while the list is empty.
const _starters = [
  ('💧', 'Drink water', DayPart.morning, HabitKind.build),
  ('📖', 'Read 10 pages', DayPart.evening, HabitKind.build),
  ('🏃', 'Move for 20 minutes', DayPart.anytime, HabitKind.build),
  ('😴', 'In bed by 11', DayPart.evening, HabitKind.build),
  ('📵', 'No phone in bed', DayPart.evening, HabitKind.quit),
];

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  /// A past day picked on the week strip, or null to follow today.
  DateTime? _picked;

  /// The day being shown. A picked day only holds while it is still part of
  /// this week, so an app left open overnight comes back to today.
  DateTime get _selected {
    final today = dateOnly(DateTime.now());
    final picked = _picked;
    if (picked == null || picked.isAfter(today) || picked.isBefore(addDays(today, 1 - today.weekday))) return today;
    return picked;
  }

  HabitStore get _store => widget.store;

  void _toggle(Habit habit) {
    final today = dateOnly(DateTime.now());
    final selected = _selected;
    final milestone = _store.toggle(habit.id, selected);
    if (milestone != null) {
      _celebrate(habit, milestone);
    } else if (selected == today && dayProgress(_store.habits, today) == 1) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Everything watered today. Lovely work 🌿'), behavior: SnackBarBehavior.floating));
    }
  }

  void _celebrate(Habit habit, int milestone) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: cream,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(28))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
              child: Flower(color: colorOf(habit), size: 120),
            ),
            const SizedBox(height: 18),
            const Text('A new flower bloomed!', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(
              '$milestone days in a row of “${habit.name}”. It’s planted in your garden for good.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: softInk, height: 1.35),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Keep growing'))],
      ),
    );
  }

  void _addStarter((String, String, DayPart, HabitKind) starter) {
    final (emoji, name, part, kind) = starter;
    _store.save(Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdOn: dateKey(DateTime.now()),
      name: name,
      emoji: emoji,
      part: part,
      kind: kind,
      color: _store.habits.length % habitColors.length,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final selected = _selected;
    final habits = _store.habits;
    final planned = habits.where((h) => isScheduled(h, selected)).toList();
    final doneCount = planned.where((h) => isDone(h, selected)).length;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening';
    final isToday = selected == today;
    // A day from before any habit was planted is not a rest day.
    final notYet = habits.every((h) => selected.isBefore(parseKey(h.createdOn)));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Text(
          isToday ? greeting : _weekdayNames[selected.weekday - 1],
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -0.5),
        ),
        Text(
          '${_weekdayNames[selected.weekday - 1]}, ${_monthNames[selected.month - 1]} ${selected.day}',
          style: const TextStyle(color: softInk, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),
        _WeekStrip(
          habits: habits,
          today: today,
          selected: selected,
          onSelect: (day) => setState(() => _picked = day == today ? null : day),
        ),
        const SizedBox(height: 18),
        if (habits.isEmpty)
          _EmptyState(onAdd: _addStarter)
        else ...[
          _ProgressCard(
            done: doneCount,
            total: planned.length,
            notYet: notYet,
            hint: isToday ? encouragement(habits, today) : 'You can still fill this day in.',
          ),
          if (planned.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Text(
                notYet ? 'Your habits were planted after this day,\nso there is nothing to fill in. 🌱' : 'Nothing planned for this day.\nRest counts too. 🌙',
                textAlign: TextAlign.center,
                style: const TextStyle(color: softInk, height: 1.4),
              ),
            ),
          for (final part in DayPart.values)
            if (planned.any((h) => h.part == part)) ...[
              Padding(
                padding: const EdgeInsets.only(top: 22, bottom: 10, left: 4),
                child: Text(partLabels[part]!, style: const TextStyle(fontWeight: FontWeight.w800, color: softInk)),
              ),
              for (final habit in planned.where((h) => h.part == part))
                _HabitCard(
                  // Keyed by day as well, so switching days swaps the card
                  // instead of playing the check-off burst on it.
                  key: ValueKey('${habit.id} ${dateKey(selected)}'),
                  habit: habit,
                  day: selected,
                  today: today,
                  onToggle: () => _toggle(habit),
                  onEdit: () => showHabitEditor(context, _store, habit: habit),
                ),
            ],
        ],
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.habits, required this.today, required this.selected, required this.onSelect});

  final List<Habit> habits;
  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final monday = addDays(today, 1 - today.weekday);

    // Each day takes a seventh of the row, so the strip fits any phone width
    // and the whole column is the tap target.
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(child: Builder(builder: (context) {
            final day = addDays(monday, i);
            final future = day.isAfter(today);
            final picked = day == selected;
            final progress = dayProgress(habits, day);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: future ? null : () => onSelect(day),
              child: Opacity(
                opacity: future ? 0.4 : 1,
                child: Column(
                  children: [
                    Text(letters[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: softInk)),
                    const SizedBox(height: 6),
                    SizedBox.square(
                      dimension: 40,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 4,
                            strokeCap: StrokeCap.round,
                            color: leaf,
                            backgroundColor: ink.withValues(alpha: 0.08),
                          ),
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: picked ? ink : Colors.transparent, shape: BoxShape.circle),
                            child: Text(
                              '${day.day}',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: picked ? Colors.white : ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          })),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.done, required this.total, required this.notYet, required this.hint});

  final int done;
  final int total;

  /// The line shown while there is still something to check off.
  final String hint;

  /// The day shown is from before any habit was planted.
  final bool notYet;

  @override
  Widget build(BuildContext context) {
    final all = total > 0 && done == total;
    final title = total == 0
        ? (notYet ? 'Not planted yet' : 'A rest day')
        : all
            ? 'All watered!'
            : '$done of $total watered';
    final subtitle = total == 0
        ? (notYet ? 'Your garden starts later this week.' : 'Nothing is planned.')
        : all
            ? 'Your garden is happy.'
            : hint;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(26)),
        gradient: LinearGradient(colors: [Color(0xFF6DBB8A), leafDeep], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(99)),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: total == 0 ? 0 : done / total),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 12,
                      color: sun,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Plant(stage: total == 0 ? 1 : (4 * done / total).floor(), color: sun, size: 84),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({super.key, required this.habit, required this.day, required this.today, required this.onToggle, required this.onEdit});

  final Habit habit;
  final DateTime day;
  final DateTime today;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final color = colorOf(habit);
    final done = isDone(habit, day);
    final streak = currentStreak(habit, today);
    final next = nextMilestone(streak);
    final detail = streak == 0
        ? (habit.goal.isNotEmpty ? habit.goal : habit.kind == HabitKind.quit ? 'Tap when you’ve stayed clear' : 'Tap to plant day one')
        : next == null
            ? '🔥 $streak days in a row'
            : '🔥 $streak in a row · ${next - streak} to a flower';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onLongPress: onEdit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          decoration: cardDecoration(tint: done ? Color.lerp(Colors.white, color, 0.16) : null),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.25), borderRadius: const BorderRadius.all(Radius.circular(16))),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: softInk,
                        color: done ? softInk : ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: softInk, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              IconButton(onPressed: onEdit, icon: const Icon(Icons.more_horiz_rounded, color: softInk), tooltip: 'Edit habit'),
              CheckButton(done: done, color: color, onTap: onToggle, label: 'Mark ${habit.name} done'),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final ValueChanged<(String, String, DayPart, HabitKind)> onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: cardDecoration(),
      child: Column(
        children: [
          const Plant(stage: 1, color: sun, size: 110),
          const SizedBox(height: 6),
          const Text('Plant your first habit', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text(
            'Each habit is a seed. Check it off and it grows.\nKeep a streak going and it flowers.',
            textAlign: TextAlign.center,
            style: TextStyle(color: softInk, height: 1.4),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final starter in _starters)
                ActionChip(
                  label: Text('${starter.$1}  ${starter.$2}'),
                  backgroundColor: cream,
                  shape: const StadiumBorder(),
                  side: BorderSide.none,
                  onPressed: () => onAdd(starter),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
