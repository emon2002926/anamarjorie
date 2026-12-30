import '../../../core/services/api/services/api_services.dart';
import '../models/feature_card_model.dart';

class HomeApi {
  HomeApi(this._api);

  final ApiServices _api;

  static const _home = '/home';

  /// Today's inspiration.
  Future<FeatureCardModel> fetchFeatureCard({bool silent = true}) async {
    final res = await _api.get(_home, silent: silent, cache: true);
    final card = res.asMap?['feature_card'];
    return FeatureCardModel.fromJson(
      card is Map<String, dynamic> ? card : const {},
    );
  }
}
