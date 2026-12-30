import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../memories/models/day_model.dart';

class FavoriteApi {
  FavoriteApi(this._api);

  final ApiServices _api;

  static const _favorites = '/favorites';

  Future<List<DayModel>> fetchFavorites({bool silent = true}) async {
    final res = await _api.get(_favorites, silent: silent, cache: true);
    return (res.asList ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(DayModel.fromJson)
        .toList();
  }

  /// The heart on the memory of a child, or without [childId] on the day's
  /// inspiration.
  Future<void> setFavorite(DateTime date, bool favorite, {int? childId}) {
    final whose = '?child=${childId ?? ''}';
    return favorite
        ? _api.post('$_favorites$whose', body: {'date': AppDate.iso(date)})
        : _api.delete('$_favorites/${AppDate.iso(date)}$whose');
  }
}
