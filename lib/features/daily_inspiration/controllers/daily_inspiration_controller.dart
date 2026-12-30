import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../favorite/controllers/favorite_controller.dart';
import '../../favorite/data/favorite_api.dart';
import '../../home/controllers/home_controller.dart';
import '../../memories/models/day_model.dart';
import '../data/daily_inspiration_api.dart';
import '../models/photo_mood.dart';

/// One Daily Inspiration page (a calendar day).
class DailyInspirationItem {
  DailyInspirationItem({
    required this.date,
    required this.quote,
    this.backgroundUrl = '',
    this.focus = Alignment.center,
    this.thumbnailUrl = '',
    bool initialLiked = false,
  }) : isLiked = initialLiked.obs;

  factory DailyInspirationItem.fromDay(DayModel day) => DailyInspirationItem(
    date: day.date,
    quote: day.quote,
    backgroundUrl: day.backgroundUrl,
    focus: day.backgroundFocus,
    thumbnailUrl: day.previewUrl ?? day.backgroundUrl,
    initialLiked: day.isFavorite,
  );

  final DateTime date;
  final String quote;
  final String backgroundUrl;

  /// Which part of the photo is shown.
  final Alignment focus;

  /// Small copy of the background.
  final String thumbnailUrl;
  final RxBool isLiked;
}

/// Daily Inspiration pages (newest first) and their favorite state.
///
/// The route argument is the day to show (a [DayModel]), today without one: its
/// quote is there at once, while the photos and the other days of that month are
/// loading.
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

  /// The last try to load the pages did not work.
  final RxBool loadFailed = false.obs;

  /// The colours of the photo that is on the screen.
  final Rx<PhotoMood> mood = PhotoMood.paper.obs;

  /// The day the page was opened with.
  DateTime _day = AppDate.today();

  @override
  void onInit() {
    super.onInit();
    final day = Get.arguments;
    if (day is DayModel) {
      _day = day.date;
      items.assignAll([DailyInspirationItem.fromDay(day)]);
    }
    refreshItems().then((_) {
      final index = items.indexWhere((i) => AppDate.sameDay(i.date, _day));
      if (index <= 0 || currentIndex.value > 0) return;
      currentIndex.value = index;
      // Once the pages of the other days are there.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (pageController.hasClients) pageController.jumpToPage(index);
      });
    });
  }

  /// Loads the pages from the server, also on pull-to-refresh.
  Future<void> refreshItems() async {
    isLoading.value = true;
    loadFailed.value = false;
    try {
      final days = await _api.fetchMonth(_day);
      if (currentIndex.value >= days.length) currentIndex.value = 0;
      items.assignAll(days.map(DailyInspirationItem.fromDay));
    } catch (_) {
      // The pages stay as they are; without any, the page says so.
      loadFailed.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void onPageChanged(int index) {
    currentIndex.value = index;
  }

  void showDay(int index) {
    if ((index - currentIndex.value).abs() == 1) {
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    } else {
      // Straight there, not past every day in between.
      pageController.jumpToPage(index);
    }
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
      if (Get.isRegistered<FavoriteController>()) {
        Get.find<FavoriteController>().loadFavorites();
      }
    } catch (_) {
      item.isLiked.value = !liked;
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
