/// Seconds read on each day, kept as 'yyyy-mm-dd' keys.
class ReadingLog {
  final Map<String, int> seconds;
  final int goalMinutes;
  const ReadingLog(this.seconds, this.goalMinutes);

  static String key(DateTime day) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

  int minutesOn(DateTime day) => (seconds[key(day)] ?? 0) ~/ 60;
  bool metOn(DateTime day) => (seconds[key(day)] ?? 0) >= goalMinutes * 60;

  /// Days in a row the goal was reached. Today only counts once it is met,
  /// and does not break the run before the day is over.
  int streak(DateTime now) {
    // Noon, so a clock change cannot skip or repeat a day.
    var day = DateTime(now.year, now.month, now.day, 12);
    if (!metOn(day)) day = day.subtract(const Duration(days: 1));
    var count = 0;
    while (metOn(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}
