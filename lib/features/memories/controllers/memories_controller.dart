import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/constants/strings/memories_strings.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/storage_service.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../favorite/controllers/favorite_controller.dart';
import '../../favorite/data/favorite_api.dart';
import '../data/memories_api.dart';
import '../models/day_model.dart';
import '../widgets/audio_recorder_sheet.dart';

/// Manages the Memories grid (one month at a time, with a calendar to jump
/// to any day) and the Memory Detail editor for a single day.
class MemoriesController extends GetxController {
  MemoriesController({MemoriesApi? api, ImagePicker? picker})
    : _api = api ?? MemoriesApi(Get.find<ApiServices>()),
      _picker = picker ?? ImagePicker();

  final MemoriesApi _api;
  final FavoriteApi _favoriteApi = FavoriteApi(Get.find<ApiServices>());
  final ImagePicker _picker;

  /// Users can browse back to this date in the calendar.
  static final DateTime firstCalendarDay = DateTime(2024, 1, 1);

  // ── Grid ────────────────────────────────────────────────────────────────
  final RxList<EntryModel> memories = <EntryModel>[].obs;
  final Rx<DateTime> visibleMonth = AppDate.today().obs;
  final RxBool isLoading = false.obs;
  final RxBool loadFailed = false.obs;

  /// Month calendar above the grid is expanded.
  final RxBool calendarOpen = false.obs;

  String get monthTitle => MemoriesStrings.monthTitle(visibleMonth.value);

  /// Months offered in the dropdown, newest first (this month back to
  /// [firstCalendarDay]).
  List<DateTime> get availableMonths {
    final now = AppDate.today();
    final months = <DateTime>[];
    for (
      var m = DateTime(now.year, now.month);
      !m.isBefore(DateTime(firstCalendarDay.year, firstCalendarDay.month));
      m = DateTime(m.year, m.month - 1)
    ) {
      months.add(m);
    }
    return months;
  }

  // ── Detail / editor ─────────────────────────────────────────────────────
  final TextEditingController noteController = TextEditingController();
  final FocusNode noteFocusNode = FocusNode();
  final Rx<DateTime> editingDate = AppDate.today().obs;
  final RxString backgroundUrl = ''.obs;
  final RxList<MediaModel> media = <MediaModel>[].obs;
  final RxBool isLoadingDay = false.obs;
  final RxBool isSaving = false.obs;
  final RxBool isUploading = false.obs;

  /// First photo of the open day ('' when none) — the same image its card
  /// shows in the grid.
  String get coverPhotoUrl =>
      media.firstWhereOrNull((m) => m.isPhoto)?.url ?? '';

  /// Page background: the day's photo, otherwise its diary page.
  String get pageBackgroundUrl =>
      coverPhotoUrl.isNotEmpty ? coverPhotoUrl : backgroundUrl.value;

  /// Where the user dragged the Photos card on the open day's page (null: its
  /// default place under the note). Kept on this device, per day.
  final Rxn<Offset> photoCardPosition = Rxn<Offset>();

  String _photoCardKey(DateTime day) => 'photo_card_${AppDate.iso(day)}';

  void movePhotoCard(Offset position) => photoCardPosition.value = position;

  void savePhotoCardPosition() {
    final position = photoCardPosition.value;
    if (position == null) return;
    StorageService.write(_photoCardKey(editingDate.value), [
      position.dx,
      position.dy,
    ]);
  }

  Offset? _savedPhotoCardPosition(DateTime day) {
    final saved = StorageService.read<List<dynamic>>(_photoCardKey(day));
    if (saved == null || saved.length != 2) return null;
    final [x, y] = saved;
    return x is num && y is num ? Offset(x.toDouble(), y.toDouble()) : null;
  }

  String get editingDateLabel => MemoriesStrings.longDate(editingDate.value);

