import 'package:get/get.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../home/controllers/home_controller.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/data/note_drafts.dart';
import '../../memories/models/day_model.dart';
import '../../memories/models/diary_page.dart';
import '../../more/controllers/more_controller.dart';
import '../../../routes/app_routes.dart';
import '../data/favorite_api.dart';

/// A hearted memory of a child, or a hearted inspiration.
class FavoriteQuoteItem {
  FavoriteQuoteItem({required this.day, bool initialFavorite = true})
    : isFavorite = initialFavorite.obs;

  final DayModel day;
  final RxBool isFavorite;

  /// The memory the user saved that day, if any.
  EntryModel? get entry => day.entry;

  /// The page of the memory; null for an inspiration.
  DiaryPage? get page => switch (day.childId) {
    final id? => DiaryPage(id, day.date),
    null => null,
  };

  NoteDraft? get _draft => switch (page) {
    final page? => NoteDrafts.of(page),
    null => null,
  };

  /// Always the day's background, never the user's photos.
  String get backgroundUrl => day.previewUrl ?? day.backgroundUrl;

  /// The memory's note; a hearted day without a memory shows its quote.
  String get text => _draft?.note ?? entry?.note ?? day.quote;

  /// [text] is the day's quote, not something the user wrote.
  bool get isInspiration => entry == null && _draft == null;
}

/// What the user hearted: memories of every child, and inspirations.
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

  /// The heart of the inspiration of [date].
  bool isFavorite(DateTime date) => favorites.any(
    (f) =>
        f.page == null &&
        AppDate.sameDay(f.day.date, date) &&
        f.isFavorite.value,
  );

  /// Whose memory it is, for the card.
  String? childName(FavoriteQuoteItem item) =>
      Get.isRegistered<MoreController>()
      ? Get.find<MoreController>().user.value?.children
            .firstWhereOrNull((child) => child.id == item.day.childId)
            ?.name
      : null;

  /// Un-hearting keeps the card until the next refresh, so it can be undone.
  Future<void> toggleFavorite(int index) async {
    final item = favorites[index];
    final favorite = !item.isFavorite.value;
    item.isFavorite.value = favorite;
    try {
      final page = item.page;
      await _api.setFavorite(item.day.date, favorite, childId: page?.childId);
      if (page == null) {
        if (Get.isRegistered<HomeController>()) {
          Get.find<HomeController>().setFavoriteFlag(item.day.date, favorite);
        }
      } else if (Get.isRegistered<MemoriesController>()) {
        Get.find<MemoriesController>().setFavoriteFlag(
          page.childId,
          page.day,
          favorite,
        );
      }
    } catch (_) {
      item.isFavorite.value = !favorite;
    }
  }

  /// Opens the page of the memory, or the inspiration of that day.
  void openFavoriteDetail(FavoriteQuoteItem item) {
    final page = item.page;
    if (page == null) {
      Get.toNamed(AppRoutes.dailyInspiration, arguments: item.day);
      return;
    }
    Get.find<MemoriesController>().openMemoryDetail(
      entry: item.entry,
      date: page.day,
      childId: page.childId,
    );
  }
}
