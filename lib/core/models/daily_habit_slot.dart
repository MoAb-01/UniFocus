class DailyHabitSlot {
  final int weekday;
  final String dayKey;
  final String defaultAbbr;
  final double hours;
  final String displayHours;
  final bool isCompleted;
  final bool isToday;

  const DailyHabitSlot({
    required this.weekday,
    required this.dayKey,
    required this.defaultAbbr,
    required this.hours,
    required this.displayHours,
    required this.isCompleted,
    required this.isToday,
  });
}

