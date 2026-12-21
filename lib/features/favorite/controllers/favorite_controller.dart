import 'package:get/get.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../routes/app_routes.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/models/day_model.dart';
import '../data/favorite_api.dart';

/// A favorited day shown in the Favorite tab.
class FavoriteQuoteItem {
  FavoriteQuoteItem({required this.day, bool initialFavorite = true})
    : isFavorite = initialFavorite.obs;

  final DayModel day;
  final RxBool isFavorite;

  /// The memory the user saved that day, if any.
  EntryModel? get entry => day.entry;
  bool get hasMemory => entry != null;
  bool get hasPhoto => (entry?.coverUrl ?? '').isNotEmpty;

  /// Photo if the memory has one, otherwise the day's background.
  String get backgroundUrl =>
      hasPhoto ? entry!.thumbnailUrl : day.previewUrl ?? day.backgroundUrl;
  String get fullQuote => day.quote;
  String get date => AppDate.long(day.date);

  /// The memory's note when there is one, otherwise the day's quote.
  String get previewText {
    final note = entry?.note.trim() ?? '';
    final text = note.isNotEmpty ? note : day.quote;
    final words = text.split(RegExp(r'\s+'));
    return words.length <= 14 ? text : '${words.take(14).join(' ')}…';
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
    // Backgrounds differ per language, so reload when it changes.
    _languageWorker = ever<String>(
      Get.find<LanguageController>().code,
      (_) => loadFavorites(),
    );
  }

  Worker? _languageWorker;

  @override
  void onClose() {
    _languageWorker?.dispose();
    super.onClose();
  }

  int _loadRequest = 0;

  Future<void> loadFavorites() async {
    final request = ++_loadRequest;
    isLoading.value = true;
    loadFailed.value = false;
    try {
      final days = await _api.fetchFavorites();
      if (request != _loadRequest) return;
      favorites.assignAll(days.map((d) => FavoriteQuoteItem(day: d)));
    } catch (_) {
      if (request == _loadRequest) loadFailed.value = true;
    } finally {
      if (request == _loadRequest) isLoading.value = false;
    }
  }

  /// Un-hearting keeps the card until the next refresh, so it can be undone.
  Future<void> toggleFavorite(int index) async {
    final item = favorites[index];
    final favorite = !item.isFavorite.value;
    item.isFavorite.value = favorite;
    try {
      await _api.setFavorite(item.day.date, favorite);
      if (Get.isRegistered<MemoriesController>()) {
        Get.find<MemoriesController>().setFavoriteFlag(item.day.date, favorite);
      }
    } catch (_) {
      item.isFavorite.value = !favorite;
    }
  }

  void openFavoriteDetail(FavoriteQuoteItem item) {
    final entry = item.entry;
    if (entry != null && Get.isRegistered<MemoriesController>()) {
      Get.find<MemoriesController>().openMemoryDetail(entry: entry);
      return;
    }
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
