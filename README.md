# Growing Habits 🌱

A gentle habit tracker for New Year's resolutions that actually stick. Every habit is a seed: check it off and it grows, keep a streak going and it flowers.

Built with Flutter and Dart. Runs on Android, iOS and the web from one codebase.

[![ci](https://github.com/darrock712/growing-habits/actions/workflows/ci.yml/badge.svg)](https://github.com/darrock712/growing-habits/actions/workflows/ci.yml)

**Try it in your browser: https://darrock712.github.io/growing-habits/** (no sign-up; data stays in your browser)

**Android:** download the APK from [the latest release](https://github.com/darrock712/growing-habits/releases/latest) (built by CI from the tagged commit; allow installs from unknown sources).

<img src="docs/today.jpg" alt="Today screen after checking off a habit" width="300">

## What it does

- **Today.** Your habits for the day, grouped into morning, afternoon, evening and any time. One big tap checks a habit off, with a pop and a burst of petals. The card at the top tells you when a flower is one check-in away.
- **A week at a glance.** Seven rings across the top fill up as each day gets done. Tap a past day to fill in something you forgot.
- **Schedules.** Pick the days of the week a habit is for. Rest days never break a streak.
- **Build or quit.** Track a habit you want to start ("Read 10 pages") or one you want to stop ("No phone in bed").
- **A reason.** Each habit can carry the goal behind it ("Run a 5k by March"), shown right on the card.
- **The garden.** Every habit has a plant that grows from seed to sprout to bloom. Streaks of 3, 7, 14, 30, 60, 100, 200 and 365 days each plant a flower that stays for good.

## Why it's built this way

Most habit trackers punish a missed day by wiping out your progress, which is exactly when people quit. Here a missed day resets the current streak and nothing else. The plant keeps its size and every flower you earned stays in the garden.

The app is kept small on purpose: two screens, no account, no ads, no notifications to nag you. Everything is saved on the device.

## Running it

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get
flutter run -d chrome   # or an Android device/emulator
flutter test            # 27 unit and widget tests
```

Every push to `main` runs `flutter analyze`, the tests and a web build in GitHub Actions, then deploys the web build to GitHub Pages.

## How the code is laid out

```
lib/
  models/habit.dart        the Habit record and its JSON form
  logic/streaks.dart       streaks, milestones and plant growth, as plain functions
  data/habit_store.dart    holds the habits and saves them with shared_preferences
  ui/                      Today, Garden, the habit editor, the painted plant and flower
test/
  streaks_test.dart        unit tests for the streak and milestone rules
  app_test.dart            widget tests: plant a habit, check it off, visit the garden
```

Streak rules live in `logic/streaks.dart` with no Flutter imports, so they can be tested without a device.

## Ideas for later

- A gentle daily reminder at a time you choose
- Home-screen widget showing today's ring
- Export and import, so a new phone keeps the garden
