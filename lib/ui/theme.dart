import 'package:flutter/material.dart';

import '../models/habit.dart';

const cream = Color(0xFFFFF8EE);
const ink = Color(0xFF2F3A34);
const softInk = Color(0xFF7C8780);
const leaf = Color(0xFF5BAA7A);
const leafDeep = Color(0xFF3E8A5D);
const soil = Color(0xFFB08968);
const sun = Color(0xFFF6B94B);

/// The colours a habit (and its flowers) can have.
const habitColors = [
  Color(0xFFF28FA5), // rose
  Color(0xFFF6B94B), // butter
  Color(0xFFF29D72), // peach
  Color(0xFF7DB7EA), // sky
  Color(0xFFB79CE8), // lavender
  Color(0xFF6CC5B0), // mint
];

Color colorOf(Habit habit) => habitColors[habit.color % habitColors.length];

const habitEmojis = ['💧', '📖', '🏃', '🧘', '🥗', '😴', '✍️', '🎸', '🧹', '💊', '🦷', '📵', '🚭', '💰', '🌞', '🤝'];

const partLabels = {
  DayPart.morning: '☀️  Morning',
  DayPart.afternoon: '🌤️  Afternoon',
  DayPart.evening: '🌙  Evening',
  DayPart.anytime: '✨  Any time',
};

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: leaf, surface: cream);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: cream,
    textTheme: Typography.blackMountainView.apply(bodyColor: ink, displayColor: ink),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: leaf.withValues(alpha: 0.22),
      height: 68,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: leaf,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
    ),
  );
}

/// The soft white card used across the app.
BoxDecoration cardDecoration({Color? tint}) {
  return BoxDecoration(
    color: tint ?? Colors.white,
    borderRadius: const BorderRadius.all(Radius.circular(24)),
    boxShadow: [BoxShadow(color: ink.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 6))],
  );
}
