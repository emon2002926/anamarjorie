import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../memories/models/day_model.dart';

class DailyInspirationApi {
  DailyInspirationApi(this._api);

  final ApiServices _api;

  static const _inspirations = '/inspirations';

  /// Daily pages of [month] up to today, newest first.
  Future<List<DayModel>> fetchMonth(
    DateTime month, {
    bool silent = true,
  }) async {
    final res = await _api.get(
      '$_inspirations?month=${AppDate.month(month)}',
      silent: silent,
      cache: true,
    );
    return (res.asList ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(DayModel.fromJson)
        .toList();
  }
}
