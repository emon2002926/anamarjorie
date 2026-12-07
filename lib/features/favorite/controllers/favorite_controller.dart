import 'package:get/get.dart';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../routes/app_routes.dart';
import '../../memories/models/day_model.dart';
import '../data/favorite_api.dart';

/// A favorited day shown in the Favorite tab.
class FavoriteQuoteItem {
  FavoriteQuoteItem({
    required this.day,
    bool initialFavorite = true,
  }) : isFavorite = initialFavorite.obs;

  final DayModel day;
  final RxBool isFavorite;

  String get backgroundUrl => day.backgroundUrl;
  String get fullQuote => day.quote;
  String get date => AppDate.long(day.date);

  /// First few words of the quote, for the small card.
  String get previewText {
    final words = day.quote.split(RegExp(r'\s+'));
    return words.length <= 7 ? day.quote : '${words.take(7).join(' ')}…';
  }
}

/// Favorite days (any day the user hearted in Daily Inspiration).
class FavoriteController extends GetxController {
  FavoriteController({FavoriteApi? api})
      : _api = api ?? FavoriteApi(Get.find<ApiServices>());

  final FavoriteApi _api;

  final RxList<FavoriteQuoteItem> favorites = <FavoriteQuoteItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool loadFailed = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    isLoading.value = true;
    loadFailed.value = false;
    try {
      final days = await _api.fetchFavorites();
      favorites.assignAll(days.map((d) => FavoriteQuoteItem(day: d)));
    } catch (_) {
      loadFailed.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Un-hearting keeps the card until the next refresh, so it can be undone.
  Future<void> toggleFavorite(int index) async {
    final item = favorites[index];
    final favorite = !item.isFavorite.value;
    item.isFavorite.value = favorite;
    try {
      await _api.setFavorite(item.day.date, favorite);
    } catch (_) {
      item.isFavorite.value = !favorite;
    }
  }

  void openFavoriteDetail(FavoriteQuoteItem item) {
    Get.toNamed(
      AppRoutes.dailyInspiration,
      arguments: {
        'closeLabel': 'CLOSE',
        'date': AppDate.iso(item.day.date),
        'day': item.day,
      },
    );
  }
}
