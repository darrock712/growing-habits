import 'package:flutter/material.dart';

import '../data/habit_store.dart';
import '../logic/streaks.dart';
import '../models/habit.dart';
import 'plant.dart';
import 'theme.dart';

const _stageNames = ['Seed', 'Sprout', 'Growing', 'Budding', 'In bloom'];

/// Every habit has a plot: its plant, how far it is from the next flower,
/// and the flowers it has earned so far.
class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final habits = store.habits;
    final flowerCount = habits.fold<int>(0, (sum, h) => sum + flowersEarned(h, today).length);
    final longest = habits.fold<int>(0, (best, h) {
      final streak = bestStreak(h, today);
      return streak > best ? streak : best;
    });

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        const Text('Your garden', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
        Text(
          habits.isEmpty
              ? 'Plant a habit on the Today tab to start it.'
              : '$flowerCount ${flowerCount == 1 ? 'flower' : 'flowers'} · longest streak $longest ${longest == 1 ? 'day' : 'days'}',
          style: const TextStyle(color: softInk, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),
        for (final habit in habits) _Plot(habit: habit, today: today),
        if (habits.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Flowers bloom at 3, 7, 14, 30, 60, 100, 200 and 365 days in a row.\nA missed day never takes one away.',
              textAlign: TextAlign.center,
              style: TextStyle(color: softInk, fontSize: 13, height: 1.4),
            ),
          ),
      ],
    );
  }
}

class _Plot extends StatelessWidget {
  const _Plot({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final color = colorOf(habit);
    final streak = currentStreak(habit, today);
    final next = nextMilestone(streak);
    final earned = flowersEarned(habit, today);
    final stage = growthStage(habit, today);
    final previous = milestones.lastWhere((m) => m <= streak, orElse: () => 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: const BorderRadius.all(Radius.circular(20))),
            child: Plant(stage: stage, color: color, size: 92),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${habit.emoji}  ${habit.name}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  '${_stageNames[stage]} · ${habit.done.length} ${habit.done.length == 1 ? 'day' : 'days'} done',
                  style: const TextStyle(color: softInk, fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                if (next != null) ...[
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(99)),
                    child: LinearProgressIndicator(
                      value: (streak - previous) / (next - previous),
                      minHeight: 10,
                      color: color,
                      backgroundColor: ink.withValues(alpha: 0.07),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${next - streak} more ${next - streak == 1 ? 'day' : 'days'} to your $next-day flower',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ] else
                  const Text('Every flower earned. A whole year!', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                if (earned.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final milestone in earned)
                        Column(
                          children: [
                            Flower(color: color, size: 30),
                            Text('$milestone', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: softInk)),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
