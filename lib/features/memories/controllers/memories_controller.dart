import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/language_controller.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/services/api/services/api_services.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/storage_service.dart';
import '../../../core/widgets/dialogs/app_dialog.dart';
import '../../../core/widgets/snakbar/custom_snackbar.dart';
import '../../../routes/app_routes.dart';
import '../../favorite/controllers/favorite_controller.dart';
import '../../auth/models/plan_model.dart';
import '../../auth/models/user_model.dart';
import '../../favorite/data/favorite_api.dart';
import '../../more/controllers/more_controller.dart';
import '../data/memories_api.dart';
import '../data/note_drafts.dart';
import '../models/day_model.dart';
import '../models/diary_page.dart';
import '../models/media_places.dart';
import '../services/phone_screen.dart';
import '../services/video_length.dart';
import '../services/video_shrinker.dart';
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

/// Files of one kind on their way to one page.
class _Upload {
  _Upload(this.kind);

  /// photo / video / audio
  final String kind;

  /// The memory was deleted.
  bool cancelled = false;

  /// A video that is made smaller before it is sent.
  bool shrinking = false;
}

/// Manages the diary of one child (one month at a time, with a calendar to jump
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

  // ── The diary of a child ────────────────────────────────────────────────

  /// Whose diary is open; null before the first one.
  final RxnInt childId = RxnInt();

  /// The child of the open diary, with a changed name or photo right away.
  ChildModel? get child => childWith(childId.value);

  ChildModel? childWith(int? id) =>
      _children?.firstWhereOrNull((child) => child.id == id);

  /// Null while the account is not known.
  List<ChildModel>? get _children => _account?.user.value?.children;

  MoreController? get _account =>
      Get.isRegistered<MoreController>() ? Get.find<MoreController>() : null;

  /// Opens the diary of a child at this month. With [replace] it takes the place
  /// of the page that is open.
  void openDiary(int id, {bool replace = false}) {
    if (childId.value != id) {
      childId.value = id;
      memories.clear();
      latest.clear();
    }
    calendarOpen.value = false;
    loadMonth(AppDate.today());
    if (replace) {
      Get.offNamed(AppRoutes.memories);
    } else {
      Get.toNamed(AppRoutes.memories);
    }
  }

  static const _listKey = 'memories_as_list';

  /// The memories below each other instead of in a grid. Remembered.
  late final RxBool asList = (StorageService.read<bool>(_listKey) ?? false).obs;

  void showAsList(bool value) {
    asList.value = value;
    StorageService.write(_listKey, value);
  }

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

  // ── This week ───────────────────────────────────────────────────────────

  /// The last memories of the child by day (yyyy-MM-dd), for the week.
  final RxMap<String, EntryModel> latest = <String, EntryModel>{}.obs;

  /// Monday to Sunday.
  List<DateTime> get week {
    final today = AppDate.today();
    final monday = today.day - today.weekday + 1;
    return [
      for (var i = 0; i < 7; i++) DateTime(today.year, today.month, monday + i),
    ];
  }

  bool isWritten(DateTime day) =>
      latest.containsKey(AppDate.iso(day)) ||
      switch (childId.value) {
        final id? => NoteDrafts.of(DiaryPage(id, day)) != null,
        null => false,
      };

  void openDay(DateTime day) =>
      openMemoryDetail(entry: latest[AppDate.iso(day)], date: day);

  /// Without it the week only misses its ticks, so a problem is not shown.
  Future<void> _loadLatest(int id) async {
    try {
      final entries = await _api.fetchLatest(id);
      if (id != childId.value) return;
      latest.assignAll({for (final e in entries) AppDate.iso(e.date): e});
    } catch (_) {}
  }

  // ── Page of one day ─────────────────────────────────────────────────────
  final TextEditingController noteController = TextEditingController();
  final FocusNode noteFocusNode = FocusNode();

  /// The page that is open, or was open last.
  final Rx<DiaryPage> editing = DiaryPage(0, AppDate.today()).obs;

  /// The day's diary page, always from the server; the user's photos never
  /// change it.
  final RxString backgroundUrl = ''.obs;

  /// A small copy of it, shown until the sharp one is there.
  final RxString backgroundPreviewUrl = ''.obs;

  final RxList<MediaModel> media = <MediaModel>[].obs;
  final RxBool isLoadingDay = false.obs;
  final RxBool dayFailed = false.obs;

  /// Until the open day has loaded, its saved note is unknown: writing or
  /// saving now could replace it. While it is being deleted, writing would
  /// bring it back.
  bool get noteLocked =>
      isLoadingDay.value || dayFailed.value || isDeleting.value;

  /// The kind of file (photo / video / audio) on its way to the server.
  final RxnString uploading = RxnString();
  bool get isUploading => uploading.value != null;

  /// A video of the open page is being made smaller before it is sent.
  final RxBool isShrinking = false.obs;

  /// "My Media" under the page is open, and which kind of files it shows.
  final RxBool mediaOpen = false.obs;
  final RxString mediaKind = 'photo'.obs;

  void showMedia({bool open = true, String? kind}) {
    mediaOpen.value = open;
    if (kind != null) mediaKind.value = kind;
  }

  final RxBool isDeleting = false.obs;
  final Rx<NoteStatus> noteStatus = NoteStatus.none.obs;

  /// True when the open day has no saved memory yet.
  final RxBool isNewMemory = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Backgrounds differ per language, so reload when it changes.
    _languageWorker = ever<String>(
      Get.find<LanguageController>().code,
      (_) => loadMonth(),
    );
    // Notes that could not be sent before: now, when the connection is back,
    // and when the app is opened again.
    sendDrafts();
    if (Get.isRegistered<MoreController>()) {
      final account = Get.find<MoreController>().user;
      void adopt(UserModel? user) {
        final first = user?.children.firstOrNull;
        if (first == null) return;
        NoteDrafts.giveToFirstChild(first.id);
        sendDrafts();
        _keepCopies([for (final child in user!.children) child.id]);
      }

      adopt(account.value);
      _accountWorker = ever(account, adopt);
    }
    _onlineWorker = ever<bool>(Get.find<ApiServices>().offline, (offline) {
      if (!offline) sendDrafts();
    });
    _lifecycle = AppLifecycleListener(onHide: saveNow, onResume: sendDrafts);
  }

  Worker? _languageWorker;
  Worker? _accountWorker;
  Worker? _onlineWorker;
  AppLifecycleListener? _lifecycle;

  int _monthRequest = 0;

  Future<void> loadMonth([DateTime? month]) async {
    final id = childId.value;
    if (id == null) return; // No diary was opened yet.
    final request = ++_monthRequest;
    _loadLatest(id);
    if (month != null &&
        (month.year != visibleMonth.value.year ||
            month.month != visibleMonth.value.month)) {
      visibleMonth.value = DateTime(month.year, month.month);
      memories.clear();
    }
    isLoading.value = true;
    loadFailed.value = false;
    try {
      final entries = await _api.fetchMonth(id, visibleMonth.value);
      if (request == _monthRequest) {
        memories.assignAll(_withDrafts(id, entries));
      }
    } catch (_) {
      if (request == _monthRequest) loadFailed.value = true;
    } finally {
      if (request == _monthRequest) isLoading.value = false;
    }
  }

  final Set<int> _copied = {};

  /// Loads this month of every diary once, so that each of them opens without a
  /// connection too.
  Future<void> _keepCopies(List<int> children) async {
    for (final id in children.where(_copied.add).toList()) {
      try {
        await _api.fetchMonth(id, AppDate.today());
        await _api.fetchLatest(id);
      } catch (_) {
        _copied.remove(id);
      }
    }
  }

  /// The month as the user knows it, with the texts still waiting to be sent.
  List<EntryModel> _withDrafts(int id, List<EntryModel> entries) {
    final drafts = [
      for (final draft in NoteDrafts.all())
        if (draft.page.childId == id && _inVisibleMonth(draft.page.day)) draft,
    ];
    if (drafts.isEmpty) return entries;
    final days = {for (final entry in entries) entry.date: entry};
    for (final draft in drafts) {
      final entry = days[draft.page.day] ?? _unsent(draft.page);
      days[draft.page.day] = entry.copyWith(note: draft.note);
    }
    return days.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  /// A memory that is only on this phone so far.
  EntryModel _unsent(DiaryPage page) =>
      EntryModel(id: 0, date: page.day, childId: page.childId);

  bool _inVisibleMonth(DateTime day) =>
      day.year == visibleMonth.value.year &&
      day.month == visibleMonth.value.month;

  /// Heart on a memory card: saves / removes the memory in Favorites.
  /// Updates the card right away and rolls back if the request fails.
  Future<void> toggleFavorite(EntryModel entry) async {
    final id = childId.value;
    final known = memories.firstWhereOrNull(
      (e) => AppDate.sameDay(e.date, entry.date),
    );
    if (id == null || known == null) return;
    final favorite = !known.isFavorite;
    setFavoriteFlag(id, entry.date, favorite);
    try {
      await _favoriteApi.setFavorite(entry.date, favorite, childId: id);
      if (Get.isRegistered<FavoriteController>()) {
        Get.find<FavoriteController>().loadFavorites();
      }
    } catch (_) {
      setFavoriteFlag(id, entry.date, !favorite);
    }
  }

  /// Keeps the grid's hearts in sync when Favorites changes one.
  void setFavoriteFlag(int id, DateTime date, bool favorite) {
    if (id != childId.value) return;
    final i = memories.indexWhere((e) => AppDate.sameDay(e.date, date));
    if (i >= 0) memories[i] = memories[i].copyWith(isFavorite: favorite);
  }

  // ── Opening and closing a page ──────────────────────────────────────────

  /// Changes with every page, so late answers never land on the next one.
  int _editorSession = 0;
  bool _editorOpen = false;

  bool _isOpen(DiaryPage page) => _editorOpen && editing.value == page;

  /// The open page's note as it is on the server.
  final RxString _savedNote = ''.obs;

  /// The note when the page was opened, for "Undo changes".
  String _openedNote = '';
  bool _isFavorite = false;

  /// The page was opened without a connection, from the copy on this phone.
  bool _openedFromCopy = false;

  /// Opens the page of [entry], or of [date] (default: today), in the open
  /// diary or in the one of [childId].
  void openMemoryDetail({EntryModel? entry, DateTime? date, int? childId}) {
    final id = childId ?? this.childId.value;
    if (id == null) return;
    final page = DiaryPage(id, entry?.date ?? date ?? AppDate.today());
    final session = ++_editorSession;
    _editorOpen = true;
    _autosave?.cancel();
    uploading.value = _uploads[page]?.kind;
    isShrinking.value = _uploads[page]?.shrinking ?? false;
    showMedia(open: false, kind: uploading.value ?? 'photo');
    isDeleting.value = false;
    // Locked first: what follows is shown, not typed.
    isLoadingDay.value = true;
    dayFailed.value = false;
    editing.value = page;
    isNewMemory.value = entry == null;
    noteStatus.value = NoteStatus.none;
    _savedNote.value = entry?.note ?? '';
    noteController.text = NoteDrafts.latest(page, _savedNote.value);
    media.assignAll(entry?.media ?? const []);
    backgroundPreviewUrl.value = entry?.backgroundPreviewUrl ?? '';
    backgroundUrl.value = entry?.backgroundUrl ?? '';
    Get.toNamed(AppRoutes.memoryDetail)?.whenComplete(() {
      if (_editorSession != session) return;
      _editorSession++;
      _editorOpen = false;
      _sendAfterLeaving(page);
    });
    _loadDay(page, session);
  }

  Future<void> _loadDay(DiaryPage page, int session) async {
    isLoadingDay.value = true;
    dayFailed.value = false;
    try {
      final result = await _api.fetchDay(page, silent: true);
      if (session != _editorSession) return;
      backgroundPreviewUrl.value = result.previewUrl ?? '';
      backgroundUrl.value = result.backgroundUrl;
      final entry = result.entry;
      final draft = NoteDrafts.of(page);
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
        NoteDrafts.remove(page);
        _showSettledStatus();
      } else {
        // Text of an earlier visit that never reached the server.
        NoteDrafts.save(page, _openedNote.trim(), base: server);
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
    await _loadDay(editing.value, _editorSession);
  }

  /// The page is closed at once; what was typed last is sent meanwhile.
  Future<void> _sendAfterLeaving(DiaryPage page) async {
    _autosave?.cancel();
    final changed = _savedWhileOpen;
    _savedWhileOpen = false;
    final draft = NoteDrafts.of(page);
    if (draft == null) {
      if (changed) savedCount.value++;
      return;
    }
    if (await _send(page)) return;
    final known = page.childId != childId.value
        ? null
        : memories.firstWhereOrNull((e) => AppDate.sameDay(e.date, page.day));
    _show(page, (known ?? _unsent(page)).copyWith(note: draft.note));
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
    final page = editing.value;
    final settled = note == _savedNote.value.trim() && _sending != page;
    if (settled || pageEmptied) {
      // Same as on the server, or wiped: that is only sent after asking.
      NoteDrafts.remove(page);
      _showSettledStatus();
      return;
    }
    NoteDrafts.save(page, note, base: _savedNote.value);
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
    if (_editorOpen && !noteLocked) await _send(editing.value);
  }

  Future<bool> _queue = Future.value(true);

  /// The page whose note is on its way right now.
  DiaryPage? _sending;

  /// Notes were saved while their page was open; the other tabs hear about it
  /// once, when it closes.
  bool _savedWhileOpen = false;

  /// Sends the draft of [page] after the ones before it, always with its newest
  /// text, so an older text can never replace a newer one. False when it could
  /// not be sent: the draft stays and is sent later.
  ///
  /// With [compare], the day may have changed on another phone since the draft
  /// was written, so its text is looked up first.
  Future<bool> _send(DiaryPage page, {bool compare = false}) =>
      _queue = _queue.then(
        (_) => _sendDraft(page, compare || _isOpen(page) && _openedFromCopy),
      );

  Future<bool> _sendDraft(DiaryPage page, bool compare) async {
    final draft = NoteDrafts.of(page);
    if (draft == null) return true;
    _sending = page;
    try {
      var elsewhere = draft.base;
      if (compare) {
        final server = await _api.fetchDay(page, silent: true);
        elsewhere = server.entry?.note ?? '';
      }
      final note = draft.mergedWith(elsewhere);
      final entry = await _api.saveNote(page, note);
      final newer = NoteDrafts.of(page);
      if (newer == null || newer.note == draft.note) {
        NoteDrafts.remove(page);
      } else {
        NoteDrafts.save(page, newer.note, base: note);
      }
      if (_isOpen(page)) {
        _savedNote.value = note;
        _openedFromCopy = false;
        _savedWhileOpen = true;
        isNewMemory.value = false;
        if (note != draft.note) {
          // The page gets the text from the other phone too.
          noteController.text = NoteDraft(
            page: page,
            note: noteController.text.trim(),
            base: draft.base,
          ).mergedWith(elsewhere);
        }
        if (noteController.text.trim() == note) _showSettledStatus();
      }
      _upsert(page, entry, announce: !_isOpen(page));
      if (NoteDrafts.isEmpty) _retry?.cancel();
      return true;
    } catch (_) {
      if (isClosed) return false; // Signed out: sent after the next sign-in.
      if (_isOpen(page)) noteStatus.value = NoteStatus.kept;
      _retry?.cancel();
      _retry = Timer(retryDelay, sendDrafts);
      return false;
    } finally {
      _sending = null;
    }
  }

  /// Sends every note that is still only on this phone.
  Future<void> sendDrafts() async {
    _retry?.cancel();
    for (final NoteDraft(:page) in NoteDrafts.all()) {
      // Not before the children are known. One can be missing: removed on another
      // phone, and its diary with it.
      if (Get.isRegistered<MoreController>() &&
          childWith(page.childId) == null) {
        continue;
      }
      if (_isOpen(page) && noteLocked) continue; // Sent once it has loaded.
      if (!await _send(page, compare: !_isOpen(page))) return;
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
        'date': AppDate.long(editing.value.day),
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
    final page = editing.value;
    isDeleting.value = true;
    noteFocusNode.unfocus();
    _autosave?.cancel();
    NoteDrafts.remove(page);
    _uploads.remove(page)?.cancelled = true;
    try {
      await _queue; // A text still on its way must not bring the day back.
      var left = await _api.saveNote(page, '');
      for (final item in media.toList()) {
        left = await _api.deleteMedia(item.id);
        _account?.showStorage(left.storage);
      }
      if (_isFavorite) {
        // Only the heart of a page that no longer exists: not worth an error.
        await _favoriteApi
            .setFavorite(page.day, false, childId: page.childId)
            .catchError((_) {});
      }
      if (session != _editorSession) return;
      _savedNote.value = '';
      media.clear();
      noteController.clear();
      isDeleting.value = false;
      _upsert(page, left);
      Get.back();
      CustomSnackBar.success(MemoriesStrings.get('delete_done'));
    } catch (_) {
      if (session != _editorSession) return;
      isDeleting.value = false;
      CustomSnackBar.error(MemoriesStrings.get('delete_failed'));
      await _loadDay(page, session); // Shows what is still there.
    }
  }

  // ── Photos, videos and recordings ───────────────────────────────────────

  /// The biggest file the server takes (MAX_UPLOAD_SIZE_MB).
  static const maxUploadMb = 100;

  /// As many photos as the day has room for; one while the plan is not known.
  Future<void> pickPhoto() async {
    if (_cannotAdd() || _limitReached('photo')) return;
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
    if (photos.length > room) explainLimit('photo');
    await _upload('photo', [
      for (final photo in photos.take(room)) File(photo.path),
    ], session);
  }

  Future<void> pickVideo() async {
    if (_cannotAdd() || _limitReached('video')) return;
    final session = _editorSession;
    final video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video == null || session != _editorSession) return;
    final file = File(video.path);
    // Reading how long it is can take a moment: say so at once.
    uploading.value = 'video';
    isShrinking.value = true;
    final length = await VideoLength.of(file);
    if (session != _editorSession) return;
    uploading.value = null;
    isShrinking.value = false;
    final most = _account?.currentPlan.maxVideoSeconds;
    if (length != null &&
        most != null &&
        length > Duration(seconds: most) + _lengthTolerance) {
      _explainLength(length, most);
      return;
    }
    await _upload('video', [file], session, length: length);
  }

  /// As much longer as the server accepts: phones stop a moment late.
  static const _lengthTolerance = Duration(seconds: 2);

  void _explainLength(Duration length, int most) {
    final account = Get.find<MoreController>();
    account.explainLimit(
      MemoriesStrings.get(
        most == 60 ? 'video_too_long_one' : 'video_too_long_many',
        {
          'length': formatAudioDuration(length),
          'plan': account.currentPlan.localizedName,
          'n': '${most ~/ 60}',
        },
      ),
      account.planWithLonger('video'),
    );
  }

  /// Records a voice memory in a bottom sheet, then uploads it. It can't be made
  /// again, so it stays on this phone until it is sent or the user lets it go.
  Future<void> pickAudio() async {
    if (_cannotAdd() || _limitReached('audio')) return;
    // Not after ten minutes of talking.
    final seconds = _account?.currentPlan.maxAudioSeconds ?? kMaxAudioSeconds;
    if (!_fits(seconds * _audioBytesPerSecond)) return;
    final session = _editorSession;
    final page = editing.value;
    final recording = await showAudioRecorderSheet(maxSeconds: seconds);
    if (recording == null) return;
    var sent = await _upload(
      'audio',
      [recording.file],
      session,
      length: recording.length,
    );
    while (!sent && !isClosed && await _askToSendAgain(page)) {
      sent = await _upload(
        'audio',
        [recording.file],
        null,
        page: page,
        length: recording.length,
      );
    }
    try {
      if (await recording.file.exists()) await recording.file.delete();
    } catch (_) {}
  }

  /// A little more than RecordVoiceRecorder makes.
  static const _audioBytesPerSecond = 13000;

  /// Whether the user's storage has room for a file of [bytes].
  bool _fits(int bytes) => _account?.hasStorageFor(bytes) ?? true;

  Future<bool> _askToSendAgain(DiaryPage page) => AppDialog.confirm(
    title: MemoriesStrings.get('audio_not_sent_title'),
    message: MemoriesStrings.get('audio_not_sent_body', {
      'date': AppDate.long(page.day),
    }),
    confirmLabel: MemoriesStrings.get('audio_not_sent_retry'),
    cancelLabel: MemoriesStrings.get('delete_confirm'),
    dismissible: false,
  );

  /// How many files of [kind] the plan allows per day; null while the plan is
  /// not known.
  int? maxPerDay(String kind) => _account?.user.value?.plan.maxPerDay(kind);

  int usedToday(String kind) => media.where((m) => m.kind == kind).length;

  /// "1/5": how much of the day's plan is used. Null when the plan has none of
  /// [kind], and only the number of files while the plan is not known or has
  /// become smaller than what is there.
  String? usage(String kind) {
    final used = usedToday(kind);
    final max = maxPerDay(kind);
    if (max == 0 && used == 0) return null;
    return max == null || used > max ? '$used' : '$used/$max';
  }

  /// What the page shows for [kind] beside the files.
  MediaPlaces placesFor(String kind) => MediaPlaces(
    used: usedToday(kind),
    limit: maxPerDay(kind),
    bigger: _account?.planWithMore(kind)?.maxPerDay(kind),
  );

  /// The plan to offer to who has the free one: the first with more files of
  /// [kind]. Null for everybody else, and while the plan is not known.
  PlanModel? upgradeFor(String kind) {
    final account = _account;
    final plan = account?.user.value?.plan;
    return plan != null && plan.isFree ? account!.planWithMore(kind) : null;
  }

  /// Opens the Subscription page with [plan] selected.
  void openPlans(PlanModel plan) =>
      Get.find<MoreController>().openSubscription(plan: plan);

  /// Adds a file of [kind].
  Future<void> pick(String kind) => switch (kind) {
    'video' => pickVideo(),
    'audio' => pickAudio(),
    _ => pickPhoto(),
  };

  bool isFull(String kind) {
    final limit = maxPerDay(kind);
    return limit != null && usedToday(kind) >= limit;
  }

  /// The name of the first plan that includes [kind], for a button the user's
  /// own plan leaves out.
  String planWith(String kind) =>
      Get.find<MoreController>().planWithMore(kind)?.localizedName ?? '';

  /// Says why a tap on Photo, Video or Audio can't add anything right now.
  bool _cannotAdd() {
    if (dayFailed.value) {
      CustomSnackBar.warning(MemoriesStrings.get('detail_load_failed'));
    } else if (noteLocked) {
      CustomSnackBar.info(MemoriesStrings.get('day_still_loading'));
    } else if (isUploading) {
      CustomSnackBar.info(MemoriesStrings.get('media_still_adding'));
    } else {
      return false;
    }
    return true;
  }

  /// Tells the user before they choose a file that their plan has no room for
  /// another [kind] today. The server still has the last word.
  bool _limitReached(String kind) {
    if (isFull(kind)) {
      explainLimit(kind);
      return true;
    }
    return !_fits(1);
  }

  /// What the user's plan includes, with the way to a bigger one if there is.
  void explainLimit(String kind) {
    final more = Get.find<MoreController>();
    final limit = more.currentPlan.maxPerDay(kind);
    final amount = switch (limit) {
      0 => 'none',
      1 => 'one',
      _ => 'many',
    };
    more.explainLimit(
      MemoriesStrings.get('limit_${amount}_$kind', {
        'plan': more.currentPlan.localizedName,
        'n': '$limit',
      }),
      more.planWithMore(kind),
    );
  }

  /// Files on their way: they belong to the page they were added to, also when it
  /// is closed or opened again meanwhile.
  final Map<DiaryPage, _Upload> _uploads = {};

  /// Sends [files] one after the other to the open page, or to [page]. Each is
  /// shown as soon as it is saved; when one fails, the ones before it stay. False
  /// when something could not be sent.
  Future<bool> _upload(
    String kind,
    List<File> files,
    int? session, {
    DiaryPage? page,
    Duration? length,
  }) async {
    if (session != null && session != _editorSession) return false;
    final target = page ?? editing.value;
    if (_uploads.containsKey(target)) return false;
    final upload = _uploads[target] = _Upload(kind);
    if (_isOpen(target)) {
      uploading.value = kind;
      mediaKind.value = kind;
    }
    var changed = false;
    try {
      if (kind == 'video') PhoneScreen.keepOn(true);
      for (final original in files) {
        final file = kind == 'video'
            ? await _shrink(original, length, target, upload)
            : original;
        if (upload.cancelled) return true;
        if (!_canBeSent(file)) return false;
        final entry = await _api.addMedia(
          target,
          kind: kind,
          file: file,
          length: length,
        );
        if (file != original) file.delete().ignore();
        changed = true;
        if (upload.cancelled) {
          // The memory was deleted meanwhile: this file must not bring it back.
          final late = entry.media.map((m) => m.id).reduce(math.max);
          _upsert(target, await _api.deleteMedia(late), announce: false);
          return true;
        }
        _account?.showStorage(entry.storage);
        if (_isOpen(target)) {
          media.assignAll(entry.media);
          isNewMemory.value = false;
        }
        _upsert(target, entry, announce: false);
      }
      return true;
    } catch (_) {
      // ApiServices shows the reason (e.g. the plan's audio limit).
      return upload.cancelled;
    } finally {
      if (kind == 'video') PhoneScreen.keepOn(false);
      if (_uploads[target] == upload) {
        _uploads.remove(target);
        if (_isOpen(target)) uploading.value = null;
      }
      // The other tabs hear about it once, not for every photo.
      if (changed) savedCount.value++;
    }
  }

  Future<File> _shrink(
    File video,
    Duration? length,
    DiaryPage page,
    _Upload upload,
  ) async {
    void show(bool shrinking) {
      upload.shrinking = shrinking;
      if (_isOpen(page)) isShrinking.value = shrinking;
    }

    show(true);
    final file = await VideoShrinker.shrink(video, length);
    show(false);
    return file;
  }

  /// Said now, not after minutes of sending a file the server refuses.
  bool _canBeSent(File file) {
    final int bytes;
    try {
      bytes = file.lengthSync();
    } on FileSystemException {
      return true; // Sending it tells what is wrong.
    }
    if (bytes <= maxUploadMb * 1024 * 1024) return _fits(bytes);
    CustomSnackBar.warning(
      MemoriesStrings.get('video_too_big', {'mb': '$maxUploadMb'}),
    );
    return false;
  }

  Future<void> removeMedia(MediaModel item) async {
    final session = _editorSession;
    final page = editing.value;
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
      _account?.showStorage(entry.storage);
      if (session == _editorSession) {
        media.assignAll(entry.media);
        isNewMemory.value = entry.isEmpty;
      }
      _upsert(page, entry);
    } catch (_) {}
  }

  /// Keeps the diary in sync with the server's [answer] without a reload. A
  /// newer text may still be waiting on this phone.
  void _upsert(DiaryPage page, EntryModel answer, {bool announce = true}) =>
      _show(
        page,
        answer.copyWith(note: NoteDrafts.latest(page, answer.note)),
        announce: announce,
      );

  void _show(DiaryPage page, EntryModel entry, {bool announce = true}) {
    if (page.childId == childId.value) {
      final index = memories.indexWhere(
        (e) => AppDate.sameDay(e.date, page.day),
      );
      if (entry.isEmpty) {
        // Its last photo, video or recording was removed.
        if (index >= 0) memories.removeAt(index);
        latest.remove(AppDate.iso(page.day));
      } else {
        if (index >= 0) {
          memories[index] = entry;
        } else if (_inVisibleMonth(page.day)) {
          memories.add(entry);
          memories.sort((a, b) => b.date.compareTo(a.date));
        }
        latest[AppDate.iso(page.day)] = entry;
      }
    }
    if (announce) savedCount.value++;
  }

  /// Bumped after every save / upload / removal (Favorites listens to refresh).
  final RxInt savedCount = 0.obs;

  @override
  void onClose() {
    _editorSession++;
    _autosave?.cancel();
    _retry?.cancel();
    _languageWorker?.dispose();
    _accountWorker?.dispose();
    _onlineWorker?.dispose();
    _lifecycle?.dispose();
    noteController.dispose();
    noteFocusNode.dispose();
    super.onClose();
  }
}
