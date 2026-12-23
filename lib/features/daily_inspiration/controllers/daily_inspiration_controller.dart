import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../core/constants/strings/daily_inspiration_strings.dart';
import '../../favorite/controllers/favorite_controller.dart';
import '../../favorite/data/favorite_api.dart';
import '../../home/controllers/home_controller.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/models/day_model.dart';
import '../data/daily_inspiration_api.dart';

/// One Daily Inspiration page (a calendar day).
class DailyInspirationItem {
  DailyInspirationItem({
    required this.date,
    required this.backgroundUrl,
    required this.quote,
    bool initialLiked = false,
  }) : isLiked = initialLiked.obs;

  factory DailyInspirationItem.fromDay(DayModel day) => DailyInspirationItem(
    date: day.date,
    backgroundUrl: day.backgroundUrl,
    quote: day.quote,
    initialLiked: day.isFavorite,
  );

  final DateTime date;
  final String backgroundUrl;
  final String quote;
  final RxBool isLiked;
}

/// Daily Inspiration pages (newest first) and their favorite state.
///
/// Route arguments: `closeLabel` (SKIP / CLOSE) and an optional `date`
/// (yyyy-MM-dd) to show a single day, e.g. when opened from Favorites.
class DailyInspirationController extends GetxController {
  DailyInspirationController({
    DailyInspirationApi? api,
    FavoriteApi? favoriteApi,
  }) : _api = api ?? DailyInspirationApi(Get.find<ApiServices>()),
       _favoriteApi = favoriteApi ?? FavoriteApi(Get.find<ApiServices>());

  final DailyInspirationApi _api;
  final FavoriteApi _favoriteApi;

  final PageController pageController = PageController();
  final RxInt currentIndex = 0.obs;
  final RxList<DailyInspirationItem> items = <DailyInspirationItem>[].obs;
  final RxBool isLoading = false.obs;

  late final String closeLabel;
  DateTime? _singleDay;

  /// Translated label of the bottom button (looked up at call time).
  String get closeText => closeLabel == 'CLOSE'
      ? DailyInspirationStrings.get('close')
      : DailyInspirationStrings.get('skip');

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    closeLabel = (args?['closeLabel'] as String?) ?? 'SKIP';
    final date = AppDate.parse(args?['date']);
    _singleDay = date;
    final initial = args?['day'];
    if (initial is DayModel) {
      items.assignAll([DailyInspirationItem.fromDay(initial)]);
    }
    _load(singleDay: date);
  }

  /// Pull-to-refresh: reloads the pages from the server.
  Future<void> refreshItems() => _load(singleDay: _singleDay, force: true);

  Future<void> _load({DateTime? singleDay, bool force = false}) async {
    if (singleDay != null && items.isNotEmpty && !force) return;
    isLoading.value = true;
    try {
      final days = await _api.fetchMonth(singleDay ?? AppDate.today());
      final pages = singleDay == null
          ? days
          : days.where((d) => AppDate.sameDay(d.date, singleDay)).toList();
      items.assignAll(pages.map(DailyInspirationItem.fromDay));
    } catch (_) {
      // Empty state is shown (or the previous pages stay on a refresh).
    } finally {
      isLoading.value = false;
    }
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  Future<void> toggleLike(int index) async {
    final item = items[index];
    final liked = !item.isLiked.value;
    item.isLiked.value = liked;
    try {
      await _favoriteApi.setFavorite(item.date, liked);
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().setFavoriteFlag(item.date, liked);
      }
      if (Get.isRegistered<MemoriesController>()) {
        Get.find<MemoriesController>().setFavoriteFlag(item.date, liked);
      }
      if (Get.isRegistered<FavoriteController>()) {
        Get.find<FavoriteController>().loadFavorites();
      }
    } catch (_) {
      item.isLiked.value = !liked;
    }
  }

  void skip() {
    Get.back();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
