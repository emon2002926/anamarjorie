import 'dart:io';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../models/day_model.dart';
import '../models/diary_page.dart';

/// The diaries on the server. Every child has its own.
class MemoriesApi {
  MemoriesApi(this._api);

  final ApiServices _api;

  static const _days = '/days';
  static const _entries = '/entries';
  static const _media = '/media';

  /// Videos can be large; give uploads more time than normal requests.
  static const _uploadTimeout = Duration(minutes: 3);
  static const _videoTimeout = Duration(minutes: 10);

  Future<DayModel> fetchDay(DiaryPage page, {bool silent = false}) async {
    final res = await _api.get(_dayPath(page), silent: silent, cache: true);
    return DayModel.fromJson(res.asMap ?? const {}, isCopy: res.fromCache);
  }

  /// Memories saved in [month] (newest first).
  Future<List<EntryModel>> fetchMonth(
    int childId,
    DateTime month, {
    bool silent = true,
  }) async {
    final res = await _api.get(
      _monthPath(childId, month),
      silent: silent,
      cache: true,
    );
    return _entryList(res);
  }

  /// The last 7 memories: enough for every day of this week.
  Future<List<EntryModel>> fetchLatest(int childId) async {
    final res = await _api.get(
      '$_entries?limit=7&child=$childId',
      silent: true,
      cache: true,
    );
    return _entryList(res);
  }

  /// An empty [note] on a day without files removes the day. Shows no error
  /// itself: notes are sent in the background.
  Future<EntryModel> saveNote(DiaryPage page, String note) async {
    final res = await _api.put(
      '$_entries/${AppDate.iso(page.day)}?child=${page.childId}',
      body: {'note': note},
      silent: true,
    );
    return _changed(res);
  }

  /// [kind] is photo / video / audio; the last two have a [length]. Plan limits are enforced by the server,
  /// which answers 403 with a message (shown as a snackbar by ApiServices).
  Future<EntryModel> addMedia(
    DiaryPage page, {
    required String kind,
    required File file,
    Duration? length,
  }) async {
    final res = await _api.postFormData(
      '$_entries/${AppDate.iso(page.day)}/media?child=${page.childId}',
      fields: {
        'kind': kind,
        // Always there for these: it tells the server that this version of the
        // app knows how long they can be.
        if (kind != 'photo')
          'seconds': '${(length?.inMilliseconds ?? 0) / 1000}',
      },
      imageFile: file,
      imageFieldName: 'file',
      timeout: kind == 'video' ? _videoTimeout : _uploadTimeout,
    );
    return _changed(res);
  }

  Future<EntryModel> deleteMedia(int mediaId) async {
    final res = await _api.delete('$_media/$mediaId');
    return _changed(res);
  }

  String _dayPath(DiaryPage page) =>
      '$_days/${AppDate.iso(page.day)}?child=${page.childId}';

  String _monthPath(int childId, DateTime month) =>
      '$_entries?month=${AppDate.month(month)}&child=$childId';

  /// Reads the answer to a change, and puts it into the copies kept for use
  /// without a connection.
  EntryModel _changed(ApiResponse res) {
    final answer = res.asMap ?? const <String, dynamic>{};
    final entry = EntryModel.fromJson(answer);
    // What the files take is about now, not about this day.
    final json = {...answer}..remove('storage');
    final date = json['date'];
    final childId = entry.childId;
    if (date == null || childId == null) return entry;
    _api.updateCopy(
      _dayPath(DiaryPage(childId, entry.date)),
      (day) => day is Map<String, dynamic>
          ? {...day, 'entry': entry.isEmpty ? null : json}
          : day,
    );
    _api.updateCopy(_monthPath(childId, entry.date), (list) {
      if (list is! List) return list;
      return [
        if (!entry.isEmpty) json,
        for (final other in list.whereType<Map<String, dynamic>>())
          if (other['date'] != date) other,
      ]..sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
    });
    return entry;
  }

  List<EntryModel> _entryList(ApiResponse res) => (res.asList ?? const [])
      .whereType<Map<String, dynamic>>()
      .map(EntryModel.fromJson)
      .toList();
}
