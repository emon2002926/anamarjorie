import '../../../core/services/api/services/api_services.dart';
import '../../memories/models/day_model.dart';
import '../models/feature_card_model.dart';

class HomeApi {
  HomeApi(this._api);

  final ApiServices _api;

  static const _home = '/home';
  static const _latest = '/entries?limit=7';

  /// Today's inspiration. The answer also has the latest memories, which app
  /// versions before "My Children" showed on Home.
  Future<FeatureCardModel> fetchFeatureCard({bool silent = true}) async {
    final res = await _api.get(_home, silent: silent, cache: true);
    final card = res.asMap?['feature_card'];
    return FeatureCardModel.fromJson(
      card is Map<String, dynamic> ? card : const {},
    );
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
