import 'dates.dart';

/// Minutes studied on each of the last 7 days, oldest first (today last).
List<int> lastSevenDays(Map<String, int> minutesByDay, DateTime today) {
  return [
    for (var i = 6; i >= 0; i--)
      minutesByDay[dayKey(DateTime(today.year, today.month, today.day - i))] ?? 0,
  ];
}

/// Weekday numbers (1 = Monday ... 7 = Sunday) for the same 7 days.
List<int> lastSevenWeekdays(DateTime today) {
  return [
    for (var i = 6; i >= 0; i--)
      DateTime(today.year, today.month, today.day - i).weekday,
  ];
}

/// Averages scores (0 to 1) per subject.
Map<String, double> averageBySubject(Iterable<MapEntry<String, double>> scores) {
  final sums = <String, double>{};
  final counts = <String, int>{};
  for (final entry in scores) {
    sums[entry.key] = (sums[entry.key] ?? 0) + entry.value;
    counts[entry.key] = (counts[entry.key] ?? 0) + 1;
  }
  return {for (final key in sums.keys) key: sums[key]! / counts[key]!};
}

double average(Iterable<double> values) {
  var total = 0.0;
  var count = 0;
  for (final value in values) {
    total += value;
    count++;
  }
  return count == 0 ? 0 : total / count;
}

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// 130 -> "2 h 10 min"
String formatStudyTime(int minutes, String hourLabel, String minuteLabel) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest $minuteLabel';
  if (rest == 0) return '$hours $hourLabel';
  return '$hours $hourLabel $rest $minuteLabel';
}
