/// Formatação de datas em pt-BR sem depender de `initializeDateFormatting`.
class BrDate {
  const BrDate._();

  static const _months = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];
  static const _weekdays = [
    'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom',
  ];

  /// "15 jul"
  static String dayMonth(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  /// "15 jul · 14:30"
  static String dayMonthTime(DateTime d) => '${dayMonth(d)} · ${hm(d)}';

  /// "Ter, 15 jul · 14:30"
  static String weekdayLong(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${dayMonth(d)} · ${hm(d)}';

  /// "14:30"
  static String hm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
