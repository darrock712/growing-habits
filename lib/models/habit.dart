/// When in the day a habit belongs. Drives the grouping on the Today screen.
enum DayPart { morning, afternoon, evening, anytime }

/// A habit to build ("read 10 pages") or one to quit ("no phone in bed").
/// A quit habit is checked off on every day the user stayed clear.
enum HabitKind { build, quit }

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdOn,
    this.color = 0,
    this.part = DayPart.anytime,
    this.weekdays = const {1, 2, 3, 4, 5, 6, 7},
    this.kind = HabitKind.build,
    this.goal = '',
    this.done = const {},
    this.banked = 0,
  });

  final String id;
  final String name;
  final String emoji;

  /// Index into the app's habit colours.
  final int color;
  final DayPart part;

  /// Days this habit is planned for. 1 = Monday … 7 = Sunday.
  final Set<int> weekdays;
  final HabitKind kind;

  /// The reason behind the habit, in the user's words. Optional.
  final String goal;

  /// Date keys (`yyyy-mm-dd`), see `dateKey` in logic/streaks.dart.
  final String createdOn;
  final Set<String> done;

  /// A best streak kept from before the schedule was last changed. Streaks
  /// are read from [done] against [weekdays], so without this a new schedule
  /// could shorten the best streak and dig up flowers already earned.
  final int banked;

  Habit copyWith({
    String? name,
    String? emoji,
    int? color,
    DayPart? part,
    Set<int>? weekdays,
    HabitKind? kind,
    String? goal,
    Set<String>? done,
    int? banked,
  }) {
    return Habit(
      id: id,
      createdOn: createdOn,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      color: color ?? this.color,
      part: part ?? this.part,
      weekdays: weekdays ?? this.weekdays,
      kind: kind ?? this.kind,
      goal: goal ?? this.goal,
      done: done ?? this.done,
      banked: banked ?? this.banked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'color': color,
        'part': part.name,
        'weekdays': weekdays.toList()..sort(),
        'kind': kind.name,
        'goal': goal,
        'createdOn': createdOn,
        'done': done.toList()..sort(),
        'banked': banked,
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    final weekdays = ((json['weekdays'] as List?) ?? const []).cast<int>().where((d) => d >= 1 && d <= 7).toSet();
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      color: json['color'] as int? ?? 0,
      part: DayPart.values.asNameMap()[json['part']] ?? DayPart.anytime,
      // A habit with no days would never show up anywhere, not even to be
      // edited, so a save without any falls back to every day.
      weekdays: weekdays.isEmpty ? const {1, 2, 3, 4, 5, 6, 7} : weekdays,
      kind: HabitKind.values.asNameMap()[json['kind']] ?? HabitKind.build,
      goal: json['goal'] as String? ?? '',
      createdOn: json['createdOn'] as String,
      done: ((json['done'] as List?) ?? const []).cast<String>().toSet(),
      banked: json['banked'] as int? ?? 0,
    );
  }
}
