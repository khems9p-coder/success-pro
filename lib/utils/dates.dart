/// "2026-12-10" style key for a day.
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Counts how many days in a row the student studied, ending today
/// (or yesterday, if they haven't studied yet today).
int streakFrom(Set<String> studiedDays, DateTime today) {
  var day = DateTime(today.year, today.month, today.day);
  if (!studiedDays.contains(dayKey(day))) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  var count = 0;
  while (studiedDays.contains(dayKey(day))) {
    count++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return count;
}
