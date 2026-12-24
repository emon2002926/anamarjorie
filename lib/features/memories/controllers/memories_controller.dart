import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/language_controller.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../core/widgets/dialogs/app_dialog.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../favorite/controllers/favorite_controller.dart';
import '../../favorite/data/favorite_api.dart';
import '../../home/controllers/home_controller.dart';
import '../../more/controllers/more_controller.dart';
import '../data/memories_api.dart';
import '../data/note_drafts.dart';
import '../models/day_model.dart';
import '../widgets/audio_recorder_sheet.dart';

/// Where the text of the open page is.
enum NoteStatus {
  /// Nothing written yet.
  none,

  /// Being typed or sent. It is on this phone already.
  saving,

  /// The server has it.
  saved,

  /// The server could not be reached: the text waits on this phone.
  kept,
}

/// Files of one kind on their way to one day.
class _Upload {
  _Upload(this.kind);

  /// photo / video / audio
  final String kind;

  /// The day was deleted.
  bool cancelled = false;
}

/// Manages the Memories grid (one month at a time, with a calendar to jump
/// to any day) and the page of a single day, which saves itself.
class MemoriesController extends GetxController {
  MemoriesController({MemoriesApi? api, ImagePicker? picker})
    : _api = api ?? MemoriesApi(Get.find<ApiServices>()),
      _picker = picker ?? ImagePicker() {
    noteController.addListener(_onNoteChanged);
  }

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

  /// Without this, "no memory that day" would be a guess: the month is still
  /// loading or could not be loaded.
  bool get monthKnown =>
      memories.isNotEmpty || !(isLoading.value || loadFailed.value);

  // ── Page of one day ─────────────────────────────────────────────────────
  final TextEditingController noteController = TextEditingController();
  final FocusNode noteFocusNode = FocusNode();
  final Rx<DateTime> editingDate = AppDate.today().obs;

  /// The day's diary page, always from the server; the user's photos never
  /// change it.
  final RxString backgroundUrl = ''.obs;
  final RxList<MediaModel> media = <MediaModel>[].obs;
  final RxBool isLoadingDay = false.obs;
  final RxBool dayFailed = false.obs;

  /// Until the open day has loaded, its saved note is unknown: writing or
  /// saving now could replace it.
  bool get noteLocked => isLoadingDay.value || dayFailed.value;

