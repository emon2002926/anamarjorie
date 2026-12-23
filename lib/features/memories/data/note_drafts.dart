import '../../../core/util/app_date.dart';
import '../../../core/util/storage_service.dart';

/// Text typed on this phone that the server does not have yet.
class NoteDraft {
  const NoteDraft({required this.date, required this.note, required this.base});

  final DateTime date;
  final String note;

  /// The server's note when the user started changing it.
  final String base;

  /// What to save when the server just answered that it has [server]. That is
  /// [note], unless the day was also changed on another phone: then both texts
  /// stay.
  String mergedWith(String server) {
    final other = server.trim();
    final unchanged =
        other.isEmpty || other == base.trim() || other == note.trim();
    return unchanged ? note : '$other\n\n$note';
  }
}

/// The drafts of the signed-in account, one per day.
///
/// A draft is written before anything is sent and removed only when the server
/// has the same text. So a lost connection, a closed app or an expired session
/// never loses words.
abstract final class NoteDrafts {
  static String get _prefix =>
      '${StorageService.keepPrefix}note:${StorageService.accountId}:';

  static String _key(DateTime day) => '$_prefix${AppDate.iso(day)}';

  static NoteDraft? of(DateTime day) {
    final saved = StorageService.read<Map<dynamic, dynamic>>(_key(day));
    if (saved == null) return null;
    return NoteDraft(
      date: day,
      note: '${saved['note'] ?? ''}',
      base: '${saved['base'] ?? ''}',
    );
  }

  /// The text to show for [day]: what was typed on this phone last, or else
  /// the one that is [known].
  static String latest(DateTime day, String known) => of(day)?.note ?? known;

  static List<NoteDraft> all() => [
    for (final key in StorageService.keysWith(_prefix))
      if (AppDate.parse(key.substring(_prefix.length)) case final day?)
        ?of(day),
  ];

  static void save(DateTime day, String note, {required String base}) =>
      StorageService.write(_key(day), {'note': note, 'base': base});

  static void remove(DateTime day) => StorageService.remove(_key(day));

  static void clear() {
    for (final draft in all()) {
      remove(draft.date);
    }
  }
}
