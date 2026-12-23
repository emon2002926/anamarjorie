import 'package:get/get.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../home/controllers/home_controller.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/data/note_drafts.dart';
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

  /// Always the day's background, never the user's photos.
  String get backgroundUrl => day.previewUrl ?? day.backgroundUrl;

  /// The memory's note; a hearted day without a memory shows its quote.
  String get text => NoteDrafts.latest(day.date, entry?.note ?? day.quote);

  /// [text] is the day's quote, not something the user wrote.
  bool get isInspiration => entry == null && NoteDrafts.of(day.date) == null;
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
    // A saved memory changes the note on its card.
    if (Get.isRegistered<MemoriesController>()) {
      _memoriesWorker = ever<int>(
        Get.find<MemoriesController>().savedCount,
        (_) => loadFavorites(),
      );
    }
  }

  Worker? _languageWorker;
  Worker? _memoriesWorker;

  @override
  void onClose() {
    _languageWorker?.dispose();
    _memoriesWorker?.dispose();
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

  bool isFavorite(DateTime date) => favorites.any(
    (f) => AppDate.sameDay(f.day.date, date) && f.isFavorite.value,
  );

  /// Un-hearting keeps the card until the next refresh, so it can be undone.
  Future<void> toggleFavorite(int index) async {
    final item = favorites[index];
    final favorite = !item.isFavorite.value;
    item.isFavorite.value = favorite;
    try {
      await _api.setFavorite(item.day.date, favorite);
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().setFavoriteFlag(item.day.date, favorite);
      }
      if (Get.isRegistered<MemoriesController>()) {
        Get.find<MemoriesController>().setFavoriteFlag(item.day.date, favorite);
      }
    } catch (_) {
      item.isFavorite.value = !favorite;
    }
  }

  /// Opens the day's memory page, like the cards on Home and Memories. A day
  /// without a memory opens empty, ready to write.
  void openFavoriteDetail(FavoriteQuoteItem item) {
    Get.find<MemoriesController>().openMemoryDetail(
      entry: item.entry,
      date: item.day.date,
    );
  }
}
