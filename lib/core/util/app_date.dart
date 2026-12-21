import '../constants/strings/strings_base.dart';

/// Date helpers shared by features (no `intl` dependency).
abstract final class AppDate {
  static const _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _monthsEs = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  static bool get _es => StringsBase.code == 'es';

  static String _monthName(int month) =>
      (_es ? _monthsEs : _monthsEn)[month - 1];

  /// 2026-12-07 — the format the API uses for days.
  static String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  /// 2026-12 — the format the API uses for months.
  static String month(DateTime d) => '${d.year}-${_two(d.month)}';

  /// "7 December, 2026" / "7 de diciembre de 2026"
  static String long(DateTime d) => _es
      ? '${d.day} de ${_monthName(d.month)} de ${d.year}'
      : '${d.day} ${_monthName(d.month)}, ${d.year}';

  /// "December 2026" / "Diciembre 2026"
  static String monthTitle(DateTime d) {
    final name = _monthName(d.month);
    final shown = _es ? name[0].toUpperCase() + name.substring(1) : name;
    return '$shown ${d.year}';
  }

  /// Parses "2026-12-07" (or a full ISO timestamp); null when invalid.
  static DateTime? parse(Object? value) {
    if (value is! String || value.isEmpty) return null;
    final parsed = DateTime.tryParse(value);
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }

  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _two(int v) => v.toString().padLeft(2, '0');
}
