import 'package:get/get.dart';

import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../routes/app_routes.dart';
import '../../memories/controllers/memories_controller.dart';
import '../../memories/data/memories_api.dart';
import '../../memories/models/day_model.dart';
import '../../more/data/more_api.dart';

/// Home: greeting, today's inspiration banner and the latest memories.
class HomeController extends GetxController {
  HomeController({MemoriesApi? memoriesApi, MoreApi? moreApi})
    : _memoriesApi = memoriesApi ?? MemoriesApi(Get.find<ApiServices>()),
      _moreApi = moreApi ?? MoreApi(Get.find<ApiServices>());

  final MemoriesApi _memoriesApi;
  final MoreApi _moreApi;

  final RxInt currentTab = 0.obs;
  final RxString userName = ''.obs;
  final Rxn<DayModel> today = Rxn<DayModel>();
  final RxList<EntryModel> memories = <EntryModel>[].obs;
  final RxBool isLoading = false.obs;

  Worker? _memoriesWorker;

  String get todayQuote => today.value?.quote ?? '';
  String get todayBanner {
    final day = today.value;
    if (day == null) return '';
    return day.bannerUrl.isNotEmpty ? day.bannerUrl : day.backgroundUrl;
  }
  String get todayLabel => AppDate.long(today.value?.date ?? AppDate.today());

  @override
  void onInit() {
    super.onInit();
    refreshHome();
    if (Get.isRegistered<MemoriesController>()) {
      _memoriesWorker = ever<int>(
        Get.find<MemoriesController>().savedCount,
        (_) => _loadRecent(),
      );
    }
  }

  Future<void> refreshHome() async {
    isLoading.value = true;
    await Future.wait([_loadUser(), _loadToday(), _loadRecent()]);
    isLoading.value = false;
  }

  Future<void> _loadUser() async {
    try {
      final user = await _moreApi.fetchMe();
      userName.value = user.displayName;
    } catch (_) {}
  }

  Future<void> _loadToday() async {
    try {
      today.value = await _memoriesApi.fetchToday();
    } catch (_) {}
  }

  Future<void> _loadRecent() async {
    try {
      memories.assignAll(await _memoriesApi.fetchRecent(limit: 4));
    } catch (_) {}
  }

  void openDailyInspiration() {
    Get.toNamed(AppRoutes.dailyInspiration);
  }

  void selectTab(int index) {
    currentTab.value = index;
    if (index == 2) {
      Get.toNamed(AppRoutes.memories);
    }
  }

  void onCreateMemory() {
    Get.find<MemoriesController>().openMemoryDetail();
  }

  void openMemory(int index) {
    Get.find<MemoriesController>().openMemoryDetail(entry: memories[index]);
  }

  @override
  void onClose() {
    _memoriesWorker?.dispose();
    super.onClose();
  }
}
