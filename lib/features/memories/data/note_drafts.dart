import '../../../core/util/app_date.dart';
import '../../../core/util/storage_service.dart';
import '../models/diary_page.dart';

/// Text typed on this phone that the server does not have yet.
class NoteDraft {
  const NoteDraft({required this.page, required this.note, required this.base});

  final DiaryPage page;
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

/// The drafts of the signed-in account, one per page.
///
/// A draft is written before anything is sent and removed only when the server
/// has the same text. So a lost connection, a closed app or an expired session
/// never loses words.
abstract final class NoteDrafts {
  static String get _prefix =>
      '${StorageService.keepPrefix}note:${StorageService.accountId}:';

  static String _key(DiaryPage page) => '$_prefix${page.key}';

  static NoteDraft? of(DiaryPage page) {
    final saved = StorageService.read<Map<dynamic, dynamic>>(_key(page));
    if (saved == null) return null;
    return NoteDraft(
      page: page,
      note: '${saved['note'] ?? ''}',
      base: '${saved['base'] ?? ''}',
    );
  }

  /// The text to show for [page]: what was typed on this phone last, or else
  /// the one that is [known].
  static String latest(DiaryPage page, String known) => of(page)?.note ?? known;

  static List<NoteDraft> all() => [
    for (final key in StorageService.keysWith(_prefix))
      if (DiaryPage.parse(key.substring(_prefix.length)) case final page?)
        ?of(page),
  ];

  static bool get isEmpty => StorageService.keysWith(_prefix).isEmpty;

  static void save(DiaryPage page, String note, {required String base}) =>
      StorageService.write(_key(page), {'note': note, 'base': base});

  static void remove(DiaryPage page) => StorageService.remove(_key(page));

  /// The child was removed, and its diary with it.
  static void removeChild(int childId) {
    for (final draft in all()) {
      if (draft.page.childId == childId) remove(draft.page);
    }
  }

  /// Drafts from before every child had its own diary have only a day. Like the
  /// memories on the server, they go to the first child.
  static void giveToFirstChild(int childId) {
    for (final key in StorageService.keysWith(_prefix)) {
      final day = AppDate.parse(key.substring(_prefix.length));
      final saved = StorageService.read<Map<dynamic, dynamic>>(key);
      if (day == null || saved == null) continue;
      final page = DiaryPage(childId, day);
      final note = '${saved['note'] ?? ''}';
      final newer = of(page);
      save(
        page,
        newer == null || newer.note == note ? note : '$note\n\n${newer.note}',
        base: newer?.base ?? '${saved['base'] ?? ''}',
      );
      StorageService.remove(key);
    }
  }

  static void clear() =>
      StorageService.keysWith(_prefix).toList().forEach(StorageService.remove);
}
