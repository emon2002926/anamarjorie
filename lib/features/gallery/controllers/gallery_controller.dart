import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/storage_service.dart';
import '../../auth/models/user_model.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../more/controllers/more_controller.dart';
import '../data/gallery_api.dart';
import '../models/gallery_model.dart';

/// Every photo, video and recording, by month. Months open and close; the files
/// of one are loaded when it is opened.
class GalleryController extends GetxController {
  GalleryController({GalleryApi? api})
    : _api = api ?? GalleryApi(Get.find<ApiServices>());

  final GalleryApi _api;

  // ── What is shown ───────────────────────────────────────────────────────

  /// Whose files; null for all children. Remembered.
  final RxnInt childId = RxnInt();

  /// photo / video / audio; null for all.
  final RxnString kind = RxnString();
  final RxBool onlyFavorites = false.obs;

  /// Words in the note of the memory.
  final RxString search = ''.obs;

  /// The search field is open.
  final RxBool isSearching = false.obs;
  final TextEditingController searchController = TextEditingController();

  bool get isFiltered =>
      kind.value != null || onlyFavorites.value || search.value.isNotEmpty;

  static const _childKey = 'gallery_child';

  void showChild(int? id) {
    if (childId.value == id) return;
    childId.value = id;
    if (id == null) {
      StorageService.remove(_childKey);
    } else {
      StorageService.write(_childKey, id);
    }
    _showOther();
  }

  void showKind(String? value) {
    if (kind.value == value) return;
    kind.value = value;
    _showOther();
  }

  void showOnlyFavorites(bool value) {
    if (onlyFavorites.value == value) return;
    onlyFavorites.value = value;
    _showOther();
  }

  static const searchDelay = Duration(milliseconds: 400);
  Timer? _searchTimer;

