import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../routes/app_routes.dart';
import '../../auth/models/plan_model.dart';
import '../../auth/models/user_model.dart';
import '../../children/controllers/child_controller.dart';
import '../../favorite/controllers/favorite_controller.dart';
import '../../favorite/data/favorite_api.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/models/day_model.dart';
import '../../more/controllers/more_controller.dart';
import '../../more/data/more_api.dart';
import '../data/home_api.dart';
import '../models/feature_card_model.dart';

/// Home: greeting, today's inspiration, and the children and plan of the account
/// in [MoreController].
class HomeController extends GetxController {
  HomeController({HomeApi? homeApi, MoreApi? moreApi, FavoriteApi? favoriteApi})
    : _homeApi = homeApi ?? HomeApi(Get.find<ApiServices>()),
      _favoriteApi = favoriteApi ?? FavoriteApi(Get.find<ApiServices>()),
      _moreApi = moreApi ?? MoreApi(Get.find<ApiServices>());

  final HomeApi _homeApi;
  final MoreApi _moreApi;
  final FavoriteApi _favoriteApi;

  final RxString userName = ''.obs;
  final Rxn<FeatureCardModel> featureCard = Rxn<FeatureCardModel>();

  /// Heart of today's inspiration: any day can be a favorite.
  final RxBool todayFavorite = false.obs;
  final homeFailed = false.obs;
  final userFailed = false.obs;
  final RxBool isLoading = false.obs;

  Worker? _languageWorker;
  Worker? _favoritesWorker;
  Worker? _nameWorker;
  AppLifecycleListener? _lifecycle;

  /// The day Home was loaded for.
  DateTime _shownDay = AppDate.today();

  /// The day of the inspiration, as the server sees it.
  DateTime get today => featureCard.value?.date ?? AppDate.today();

  @override
  void onInit() {
    super.onInit();
    refreshHome();
    // The texts and backgrounds differ per language, so reload when it changes.
    _languageWorker = ever<String>(
      Get.find<LanguageController>().code,
      (_) => loadHome(),
    );
    if (Get.isRegistered<FavoriteController>()) {
      final favorites = Get.find<FavoriteController>();
      _favoritesWorker = ever(
        favorites.favorites,
        (_) => todayFavorite.value = favorites.isFavorite(AppDate.today()),
      );
    }
    if (Get.isRegistered<MoreController>()) {
      // A name changed in Profile is greeted right away.
      _nameWorker = ever<String>(
        Get.find<MoreController>().userName,
        (name) => userName.value = name,
      );
    }
    // Left open overnight: the quote is of a new day.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (AppDate.sameDay(_shownDay, AppDate.today())) return;
        // Nor is yesterday's heart today's.
        todayFavorite.value =
            Get.isRegistered<FavoriteController>() &&
            Get.find<FavoriteController>().isFavorite(AppDate.today());
        refreshHome();
      },
    );
  }

  Future<void> refreshHome() async {
    if (isLoading.value) return;
    isLoading.value = true;
    await Future.wait([_loadUser(), loadHome()]);
    isLoading.value = false;
  }

  Future<void> _loadUser() async {
    try {
      final user = await _moreApi.fetchMe();
      userName.value = user.displayName;
      if (Get.isRegistered<MoreController>()) _account.showUser(user);
      userFailed.value = false;
    } catch (_) {
      userFailed.value = true;
    }
  }

  int _homeRequest = 0;

  /// The latest request wins, so a slow older answer never replaces newer data.
  Future<void> loadHome() async {
    final request = ++_homeRequest;
    _shownDay = AppDate.today();
    try {
      final card = await _homeApi.fetchFeatureCard();
      if (request != _homeRequest) return;
      featureCard.value = card;
      homeFailed.value = false;
    } catch (_) {
      if (request == _homeRequest) homeFailed.value = true;
    }
  }

  // ── Favorites ───────────────────────────────────────────────────────────

  /// Updates the heart right away and rolls back if the request fails.
  Future<void> toggleTodayFavorite() =>
      _setFavorite(AppDate.today(), !todayFavorite.value);

  Future<void> _setFavorite(DateTime date, bool favorite) async {
    setFavoriteFlag(date, favorite);
    try {
      await _favoriteApi.setFavorite(date, favorite);
      if (Get.isRegistered<FavoriteController>()) {
        Get.find<FavoriteController>().loadFavorites();
      }
    } catch (_) {
      setFavoriteFlag(date, !favorite);
    }
  }

  /// Keeps today's heart in sync when a day is hearted on another page.
  void setFavoriteFlag(DateTime date, bool favorite) {
    if (AppDate.sameDay(date, AppDate.today())) todayFavorite.value = favorite;
  }

  /// The page gets today's quote along, so it is there at once.
  void openDailyInspiration() {
    final card = featureCard.value;
    Get.toNamed(
      AppRoutes.dailyInspiration,
      arguments: card == null
          ? null
          : DayModel(
              date: card.date,
              quote: card.dailyInspiration,
              isFavorite: todayFavorite.value,
            ),
    );
  }

  // ── Children and plan ───────────────────────────────────────────────────

  /// Null while the account is not known.
  List<ChildModel>? get children => _account.user.value?.children;

  void openDiary(ChildModel child) =>
      Get.find<MemoriesController>().openDiary(child.id);

  void addChild() => Get.find<ChildController>().open();

  void manageChildren() => Get.toNamed(AppRoutes.yourChildren);

  /// The plan to offer; null when there is no bigger one.
  PlanModel? get nextPlan =>
      _account.user.value == null ? null : _account.nextPlan;

  void openPlans() => _account.openSubscription(plan: nextPlan);

  MoreController get _account => Get.find<MoreController>();

  @override
  void onClose() {
    _languageWorker?.dispose();
    _favoritesWorker?.dispose();
    _nameWorker?.dispose();
    _lifecycle?.dispose();
    super.onClose();
  }
}
