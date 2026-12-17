/// Date helpers shared by features (no `intl` dependency).
abstract final class AppDate {
  static const _months = [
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

  /// 2026-12-07 — the format the API uses for days.
  static String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

  /// 2026-12 — the format the API uses for months.
  static String month(DateTime d) => '${d.year}-${_two(d.month)}';

  /// "7 December, 2026"
  static String long(DateTime d) =>
      '${d.day} ${_months[d.month - 1]}, ${d.year}';

  /// "December 2026"
  static String monthTitle(DateTime d) => '${_months[d.month - 1]} ${d.year}';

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