  /// Searches once the typing pauses.
  void searchFor(String words) {
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, () {
      if (search.value == words.trim()) return;
      search.value = words.trim();
      _showOther();
    });
  }

  void closeSearch() {
    _searchTimer?.cancel();
    isSearching.value = false;
    searchController.clear();
    if (search.value.isEmpty) return;
    search.value = '';
    _showOther();
  }

  /// The phone's back button closes the search before it leaves the tab. True
  /// when it did.
  bool closeSearchOnBack() {
    if (!isSearching.value) return false;
    closeSearch();
    return true;
  }

  /// Every kind, without search and favorites, of the same child.
  void showEverything() {
    _searchTimer?.cancel();
    isSearching.value = false;
    searchController.clear();
    search.value = '';
    kind.value = null;
    onlyFavorites.value = false;
    _showOther();
  }

  void _showOther() {
    months.clear();
    _items.clear();
    openMonths.clear();
    failedMore.clear();
    load();
  }

  // ── The months ──────────────────────────────────────────────────────────

  /// Newest first, only the ones with files.
  final RxList<GalleryMonth> months = <GalleryMonth>[].obs;
  final RxSet<String> openMonths = <String>{}.obs;
  final RxMap<String, GalleryItems> _items = <String, GalleryItems>{}.obs;

  /// Null until the month is loaded.
  GalleryItems? itemsOf(String month) => _items[month];

  /// Open months that could not be loaded.
  final RxSet<String> failedMonths = <String>{}.obs;

  /// Months whose next files could not be loaded: they offer to try again.
  final RxSet<String> failedMore = <String>{}.obs;

  final RxBool isLoading = false.obs;
  final RxBool loadFailed = false.obs;

  @override
  void onInit() {
    super.onInit();
    childId.value = StorageService.read<int>(_childKey);
    if (Get.isRegistered<MoreController>()) {
      final account = Get.find<MoreController>().user;
      _children = _idsOf(account.value);
      _accountWorker = ever<UserModel?>(account, _onAccount);
    }
    if (Get.isRegistered<MemoriesController>()) {
      _memoriesWorker = ever<int>(
        Get.find<MemoriesController>().savedCount,
        (_) => load(),
      );
    }
    load();
  }

  Worker? _accountWorker;
  Worker? _memoriesWorker;

  /// The children of the account; null while it is not known.
  List<int>? _children;

  static List<int>? _idsOf(UserModel? user) =>
      user == null ? null : [for (final child in user.children) child.id];

  void _onAccount(UserModel? user) {
    final before = _children;
    final now = _children = _idsOf(user);
    if (now == null) return;
    if (childId.value case final id? when !now.contains(id)) {
      showChild(null); // The child was removed.
    } else if (before != null && before.any((id) => !now.contains(id))) {
      load(); // Its files are gone.
    }
  }

  int _request = 0;

  GalleryFilter get _filter => GalleryFilter(
    childId: childId.value,
    kind: kind.value,
    onlyFavorites: onlyFavorites.value,
    search: search.value,
  );

  /// Loads the months and what is in the open ones. What is on the page stays
  /// until the answer is there, so nothing jumps.
  Future<void> load() async {
    final request = ++_request;
    isLoading.value = true;
    loadFailed.value = false;
    try {
      final page = await _api.fetch(_filter);
      if (request != _request) return;
      final before = {for (final month in months) month.key};
      final newest = page.month;
      if (newest != null) {
        // The newest month starts open; one that was closed stays closed.
        if (!before.contains(newest)) openMonths.add(newest);
        await _show(newest, page.items, request);
        if (request != _request) return;
      }
      final now = {for (final month in page.months) month.key};
      openMonths.removeWhere((key) => !now.contains(key));
      // Closed ones are loaded again when they are opened.
      _items.removeWhere(
        (key, _) => key != newest && !openMonths.contains(key),
      );
      months.assignAll(page.months);
      await Future.wait([
        for (final key in openMonths.toList())
          if (key != newest) _loadMonth(key, request),
      ]);
    } catch (_) {
      if (request == _request) loadFailed.value = true;
    } finally {
      if (request == _request) isLoading.value = false;
    }
  }

  Future<void> _loadMonth(String month, int request) async {
    failedMonths.remove(month);
    try {
      final page = await _api.fetch(_filter, month: month);
      if (request == _request) await _show(month, page.items, request);
    } catch (_) {
      if (request == _request && _items[month] == null) failedMonths.add(month);
    }
  }

  /// Shows [start], the first files of [month], and as many after them as there
  /// were before: the page must not get shorter under someone's fingers.
  Future<void> _show(String month, GalleryItems start, int request) async {
    final before = _items[month]?.list.length ?? 0;
    var items = start;
    while (items.hasMore && items.list.length < before) {
      items = await _withNext(month, items);
      if (request != _request) return;
    }
    failedMonths.remove(month);
    failedMore.remove(month);
    _items[month] = items;
  }

  /// [items] with the ones that follow them.
  Future<GalleryItems> _withNext(String month, GalleryItems items) async {
    final next = await _api.fetch(
      _filter,
      month: month,
      offset: items.list.length,
    );
    // Something was added meanwhile: the last ones come again.
    final known = {for (final item in items.list) item.media.id};
    final added = [
      for (final item in next.items.list)
        if (!known.contains(item.media.id)) item,
    ];
    return GalleryItems([
      ...items.list,
      ...added,
    ], hasMore: next.items.hasMore && added.isNotEmpty);
  }

  final Set<String> _loadingMore = {};

  /// The end of what is loaded of [month] came into view.
  Future<void> loadMore(String month) async {
    final items = _items[month];
    if (items == null || !items.hasMore || !_loadingMore.add(month)) return;
    failedMore.remove(month);
    final request = _request;
    try {
      final longer = await _withNext(month, items);
      if (request == _request) _items[month] = longer;
    } catch (_) {
      if (request == _request) failedMore.add(month);
    } finally {
      _loadingMore.remove(month);
    }
  }

  void toggleMonth(String month) {
    if (openMonths.remove(month)) return;
    openMonths.add(month);
    if (_items[month] == null) _loadMonth(month, _request);
  }

  void retryMonth(String month) => _loadMonth(month, _request);

  /// Opens only [month].
  void goTo(String month) {
    openMonths.assignAll({month});
    if (_items[month] == null) _loadMonth(month, _request);
  }

  // ── The memory of a file ────────────────────────────────────────────────

  String childName(GalleryItem item) => Get.isRegistered<MoreController>()
      ? Get.find<MoreController>().user.value?.children
                .firstWhereOrNull((child) => child.id == item.childId)
                ?.name ??
            ''
      : '';

  void openMemory(GalleryItem item) => Get.find<MemoriesController>()
      .openMemoryDetail(date: item.date, childId: item.childId);

  @override
  void onClose() {
    _request++;
    _searchTimer?.cancel();
    _accountWorker?.dispose();
    _memoriesWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }
}
