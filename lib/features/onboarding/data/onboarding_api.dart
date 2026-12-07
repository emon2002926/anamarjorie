import '../../../core/services/api/services/api_services.dart';
import '../models/region_model.dart';

class OnboardingApi {
  OnboardingApi(this._api);

  final ApiServices _api;

  static const _regions = '/regions';

  Future<List<RegionModel>> fetchRegions({bool silent = true}) async {
    final res = await _api.get(_regions, silent: silent);
    return (res.asList ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(RegionModel.fromJson)
        .toList();
  }
}