  /// True when the open day has no saved memory yet.
  final RxBool isNewMemory = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadMonth();
    // Backgrounds differ per language, so reload when it changes.
    _languageWorker = ever<String>(
      Get.find<LanguageController>().code,
      (_) => loadMonth(),
    );
  }

  Worker? _languageWorker;

  int _monthRequest = 0;

  Future<void> loadMonth([DateTime? month]) async {
    final request = ++_monthRequest;
    if (month != null &&
        (month.year != visibleMonth.value.year ||
            month.month != visibleMonth.value.month)) {
      visibleMonth.value = DateTime(month.year, month.month);
      memories.clear();
    }
    isLoading.value = true;
    loadFailed.value = false;
    try {
      final entries = await _api.fetchMonth(visibleMonth.value);
      if (request == _monthRequest) memories.assignAll(entries);
    } catch (_) {
      if (request == _monthRequest) loadFailed.value = true;
    } finally {
      if (request == _monthRequest) isLoading.value = false;
    }
  }

  /// Heart on a memory card: saves / removes the day in Favorites.
  /// Updates the card right away and rolls back if the request fails.
  Future<void> toggleFavorite(EntryModel entry) async {
    final index = memories.indexWhere(
      (e) => AppDate.sameDay(e.date, entry.date),
    );
    if (index < 0) return;
    final favorite = !memories[index].isFavorite;
    memories[index] = memories[index].copyWith(isFavorite: favorite);
    try {
      await _favoriteApi.setFavorite(entry.date, favorite);
      if (Get.isRegistered<FavoriteController>()) {
        Get.find<FavoriteController>().loadFavorites();
      }
    } catch (_) {
      final i = memories.indexWhere((e) => AppDate.sameDay(e.date, entry.date));
      if (i >= 0) memories[i] = memories[i].copyWith(isFavorite: !favorite);
    }
  }

  /// Keeps the grid's hearts in sync when Favorites changes a day.
  void setFavoriteFlag(DateTime date, bool favorite) {
    final i = memories.indexWhere((e) => AppDate.sameDay(e.date, date));
    if (i >= 0) memories[i] = memories[i].copyWith(isFavorite: favorite);
  }

  int _editorSession = 0;

  /// Opens the editor for [entry], or for [date] (default: today).
  void openMemoryDetail({EntryModel? entry, DateTime? date}) {
    final day = entry?.date ?? date ?? AppDate.today();
    final session = ++_editorSession;
    isUploading.value = false;
    isSaving.value = false;
    editingDate.value = day;
    photoCardPosition.value = _savedPhotoCardPosition(day);
    isNewMemory.value = entry == null;
    noteController.text = entry?.note ?? '';
    media.assignAll(entry?.media ?? const []);
    backgroundUrl.value = entry?.backgroundUrl ?? '';
    Get.toNamed(AppRoutes.memoryDetail)?.whenComplete(() {
      if (_editorSession == session) _editorSession++;
    });
    _loadDay(day, session);
  }

  Future<void> _loadDay(DateTime day, int session) async {
    isLoadingDay.value = true;
    try {
      final result = await _api.fetchDay(day, silent: true);
      if (session != _editorSession) return;
      backgroundUrl.value = result.backgroundUrl;
      final entry = result.entry;
      isNewMemory.value = entry == null;
      if (entry != null) {
        // Don't overwrite what the user started typing while we loaded.
        if (noteController.text.isEmpty) noteController.text = entry.note;
        media.assignAll(entry.media);
      }
    } catch (_) {
      // Editor still works offline-first; saving will report errors.
    } finally {
      if (session == _editorSession) isLoadingDay.value = false;
    }
  }

  /// Calendar in the Memories header: pick any past day and open it.
  Future<void> pickDate(BuildContext context) async {
    final today = AppDate.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: editingDate.value.isAfter(today) ? today : editingDate.value,
      firstDate: firstCalendarDay,
      lastDate: today,
      helpText: MemoriesStrings.get('memories_open_day'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    if (picked.month != visibleMonth.value.month ||
        picked.year != visibleMonth.value.year) {
      loadMonth(picked);
    }
    final existing = memories.firstWhereOrNull(
      (e) => AppDate.sameDay(e.date, picked),
    );
    openMemoryDetail(entry: existing, date: picked);
  }

  void focusNoteEditor() {
    noteFocusNode.requestFocus();
  }

  /// Closes the keyboard; the note stays as typed.
  void closeKeyboard() => noteFocusNode.unfocus();

  Future<void> pickPhoto() => _pickAndUpload('photo');

  Future<void> pickVideo() => _pickAndUpload('video');

  /// Records a voice memory in a bottom sheet, then uploads it.
  Future<void> pickAudio() async {
    if (isUploading.value) return;
    final session = _editorSession;
    final file = await showAudioRecorderSheet();
    if (file == null) return;
    await _upload('audio', file, session, deleteAfter: true);
  }

  Future<void> _pickAndUpload(String kind) async {
    if (isUploading.value) return;
    final session = _editorSession;
    final XFile? file = kind == 'video'
        ? await _picker.pickVideo(
            source: ImageSource.gallery,
            maxDuration: const Duration(minutes: 2),
          )
        : await _picker.pickImage(
            source: ImageSource.gallery,
            maxWidth: 2400,
            imageQuality: 85,
          );
    if (file == null) return;
    await _upload(kind, File(file.path), session);
  }

  Future<void> _upload(
    String kind,
    File file,
    int session, {
    bool deleteAfter = false,
  }) async {
    final canUpload = session == _editorSession && !isUploading.value;
    try {
      if (!canUpload) return;
      isUploading.value = true;
      final entry = await _api.addMedia(
        editingDate.value,
        kind: kind,
        file: file,
      );
      if (session == _editorSession) {
        media.assignAll(entry.media);
        isNewMemory.value = false;
      }
      _upsert(entry);
    } catch (_) {
      // ApiServices shows the reason (e.g. the plan's audio limit).
    } finally {
      if (canUpload && session == _editorSession) isUploading.value = false;
      if (deleteAfter) {
        try {
          if (await file.exists()) await file.delete();
        } catch (_) {}
      }
    }
  }

  Future<void> removeMedia(MediaModel item) async {
    final session = _editorSession;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text(MemoriesStrings.get('remove_title')),
        content: Text(
          MemoriesStrings.get('remove_body', {
            'kind': MemoriesStrings.get('remove_kind_${item.kind}'),
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(MemoriesStrings.get('cancel')),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              MemoriesStrings.get('remove_confirm'),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || session != _editorSession) return;
    try {
      final entry = await _api.deleteMedia(item.id);
      if (session == _editorSession) media.assignAll(entry.media);
      _upsert(entry);
    } catch (_) {}
  }

  void skip() {
    Get.back();
  }

  Future<void> saveMemory(Route<dynamic> route) async {
    if (isSaving.value) return;
    final note = noteController.text.trim();
    if (note.isEmpty && media.isEmpty) {
      CustomSnackBar.warning(MemoriesStrings.get('save_empty'));
      return;
    }
    final session = _editorSession;
    isSaving.value = true;
    try {
      final entry = await _api.saveNote(editingDate.value, note);
      _upsert(entry);
      if (session != _editorSession || !route.isCurrent) return;
      Get.back();
      CustomSnackBar.success(MemoriesStrings.get('save_success'));
    } catch (_) {
      // ApiServices has shown the error.
    } finally {
      if (session == _editorSession) isSaving.value = false;
    }
  }

  /// Keeps the grid in sync after a save / upload without a reload.
  void _upsert(EntryModel entry) {
    final inMonth =
        entry.date.year == visibleMonth.value.year &&
        entry.date.month == visibleMonth.value.month;
    final index = memories.indexWhere(
      (e) => AppDate.sameDay(e.date, entry.date),
    );
    if (index >= 0) {
      memories[index] = entry;
    } else if (inMonth) {
      memories.add(entry);
      memories.sort((a, b) => b.date.compareTo(a.date));
    }
    savedCount.value++;
  }

  /// Bumped after every save / upload / removal (Home listens to refresh).
  final RxInt savedCount = 0.obs;

  @override
  void onClose() {
    _editorSession++;
    _languageWorker?.dispose();
    noteController.dispose();
    noteFocusNode.dispose();
    super.onClose();
  }
}
