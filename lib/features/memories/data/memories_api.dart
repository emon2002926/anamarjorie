import 'dart:io';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../models/day_model.dart';

class MemoriesApi {
  MemoriesApi(this._api);

  final ApiServices _api;

  static const _today = '/today';
  static const _days = '/days';
  static const _entries = '/entries';
  static const _media = '/media';

  /// Videos can be large; give uploads more time than normal requests.
  static const _uploadTimeout = Duration(minutes: 3);

  Future<DayModel> fetchToday({bool silent = true}) async {
    final res = await _api.get(_today, silent: silent);
    return DayModel.fromJson(res.asMap ?? const {});
  }

  Future<DayModel> fetchDay(DateTime date, {bool silent = false}) async {
    final res = await _api.get('$_days/${AppDate.iso(date)}', silent: silent);
    return DayModel.fromJson(res.asMap ?? const {});
  }

  /// Memories saved in [month] (newest first).
  Future<List<EntryModel>> fetchMonth(
    DateTime month, {
    bool silent = true,
  }) async {
    final res = await _api.get(
      '$_entries?month=${AppDate.month(month)}',
      silent: silent,
    );
    return _entryList(res);
  }

  /// The most recent memories, across months.
  Future<List<EntryModel>> fetchRecent({
    int limit = 4,
    bool silent = true,
  }) async {
    final res = await _api.get('$_entries?limit=$limit', silent: silent);
    return _entryList(res);
  }

  Future<EntryModel> saveNote(DateTime date, String note) async {
    final res = await _api.put(
      '$_entries/${AppDate.iso(date)}',
      body: {'note': note},
    );
    return EntryModel.fromJson(res.asMap ?? const {});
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
    return EntryModel.fromJson(res.asMap ?? const {});
  }

  Future<EntryModel> deleteMedia(int mediaId) async {
    final res = await _api.delete('$_media/$mediaId');
    return EntryModel.fromJson(res.asMap ?? const {});
  }

  List<EntryModel> _entryList(ApiResponse res) => (res.asList ?? const [])
      .whereType<Map<String, dynamic>>()
      .map(EntryModel.fromJson)
      .toList();
}
