import 'dart:io';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../models/day_model.dart';

class MemoriesApi {
  MemoriesApi(this._api);

  final ApiServices _api;

  static const _days = '/days';
  static const _entries = '/entries';
  static const _media = '/media';

  /// Videos can be large; give uploads more time than normal requests.
  static const _uploadTimeout = Duration(minutes: 3);

  Future<DayModel> fetchDay(DateTime date, {bool silent = false}) async {
    final res = await _api.get(_dayPath(date), silent: silent, cache: true);
    return DayModel.fromJson(res.asMap ?? const {}, isCopy: res.fromCache);
  }

  /// Memories saved in [month] (newest first).
  Future<List<EntryModel>> fetchMonth(
    DateTime month, {
    bool silent = true,
  }) async {
    final res = await _api.get(_monthPath(month), silent: silent, cache: true);
    return _entryList(res);
  }

  /// An empty [note] on a day without files removes the day. Shows no error
  /// itself: notes are sent in the background.
  Future<EntryModel> saveNote(DateTime date, String note) async {
    final res = await _api.put(
      '$_entries/${AppDate.iso(date)}',
      body: {'note': note},
      silent: true,
    );
    return _changed(res);
  }

  /// [kind] is photo / video / audio. Plan limits are enforced by the server,
  /// which answers 403 with a message (shown as a snackbar by ApiServices).
  Future<EntryModel> addMedia(
    DateTime date, {
    required String kind,
    required File file,
  }) async {
    final res = await _api.postFormData(
      '$_entries/${AppDate.iso(date)}/media',
      fields: {'kind': kind},
      imageFile: file,
      imageFieldName: 'file',
      timeout: _uploadTimeout,
    );
    return _changed(res);
  }

  Future<EntryModel> deleteMedia(int mediaId) async {
    final res = await _api.delete('$_media/$mediaId');
    return _changed(res);
  }

  String _dayPath(DateTime date) => '$_days/${AppDate.iso(date)}';

  String _monthPath(DateTime month) =>
      '$_entries?month=${AppDate.month(month)}';

  /// Reads the answer to a change, and puts it into the copies kept for use
  /// without a connection.
  EntryModel _changed(ApiResponse res) {
    final json = res.asMap ?? const <String, dynamic>{};
    final entry = EntryModel.fromJson(json);
    final date = json['date'];
    if (date == null) return entry;
    _api.updateCopy(
      _dayPath(entry.date),
      (day) => day is Map<String, dynamic>
          ? {...day, 'entry': entry.isEmpty ? null : json}
          : day,
    );
    _api.updateCopy(_monthPath(entry.date), (list) {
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
