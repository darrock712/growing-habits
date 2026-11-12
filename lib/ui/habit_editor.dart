import 'package:flutter/material.dart';

import '../data/habit_store.dart';
import '../logic/streaks.dart';
import '../models/habit.dart';
import 'theme.dart';

/// Opens the sheet for a new habit, or for editing [habit].
Future<void> showHabitEditor(BuildContext context, HabitStore store, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: cream,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (context) => _HabitEditor(store: store, habit: habit),
  );
}

class _HabitEditor extends StatefulWidget {
  const _HabitEditor({required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<_HabitEditor> createState() => _HabitEditorState();
}

class _HabitEditorState extends State<_HabitEditor> {
  late final _name = TextEditingController(text: widget.habit?.name ?? '');
  late final _goal = TextEditingController(text: widget.habit?.goal ?? '');
  late String _emoji = widget.habit?.emoji ?? habitEmojis.first;
  late int _color = widget.habit?.color ?? widget.store.habits.length % habitColors.length;
  late DayPart _part = widget.habit?.part ?? DayPart.anytime;
  late HabitKind _kind = widget.habit?.kind ?? HabitKind.build;
  late final Set<int> _weekdays = Set.of(widget.habit?.weekdays ?? const {1, 2, 3, 4, 5, 6, 7});

  @override
  void dispose() {
    _name.dispose();
    _goal.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty && _weekdays.isNotEmpty;

  void _save() {
    final existing = widget.habit;
    // A copy, so the saved habit never shares the set this sheet edits.
    final weekdays = Set.of(_weekdays);
    final habit = existing == null
        ? Habit(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            createdOn: dateKey(DateTime.now()),
            name: _name.text.trim(),
            emoji: _emoji,
            color: _color,
            part: _part,
            weekdays: weekdays,
            kind: _kind,
            goal: _goal.text.trim(),
          )
        : existing.copyWith(
            name: _name.text.trim(),
            emoji: _emoji,
            color: _color,
            part: _part,
            weekdays: weekdays,
            kind: _kind,
            goal: _goal.text.trim(),
          );
    widget.store.save(habit);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this habit?'),
        content: const Text('Its plant and flowers go with it. This can’t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.store.remove(widget.habit!.id);
      Navigator.pop(context);
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, color: softInk, fontSize: 13, letterSpacing: 0.4)),
      );

  @override
  Widget build(BuildContext context) {
    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final accent = habitColors[_color % habitColors.length];

    return Padding(
      padding: EdgeInsets.fromLTRB(22, 18, 22, 22 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.habit == null ? 'Plant a new habit' : 'Edit habit', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            TextField(
              controller: _name,
              autofocus: widget.habit == null,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: _kind == HabitKind.build ? 'Read 10 pages' : 'No phone in bed',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Padding(padding: const EdgeInsets.all(10), child: Text(_emoji, style: const TextStyle(fontSize: 24))),
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(18)), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            SegmentedButton<HabitKind>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: HabitKind.build, label: Text('🌱 Build a habit', maxLines: 1, overflow: TextOverflow.ellipsis)),
                ButtonSegment(value: HabitKind.quit, label: Text('🍂 Quit a habit', maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
              selected: {_kind},
              onSelectionChanged: (selection) => setState(() => _kind = selection.first),
            ),
            _label('ICON'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final emoji in habitEmojis)
                  GestureDetector(
                    onTap: () => setState(() => _emoji = emoji),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: emoji == _emoji ? accent.withValues(alpha: 0.3) : Colors.white,
                        borderRadius: const BorderRadius.all(Radius.circular(14)),
                        border: Border.all(color: emoji == _emoji ? accent : Colors.transparent, width: 2),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
              ],
            ),
            _label('FLOWER COLOUR'),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (var i = 0; i < habitColors.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _color = i),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: habitColors[i],
                        shape: BoxShape.circle,
                        border: Border.all(color: i == _color % habitColors.length ? ink : Colors.transparent, width: 3),
                      ),
                    ),
                  ),
              ],
            ),
            _label('WHEN'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final part in DayPart.values)
                  ChoiceChip(
                    label: Text(partLabels[part]!),
                    selected: part == _part,
                    onSelected: (_) => setState(() => _part = part),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            // Each day takes a seventh of the row, so seven circles fit even
            // on a 320 px wide phone.
            Row(
              children: [
                for (var day = 1; day <= 7; day++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() {
                        if (!_weekdays.remove(day)) _weekdays.add(day);
                      }),
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          constraints: const BoxConstraints(maxWidth: 40, maxHeight: 40),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: _weekdays.contains(day) ? leaf : Colors.white, shape: BoxShape.circle),
                          child: Text(
                            dayLetters[day - 1],
                            style: TextStyle(fontWeight: FontWeight.w800, color: _weekdays.contains(day) ? Colors.white : softInk),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            _label('WHY IT MATTERS (OPTIONAL)'),
            TextField(
              controller: _goal,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Run a 5k by March',
                filled: true,
                fillColor: Colors.white,
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(18)), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: _valid ? _save : null, child: Text(widget.habit == null ? 'Plant it' : 'Save')),
            ),
            if (widget.habit != null)
              Center(child: TextButton(onPressed: _delete, child: const Text('Remove habit', style: TextStyle(color: softInk)))),
          ],
        ),
      ),
    );
  }
}
