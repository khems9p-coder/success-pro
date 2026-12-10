/// True for a real date written as YYYY-MM-DD.
bool isDayKey(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
  final parts = value.split('-').map(int.parse).toList();
  final date = DateTime(parts[0], parts[1], parts[2]);
  return date.month == parts[1] && date.day == parts[2];
}

/// "2026-12-10" -> "10 December 2026" (month name in the app language).
String prettyDate(String key, String Function(String) translate) {
  if (!isDayKey(key)) return key;
  final parts = key.split('-').map(int.parse).toList();
  return '${parts[2]} ${translate('m_${parts[1]}')} ${parts[0]}';
}
