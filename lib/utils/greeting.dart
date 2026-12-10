/// Picks "Good Morning / Afternoon / Evening" from the hour (0–23).
String greetingKey(int hour) {
  if (hour < 12) return 'greet_morning';
  if (hour < 17) return 'greet_afternoon';
  return 'greet_evening';
}