  /// The kind of file (photo / video / audio) on its way to the server.
  final RxnString uploading = RxnString();
  bool get isUploading => uploading.value != null;
  final RxBool isDeleting = false.obs;
  final Rx<NoteStatus> noteStatus = NoteStatus.none.obs;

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
    // Notes that could not be sent before: now, when the connection is back,
    // and when the app is opened again.
    sendDrafts();
    _onlineWorker = ever<bool>(Get.find<ApiServices>().offline, (offline) {
      if (!offline) sendDrafts();
    });
    _lifecycle = AppLifecycleListener(onHide: saveNow, onResume: sendDrafts);
  }

  Worker? _languageWorker;
  Worker? _onlineWorker;
  AppLifecycleListener? _lifecycle;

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
      if (request == _monthRequest) memories.assignAll(_withDrafts(entries));
    } catch (_) {
      if (request == _monthRequest) loadFailed.value = true;
    } finally {
      if (request == _monthRequest) isLoading.value = false;
    }
  }

  /// The month as the user knows it, with the texts still waiting to be sent.
  List<EntryModel> _withDrafts(List<EntryModel> entries) {
    final drafts = [
      for (final draft in NoteDrafts.all())
        if (_inVisibleMonth(draft.date)) draft,
    ];
    if (drafts.isEmpty) return entries;
    final days = {for (final entry in entries) entry.date: entry};
    for (final draft in drafts) {
      final entry = days[draft.date] ?? EntryModel(id: 0, date: draft.date);
      days[draft.date] = entry.copyWith(note: draft.note);
    }
    return days.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  bool _inVisibleMonth(DateTime day) =>
      day.year == visibleMonth.value.year &&
      day.month == visibleMonth.value.month;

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
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().setFavoriteFlag(entry.date, favorite);
      }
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

  // ── Opening and closing a page ──────────────────────────────────────────

  /// Changes with every page, so late answers never land on the next one.
  int _editorSession = 0;
  bool _editorOpen = false;

  bool _isOpen(DateTime day) =>
      _editorOpen && AppDate.sameDay(editingDate.value, day);

  /// The open day's note as it is on the server.
  final RxString _savedNote = ''.obs;

  /// The note when the page was opened, for "Undo changes".
  String _openedNote = '';
  bool _isFavorite = false;

  /// The page was opened without a connection, from the copy on this phone.
  bool _openedFromCopy = false;

  /// Opens the page of [entry], or of [date] (default: today).
  void openMemoryDetail({EntryModel? entry, DateTime? date}) {
    final day = entry?.date ?? date ?? AppDate.today();
    final session = ++_editorSession;
    _editorOpen = true;
    _autosave?.cancel();
    uploading.value = _uploads[AppDate.iso(day)]?.kind;
    isDeleting.value = false;
    // Locked first: what follows is shown, not typed.
    isLoadingDay.value = true;
    dayFailed.value = false;
    editingDate.value = day;
    isNewMemory.value = entry == null;
    noteStatus.value = NoteStatus.none;
    _savedNote.value = entry?.note ?? '';
    noteController.text = NoteDrafts.latest(day, _savedNote.value);
    media.assignAll(entry?.media ?? const []);
    backgroundUrl.value = entry?.backgroundUrl ?? '';
    Get.toNamed(AppRoutes.memoryDetail)?.whenComplete(() {
      if (_editorSession != session) return;
      _editorSession++;
      _editorOpen = false;
      _sendAfterLeaving(day);
    });
    _loadDay(day, session);
  }

  Future<void> _loadDay(DateTime day, int session) async {
    isLoadingDay.value = true;
    dayFailed.value = false;
    try {
      final result = await _api.fetchDay(day, silent: true);
      if (session != _editorSession) return;
      backgroundUrl.value = result.backgroundUrl;
      final entry = result.entry;
      final draft = NoteDrafts.of(day);
      // A copy from this phone can be older than what the draft started from.
      final server = result.isCopy && draft != null
          ? draft.base
          : entry?.note ?? '';
      isNewMemory.value = entry == null;
      _isFavorite = result.isFavorite;
      _openedFromCopy = result.isCopy;
      if (entry != null) media.assignAll(entry.media);
      // Nothing typed is lost here: the note was locked while loading.
      _savedNote.value = server;
      noteController.text = _openedNote = draft?.mergedWith(server) ?? server;
      isLoadingDay.value = false;
      if (_openedNote.trim() == server.trim()) {
        NoteDrafts.remove(day);
        _showSettledStatus();
      } else {
        // Text of an earlier visit that never reached the server.
        NoteDrafts.save(day, _openedNote.trim(), base: server);
        noteStatus.value = NoteStatus.saving;
        saveNow();
      }
    } catch (_) {
      // The page offers a retry; the note stays locked.
      if (session == _editorSession) dayFailed.value = true;
    } finally {
      if (session == _editorSession) isLoadingDay.value = false;
    }
  }

  /// "Try again" after the open day failed to load.
  Future<void> retryDay() async {
    if (isLoadingDay.value) return;
    await _loadDay(editingDate.value, _editorSession);
  }

  /// The page is closed at once; what was typed last is sent meanwhile.
  Future<void> _sendAfterLeaving(DateTime day) async {
    _autosave?.cancel();
    final changed = _savedWhileOpen;
    _savedWhileOpen = false;
    final draft = NoteDrafts.of(day);
    if (draft == null) {
      if (changed) savedCount.value++;
      return;
    }
    if (await _send(day)) return;
    final known = memories.firstWhereOrNull(
      (e) => AppDate.sameDay(e.date, day),
    );
    _show((known ?? EntryModel(id: 0, date: day)).copyWith(note: draft.note));
    CustomSnackBar.warning(
      MemoriesStrings.get('note_kept'),
      duration: const Duration(seconds: 5),
    );
  }

  // ── Saving the note ─────────────────────────────────────────────────────

  /// Pause in the typing after which the note is sent.
  static const autosaveDelay = Duration(milliseconds: 1200);

  /// Wait before trying again when the server could not be reached.
  static const retryDelay = Duration(seconds: 20);

  Timer? _autosave;
  Timer? _retry;
  String _shownText = '';

  final RxBool _noteBlank = true.obs;

  void _onNoteChanged() {
    final text = noteController.text;
    if (text == _shownText) return; // Only the cursor moved.
    _shownText = text;
    final note = text.trim();
    _noteBlank.value = note.isEmpty;
    if (noteLocked) return; // Shown by the app, not typed.
    _autosave?.cancel();
    final day = editingDate.value;
    final settled = note == _savedNote.value.trim() && _sendingDay != day;
    if (settled || pageEmptied) {
      // Same as on the server, or wiped: that is only sent after asking.
      NoteDrafts.remove(day);
      _showSettledStatus();
      return;
    }
    NoteDrafts.save(day, note, base: _savedNote.value);
    noteStatus.value = NoteStatus.saving;
    _autosave = Timer(autosaveDelay, saveNow);
  }

  void _showSettledStatus() =>
      noteStatus.value = _noteBlank.value || isNewMemory.value
      ? NoteStatus.none
      : NoteStatus.saved;

  /// The memory's text was wiped and nothing else is on the page. Leaving asks
  /// whether to delete the memory instead of doing so silently.
  bool get pageEmptied =>
      _noteBlank.value &&
      media.isEmpty &&
      _savedNote.value.trim().isNotEmpty &&
      !noteLocked;

  /// Sends the open page's text without waiting for a pause in the typing.
  Future<void> saveNow() async {
    _autosave?.cancel();
    if (_editorOpen && !noteLocked) await _send(editingDate.value);
  }

  Future<bool> _queue = Future.value(true);

  /// The day whose note is on its way right now.
  DateTime? _sendingDay;

  /// Notes were saved while their page was open; the other tabs hear about it
  /// once, when it closes.
  bool _savedWhileOpen = false;

  /// Sends the draft of [day] after the ones before it, always with its newest
  /// text, so an older text can never replace a newer one. False when it could
  /// not be sent: the draft stays and is sent later.
  ///
  /// With [compare], the day may have changed on another phone since the draft
  /// was written, so its text is looked up first.
  Future<bool> _send(DateTime day, {bool compare = false}) => _queue = _queue
      .then((_) => _sendDraft(day, compare || _isOpen(day) && _openedFromCopy));

  Future<bool> _sendDraft(DateTime day, bool compare) async {
    final draft = NoteDrafts.of(day);
    if (draft == null) return true;
    _sendingDay = day;
    try {
      var elsewhere = draft.base;
      if (compare) {
        final server = await _api.fetchDay(day, silent: true);
        elsewhere = server.entry?.note ?? '';
      }
      final note = draft.mergedWith(elsewhere);
      final entry = await _api.saveNote(day, note);
      final newer = NoteDrafts.of(day);
      if (newer == null || newer.note == draft.note) {
        NoteDrafts.remove(day);
      } else {
        NoteDrafts.save(day, newer.note, base: note);
      }
      if (_isOpen(day)) {
        _savedNote.value = note;
        _openedFromCopy = false;
        _savedWhileOpen = true;
        isNewMemory.value = false;
        if (note != draft.note) {
          // The page gets the text from the other phone too.
          noteController.text = NoteDraft(
            date: day,
            note: noteController.text.trim(),
            base: draft.base,
          ).mergedWith(elsewhere);
        }
        if (noteController.text.trim() == note) _showSettledStatus();
      }
      _upsert(entry, announce: !_isOpen(day));
      if (NoteDrafts.all().isEmpty) _retry?.cancel();
      return true;
    } catch (_) {
      if (isClosed) return false; // Signed out: sent after the next sign-in.
      if (_isOpen(day)) noteStatus.value = NoteStatus.kept;
      _retry?.cancel();
      _retry = Timer(retryDelay, sendDrafts);
      return false;
    } finally {
      _sendingDay = null;
    }
  }

  /// Sends every note that is still only on this phone.
  Future<void> sendDrafts() async {
    _retry?.cancel();
    for (final NoteDraft(:date) in NoteDrafts.all()) {
      if (_isOpen(date) && noteLocked) continue; // Sent once it has loaded.
      if (!await _send(date, compare: !_isOpen(date))) return;
    }
  }

  bool get canUndo =>
      !noteLocked && noteController.text.trim() != _openedNote.trim();

  /// Puts back the text the page was opened with.
  void undoChanges() => noteController.text = _openedNote;

  void focusNoteEditor() => noteFocusNode.requestFocus();

  /// A tap on the empty paper: go on writing after the last word, or stop.
  void tapPaper() {
    if (noteFocusNode.hasFocus) return closeKeyboard();
    if (noteLocked) return;
    noteController.selection = TextSelection.collapsed(
      offset: noteController.text.length,
    );
    focusNoteEditor();
  }

  /// Closes the keyboard; the note stays as typed.
  void closeKeyboard() {
    noteFocusNode.unfocus();
    saveNow();
  }

  // ── Deleting the memory ─────────────────────────────────────────────────

  /// Something of this day is on the server or typed here.
  bool get canDelete =>
      !noteLocked && (!isNewMemory.value || !_noteBlank.value);

  /// "Delete this memory" in the page's menu.
  Future<void> deleteMemory() async {
    final session = _editorSession;
    final sure = await AppDialog.confirm(
      title: MemoriesStrings.get('delete_title'),
      message: MemoriesStrings.get('delete_body', {
        'date': AppDate.long(editingDate.value),
      }),
      confirmLabel: MemoriesStrings.get('delete_confirm'),
      cancelLabel: MemoriesStrings.get('delete_keep'),
      destructive: true,
    );
    if (sure && session == _editorSession) await _deleteDay(session);
  }

  /// BACK on a page whose text was wiped.
  Future<void> askAboutEmptyPage() async {
    if (isDeleting.value) return;
    final session = _editorSession;
    final sure = await AppDialog.confirm(
      title: MemoriesStrings.get('delete_title'),
      message: MemoriesStrings.get('delete_empty_body'),
      confirmLabel: MemoriesStrings.get('delete_confirm'),
      cancelLabel: MemoriesStrings.get('delete_keep'),
      destructive: true,
    );
    if (session != _editorSession) return;
    if (sure) {
      await _deleteDay(session);
    } else {
      noteController.text = _savedNote.value;
    }
  }

  /// The server removes a day once its note is empty and no file is left.
  Future<void> _deleteDay(int session) async {
    final day = editingDate.value;
    isDeleting.value = true;
    _autosave?.cancel();
    NoteDrafts.remove(day);
    _uploads.remove(AppDate.iso(day))?.cancelled = true;
    try {
      await _queue; // A text still on its way must not bring the day back.
      var left = await _api.saveNote(day, '');
      for (final item in media.toList()) {
        left = await _api.deleteMedia(item.id);
      }
      if (_isFavorite) {
        // Only the heart of a page that no longer exists: not worth an error.
        await _favoriteApi.setFavorite(day, false).catchError((_) {});
      }
      if (session != _editorSession) return;
      _savedNote.value = '';
      media.clear();
      noteController.clear();
      isDeleting.value = false;
      _upsert(left);
      Get.back();
      CustomSnackBar.success(MemoriesStrings.get('delete_done'));
    } catch (_) {
      if (session != _editorSession) return;
      isDeleting.value = false;
      CustomSnackBar.error(MemoriesStrings.get('delete_failed'));
      await _loadDay(day, session); // Shows what is still there.
    }
  }

  // ── Photos, videos and recordings ───────────────────────────────────────

  /// The biggest file the server takes (MAX_UPLOAD_SIZE_MB).
  static const maxUploadMb = 100;

  /// As many photos as the day has room for; one while the plan is not known.
  Future<void> pickPhoto() async {
    if (isUploading || _limitReached('photo')) return;
    final session = _editorSession;
    final max = maxPerDay('photo');
    final room = max == null ? 1 : max - usedToday('photo');
    final photos = await _picker.pickMultiImage(
      maxWidth: 2400,
      imageQuality: 85,
      limit: room,
    );
    if (photos.isEmpty || session != _editorSession) return;
    // Android lets people choose more than [limit].
    if (photos.length > room) _explainLimit('photo');
    await _upload('photo', [
      for (final photo in photos.take(room)) File(photo.path),
    ], session);
  }

  Future<void> pickVideo() async {
    if (isUploading || _limitReached('video')) return;
    final session = _editorSession;
    final video = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 2),
    );
    if (video == null) return;
    final file = File(video.path);
    // Said now, not after minutes of sending a file the server refuses.
    if (await file.length() > maxUploadMb * 1024 * 1024) {
      CustomSnackBar.warning(
        MemoriesStrings.get('video_too_big', {'mb': '$maxUploadMb'}),
      );
      return;
    }
    await _upload('video', [file], session);
  }

  /// Records a voice memory in a bottom sheet, then uploads it.
  Future<void> pickAudio() async {
    if (isUploading || _limitReached('audio')) return;
    final session = _editorSession;
    final file = await showAudioRecorderSheet();
    if (file == null) return;
    await _upload('audio', [file], session, deleteAfter: true);
  }

  /// How many files of [kind] the plan allows per day; null while the plan is
  /// not known.
  int? maxPerDay(String kind) => Get.isRegistered<MoreController>()
      ? Get.find<MoreController>().user.value?.plan.maxPerDay(kind)
      : null;

  int usedToday(String kind) => media.where((m) => m.kind == kind).length;

  bool isFull(String kind) {
    final limit = maxPerDay(kind);
    return limit != null && usedToday(kind) >= limit;
  }

  /// The name of the first plan that includes [kind], for a button the user's
  /// own plan leaves out.
  String planWith(String kind) =>
      Get.find<MoreController>().planWithMore(kind)?.localizedName ?? '';

  /// Tells the user before they choose a file that their plan has no room for
  /// another [kind] today. The server still has the last word.
  bool _limitReached(String kind) {
    if (!isFull(kind)) return false;
    _explainLimit(kind);
    return true;
  }

  /// What the user's plan includes, with the way to a bigger one if there is.
  void _explainLimit(String kind) {
    final more = Get.find<MoreController>();
    final limit = more.currentPlan.maxPerDay(kind);
    final amount = switch (limit) {
      0 => 'none',
      1 => 'one',
      _ => 'many',
    };
    CustomSnackBar.warning(
      MemoriesStrings.get('limit_${amount}_$kind', {
        'plan': more.currentPlan.localizedName,
        'n': '$limit',
      }),
      duration: const Duration(seconds: 5),
      action: more.planWithMore(kind) == null
          ? null
          : SnackBarAction(
              label: MemoriesStrings.get('limit_see_plans'),
              textColor: AppColors.toastInfo,
              onPressed: () => more.openSubscription(moreOf: kind),
            ),
    );
  }

  /// Files on their way, by day: they belong to the day they were added to,
  /// also when its page is closed or opened again meanwhile.
  final Map<String, _Upload> _uploads = {};

  /// Sends [files] one after the other. Each is on the page as soon as it is
  /// saved; when one fails, the ones before it stay.
  Future<void> _upload(
    String kind,
    List<File> files,
    int session, {
    bool deleteAfter = false,
  }) async {
    final day = editingDate.value;
    final key = AppDate.iso(day);
    final upload = _Upload(kind);
    var changed = false;
    try {
      if (session != _editorSession || isUploading) return;
      _uploads[key] = upload;
      uploading.value = kind;
      for (final file in files) {
        final entry = await _api.addMedia(day, kind: kind, file: file);
        changed = true;
        if (upload.cancelled) {
          // The memory was deleted meanwhile: this file must not bring it back.
          final late = entry.media.map((m) => m.id).reduce(math.max);
          _upsert(await _api.deleteMedia(late), announce: false);
          return;
        }
        if (_isOpen(day)) {
          media.assignAll(entry.media);
          isNewMemory.value = false;
        }
        _upsert(entry, announce: false);
      }
    } catch (_) {
      // ApiServices shows the reason (e.g. the plan's audio limit).
    } finally {
      if (_uploads[key] == upload) {
        _uploads.remove(key);
        if (_isOpen(day)) uploading.value = null;
      }
      // The other tabs hear about it once, not for every photo.
      if (changed) savedCount.value++;
      if (deleteAfter) {
        for (final file in files) {
          try {
            if (await file.exists()) await file.delete();
          } catch (_) {}
        }
      }
    }
  }

  Future<void> removeMedia(MediaModel item) async {
    final session = _editorSession;
    final confirmed = await AppDialog.confirm(
      title: MemoriesStrings.get('remove_title'),
      message: MemoriesStrings.get('remove_body', {
        'kind': MemoriesStrings.get('remove_kind_${item.kind}'),
      }),
      confirmLabel: MemoriesStrings.get('remove_confirm'),
      cancelLabel: MemoriesStrings.get('delete_keep'),
      destructive: true,
    );
    if (!confirmed || session != _editorSession) return;
    try {
      final entry = await _api.deleteMedia(item.id);
      if (session == _editorSession) {
        media.assignAll(entry.media);
        isNewMemory.value = entry.isEmpty;
      }
      _upsert(entry);
    } catch (_) {}
  }

  /// Keeps the grid in sync with the server's [answer] without a reload. A
  /// newer text may still be waiting on this phone.
  void _upsert(EntryModel answer, {bool announce = true}) => _show(
    answer.copyWith(note: NoteDrafts.latest(answer.date, answer.note)),
    announce: announce,
  );

  void _show(EntryModel entry, {bool announce = true}) {
    final index = memories.indexWhere(
      (e) => AppDate.sameDay(e.date, entry.date),
    );
    if (entry.isEmpty) {
      // Its last photo, video or recording was removed.
      if (index >= 0) memories.removeAt(index);
    } else if (index >= 0) {
      memories[index] = entry;
    } else if (_inVisibleMonth(entry.date)) {
      memories.add(entry);
      memories.sort((a, b) => b.date.compareTo(a.date));
    }
    if (announce) savedCount.value++;
  }

  /// Bumped after every save / upload / removal (Home listens to refresh).
  final RxInt savedCount = 0.obs;

  @override
  void onClose() {
    _editorSession++;
    _autosave?.cancel();
    _retry?.cancel();
    _languageWorker?.dispose();
    _onlineWorker?.dispose();
    _lifecycle?.dispose();
    noteController.dispose();
    noteFocusNode.dispose();
    super.onClose();
  }
}
