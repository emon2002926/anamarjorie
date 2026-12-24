import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../routes/app_routes.dart';
import '../../base_screen/controllers/base_screen_controller.dart';
import '../../favorite/controllers/favorite_controller.dart';
import '../../favorite/data/favorite_api.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/data/note_drafts.dart';
import '../../memories/models/day_model.dart';
import '../../more/controllers/more_controller.dart';
import '../../more/data/more_api.dart';
import '../data/home_api.dart';
import '../models/home_model.dart';

/// Home: greeting, plus the feature card and latest memories from GET /home.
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
  final RxList<HomeMemoryModel> memories = <HomeMemoryModel>[].obs;

  /// The last memories with their files, by day (yyyy-MM-dd): for the week and
  /// the icons on the cards.
  final RxMap<String, EntryModel> latest = <String, EntryModel>{}.obs;

  /// Heart of today's inspiration: any day can be a favorite.
  final RxBool todayFavorite = false.obs;
  final homeFailed = false.obs;
  final userFailed = false.obs;
  final RxBool isLoading = false.obs;

  Worker? _memoriesWorker;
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
    if (Get.isRegistered<MemoriesController>()) {
      _memoriesWorker = ever<int>(
        Get.find<MemoriesController>().savedCount,
        (_) => loadHome(),
      );
    }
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
    // Left open overnight: the page, the quote and the week are of a new day.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!AppDate.sameDay(_shownDay, AppDate.today())) refreshHome();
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
    await Future.wait([_loadCards(request), _loadLatest(request)]);
  }

  Future<void> _loadCards(int request) async {
    try {
      final home = await _homeApi.fetchHome();
      if (request != _homeRequest) return;
      featureCard.value = home.featureCard;
      memories.assignAll(_withDrafts(home.memories));
      homeFailed.value = false;
    } catch (_) {
      if (request == _homeRequest) homeFailed.value = true;
    }
  }

  /// Without it the cards only miss their icons, so a problem is not shown.
  Future<void> _loadLatest(int request) async {
    try {
      final entries = await _homeApi.fetchLatest();
      if (request != _homeRequest) return;
      latest.assignAll({for (final e in entries) AppDate.iso(e.date): e});
    } catch (_) {}
  }

  static const _maxCards = 4;

  /// The memories as the user knows them, with the texts still waiting on this
  /// phone.
  List<HomeMemoryModel> _withDrafts(List<HomeMemoryModel> memories) {
    final drafts = NoteDrafts.all();
    if (drafts.isEmpty) return memories;
    final days = {for (final memory in memories) memory.date: memory};
    for (final draft in drafts) {
      final memory =
          days[draft.date] ?? HomeMemoryModel(id: 0, date: draft.date);
      days[draft.date] = memory.copyWith(note: draft.note);
    }
    final all = days.values.toList()..sort((a, b) => b.date.compareTo(a.date));
    return all.take(_maxCards).toList();
  }

  // ── This week ───────────────────────────────────────────────────────────

  /// Monday to Sunday.
  List<DateTime> get week {
    final today = AppDate.today();
    final monday = today.day - today.weekday + 1;
    return [
      for (var i = 0; i < 7; i++) DateTime(today.year, today.month, monday + i),
    ];
  }

  bool isWritten(DateTime day) =>
      latest.containsKey(AppDate.iso(day)) || NoteDrafts.of(day) != null;

  void openDay(DateTime day) => Get.find<MemoriesController>().openMemoryDetail(
    entry: latest[AppDate.iso(day)],
    date: day,
  );

  // ── Favorites ───────────────────────────────────────────────────────────

  /// Heart on a memory card: saves / removes the day in Favorites.
  /// Updates the card right away and rolls back if the request fails.
  Future<void> toggleFavorite(HomeMemoryModel memory) =>
      _setFavorite(memory.date, !(memory.isFavorite ?? false));

  Future<void> toggleTodayFavorite() =>
      _setFavorite(AppDate.today(), !todayFavorite.value);

  Future<void> _setFavorite(DateTime date, bool favorite) async {
    setFavoriteFlag(date, favorite);
    try {
      await _favoriteApi.setFavorite(date, favorite);
      if (Get.isRegistered<MemoriesController>()) {
        Get.find<MemoriesController>().setFavoriteFlag(date, favorite);
      }
      if (Get.isRegistered<FavoriteController>()) {
        Get.find<FavoriteController>().loadFavorites();
      }
    } catch (_) {
      setFavoriteFlag(date, !favorite);
    }
  }

  /// Keeps the hearts in sync when a day is hearted on another page.
  void setFavoriteFlag(DateTime date, bool favorite) {
    if (AppDate.sameDay(date, AppDate.today())) todayFavorite.value = favorite;
    final i = memories.indexWhere((m) => AppDate.sameDay(m.date, date));
    if (i >= 0 && memories[i].isFavorite != null) {
      memories[i] = memories[i].copyWith(isFavorite: favorite);
    }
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

  void seeAllMemories() => Get.find<BaseScreenController>().selectTab(
    BaseScreenController.memoriesTab,
  );

  void openMemory(int index) {
    final memory = memories[index];
    final known = latest[AppDate.iso(memory.date)];
    // The page loads the rest of the day itself.
    Get.find<MemoriesController>().openMemoryDetail(
      entry: EntryModel(
        id: memory.id,
        date: memory.date,
        note: memory.note,
        backgroundUrl: memory.backgroundImage,
        media: known?.media ?? const [],
        isFavorite: memory.isFavorite ?? false,
      ),
    );
  }

  @override
  void onClose() {
    _memoriesWorker?.dispose();
    _languageWorker?.dispose();
    _favoritesWorker?.dispose();
    _nameWorker?.dispose();
    _lifecycle?.dispose();
    super.onClose();
  }
}
