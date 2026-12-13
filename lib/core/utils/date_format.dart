const _weekdays = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
const _months = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Hoy", "Mañana" o "vie 5 dic".
String formatDay(DateTime date, {DateTime? now}) {
  final diff = _dateOnly(date)
      .difference(_dateOnly(now ?? DateTime.now()))
      .inDays;
  if (diff == 0) return 'Hoy';
  if (diff == 1) return 'Mañana';
  return formatDate(date);
}

/// "vie 5 dic" o "vie 5 dic 2026".
String formatDate(DateTime date, {bool withYear = false}) {
  final text =
      '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';
  return withYear ? '$text ${date.year}' : text;
}

/// "17:45".
String formatTime(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';
