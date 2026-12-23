import '../../../core/services/api/services/api_services.dart';
import '../../memories/models/day_model.dart';
import '../models/home_model.dart';

class HomeApi {
  HomeApi(this._api);

  final ApiServices _api;

  static const _home = '/home';
  static const _latest = '/entries?limit=7';

  /// Feature card and the latest memories (the server sends at most 4).
  Future<HomeModel> fetchHome({bool silent = true}) async {
    final res = await _api.get(_home, silent: silent, cache: true);
    return HomeModel.fromJson(res.asMap ?? const {});
  }

  /// The last 7 memories with their files: enough for every day of this week.
  Future<List<EntryModel>> fetchLatest() async {
    final res = await _api.get(_latest, silent: true, cache: true);
    return (res.asList ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(EntryModel.fromJson)
        .toList();
  }
}
