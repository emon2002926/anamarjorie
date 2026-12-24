import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/common_strings.dart';
import '../../../core/constants/strings/memories_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/buttons/app_round_button.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/memories_controller.dart';
import '../widgets/audio_player_tile.dart';
import '../widgets/photo_line.dart';
import '../widgets/upload_spinner.dart';

/// Full-screen diary page of one day. It saves itself while the user writes.
/// The background is the day's picture from the server (set in the admin
/// panel); photos added to the memory never change it. A cream wash turns it
/// into diary paper; the lines across the whole screen and the toolbar are
/// drawn by the app, so they are there on every background.
class MemoryDetailView extends GetView<MemoriesController> {
  const MemoryDetailView({super.key});

  bool _closeKeyboardOnSwipeDown(ScrollNotification notification) {
    final drag = switch (notification) {
      ScrollUpdateNotification(:final dragDetails) => dragDetails,
      OverscrollNotification(:final dragDetails) => dragDetails,
      _ => null,
    };
    if ((drag?.delta.dy ?? 0) > 2) controller.closeKeyboard();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    // The background is outside the Scaffold, which shrinks for the keyboard:
    // the picture must not move or change size while writing.
    final page = Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.background),
        Obx(
          () => AppNetworkImage(
            url: controller.backgroundUrl.value,
            // The scenes are painted along the edges, and most pictures are
            // wider than a phone: stretched a little, nothing is cut off.
            fit: BoxFit.fill,
            placeholderColor: AppColors.creamDark,
          ),
        ),
        // Cream wash that turns the picture into diary paper.
        ColoredBox(color: AppColors.background.withValues(alpha: 0.66)),
        Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          // Down here, so messages appear above the buttons, not over them.
          bottomNavigationBar: keyboardOpen ? null : const _MediaToolbar(),
          // Tapping an empty part of the page closes the keyboard.
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: controller.closeKeyboard,
            child: _LinedPage(
              builder: (context, scroll, writingKey) => SafeArea(
                child: Column(
                  children: [
                    const _EditorHeader(),
                    Obx(
                      () => controller.dayFailed.value
                          ? Padding(
                              padding: EdgeInsets.fromLTRB(
                                context.w(16),
                                context.h(10),
                                context.w(16),
                                0,
                              ),
                              child: RefreshError(
                                message: MemoriesStrings.get(
                                  'detail_load_failed',
                                ),
                                onRetry: controller.retryDay,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    SizedBox(height: context.h(14)),
                    Expanded(
                      child: LayoutBuilder(
                        key: writingKey,
                        builder: (context, box) =>
                            NotificationListener<ScrollNotification>(
                              onNotification: _closeKeyboardOnSwipeDown,
                              child: SingleChildScrollView(
                                controller: scroll,
                                // Short pages must notice the swipe too.
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: _WritingArea(
                                  minHeight: box.maxHeight,
                                  keyboardOpen: keyboardOpen,
                                ),
                              ),
                            ),
                      ),
                    ),
                    if (keyboardOpen)
                      _KeyboardBar(onDone: controller.closeKeyboard),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return Obx(
      () => PopScope(
        // Leaving is always safe: the text is saved, or kept on this phone.
        // Only a wiped page asks whether the memory should go.
        canPop: !controller.pageEmptied && !controller.isDeleting.value,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.askAboutEmptyPage();
        },
        child: page,
      ),
    );
  }
}

/// Diary lines from edge to edge over the whole screen. They line up with the
/// note and move along when it scrolls.
class _LinedPage extends StatefulWidget {
  const _LinedPage({required this.builder});

  /// Gets the controller for the note's scroll view and the key for its area.
  final Widget Function(BuildContext, ScrollController, GlobalKey) builder;

  @override
  State<_LinedPage> createState() => _LinedPageState();
}

class _LinedPageState extends State<_LinedPage> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _pageKey = GlobalKey();
  final GlobalKey _writingKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Top of the first row of the note on the page.
  double _firstRowTop() {
    final page = _pageKey.currentContext?.findRenderObject();
    final writing = _writingKey.currentContext?.findRenderObject();
    if (page is! RenderBox || writing is! RenderBox) return 0;
    final top = writing.localToGlobal(Offset.zero, ancestor: page).dy;
    return top - (_scroll.hasClients ? _scroll.offset : 0);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _pageKey,
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: DiaryLinesPainter(
            pitch: _rowHeight(context),
            color: AppColors.primaryLight.withValues(alpha: 0.5),
            firstRowTop: _firstRowTop,
            scroll: _scroll,
          ),
        ),
        widget.builder(context, _scroll, _writingKey),
      ],
    );
  }
}

/// The page is ruled paper, so the handwriting sits on a fixed line pitch.
double _linePitch(BuildContext context) => context.w(30);

TextStyle _noteStyle(BuildContext context) => TextStyle(
  fontFamily: AppFonts.diary,
  fontSize: context.sp(19),
  color: AppColors.textPrimary,
);

StrutStyle _noteStrut(BuildContext context) => StrutStyle(
  fontFamily: AppFonts.diary,
  fontSize: context.sp(19),
  height: _linePitch(context) / context.sp(19),
  forceStrutHeight: true,
);

/// Height of one row of the note as really laid out: the text engine rounds it,
/// and it grows with the phone's text size. Lines spaced by anything else would
/// drift away from the writing on a long note.
double _rowHeight(BuildContext context) {
  final row = TextPainter(
    text: TextSpan(text: 'a', style: _noteStyle(context)),
    strutStyle: _noteStrut(context),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = row.height;
  row.dispose();
  return height;
}

/// Everything on the page, from top to bottom: the note, the voice memory right
/// under its last line, and the photo line. Each pushes the next one down, so
/// nothing can cover the writing. On a short page the photos rest at the bottom.
class _WritingArea extends GetView<MemoriesController> {
  const _WritingArea({required this.minHeight, required this.keyboardOpen});

  final double minHeight;

  /// The photos make room while the user writes.
  final bool keyboardOpen;

  @override
  Widget build(BuildContext context) {
    // Two rows, so the lines under the note keep their distance.
    final voiceHeight = _rowHeight(context) * 2;
    return Obx(() {
      final voices = controller.media.where((m) => m.isAudio).toList();
      final pictures = controller.media.where((m) => !m.isAudio).toList();
      final uploading = controller.uploading.value;
      final voiceComing = uploading == 'audio';
      final pictureComing = uploading != null && !voiceComing;
      final voiceRows = voices.length + (voiceComing ? 1 : 0);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: controller.tapPaper,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.w(26)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _note(context, voiceRows * voiceHeight),
                    for (final voice in voices)
                      SizedBox(
                        key: ValueKey('audio_${voice.id}'),
                        height: voiceHeight,
                        child: AudioPlayerTile(
                          id: voice.id,
                          url: voice.url,
                          onRemove: () => controller.removeMedia(voice),
                        ),
                      ),
                    if (voiceComing)
                      SizedBox(
                        height: voiceHeight,
                        child: const UploadSpinner(),
                      ),
                  ],
                ),
              ),
              if (pictures.isNotEmpty || pictureComing)
                // Kept alive, so the line stays where it was swiped to.
                Visibility(
                  visible: !keyboardOpen,
                  maintainState: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    // A tap just beside a photo is not meant for the paper.
                    onTap: () {},
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: context.h(20),
                        bottom: context.h(12),
                      ),
                      child: PhotoLine(
                        items: pictures,
                        onRemove: controller.removeMedia,
                        isUploading: pictureComing,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  /// [below] is the height of what hangs on to the last line: it stays in sight
  /// while writing.
  Widget _note(BuildContext context, double below) => TextField(
    controller: controller.noteController,
    focusNode: controller.noteFocusNode,
    readOnly: controller.noteLocked,
    maxLines: null,
    // Leaves a few empty lines to tap and write on.
    minLines: below > 0 ? 1 : 6,
    scrollPadding: EdgeInsets.fromLTRB(20, 20, 20, 20 + below),
    textCapitalization: TextCapitalization.sentences,
    style: _noteStyle(context),
    strutStyle: _noteStrut(context),
    decoration: InputDecoration(
      hintText: controller.isLoadingDay.value
          ? CommonStrings.get('loading')
          : controller.dayFailed.value
          ? null
          : MemoriesStrings.get('detail_hint'),
      hintStyle: _noteStyle(context).copyWith(color: AppColors.textSecondary),
      // A hint on two rows must not keep the voice memory away from one row.
      maintainHintSize: false,
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      isDense: true,
      contentPadding: EdgeInsets.zero,
    ),
  );
}

/// One soft line under each row of handwriting, over the whole screen.
@visibleForTesting
class DiaryLinesPainter extends CustomPainter {
  const DiaryLinesPainter({
    required this.pitch,
    required this.color,
    required this.firstRowTop,
    required ScrollController scroll,
  }) : super(repaint: scroll);

  final double pitch;
  final Color color;
  final double Function() firstRowTop;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.8;
    for (var y = (firstRowTop() - 1) % pitch; y <= size.height; y += pitch) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  // The rows also move when the layout above them changes.
  @override
  bool shouldRepaint(DiaryLinesPainter old) => true;
}

/// Sits on top of the keyboard while writing, in place of the media toolbar.
class _KeyboardBar extends StatelessWidget {
  const _KeyboardBar({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paper,
      shape: const Border(top: BorderSide(color: AppColors.cardBorder)),
      child: Align(
        alignment: Alignment.centerRight,
        heightFactor: 1,
        child: TextButton.icon(
          onPressed: onDone,
          style: TextButton.styleFrom(
            minimumSize: Size(context.w(88), context.h(44)),
            padding: EdgeInsets.symmetric(horizontal: context.w(18)),
          ),
          icon: Icon(Icons.keyboard_hide_outlined, size: context.sp(20)),
          label: Text(MemoriesStrings.get('detail_done')),
        ),
      ),
    );
  }
}

/// Photo / Video / Audio / Write, with how much of the day's plan is used.
class _MediaToolbar extends GetView<MemoriesController> {
  const _MediaToolbar();

  @override
  Widget build(BuildContext context) {
    // Distance from the bottom edge, counting the phone's own gesture bar.
    final gap = math.max(
      context.h(10),
      context.h(22) - MediaQuery.paddingOf(context).bottom,
    );
    return SafeArea(
      top: false,
      child: Container(
        margin: EdgeInsets.fromLTRB(context.w(16), 0, context.w(16), gap),
        decoration: _paperDecoration(context, radius: 22),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _media(
                  context,
                  'photo',
                  Icons.photo_camera_outlined,
                  controller.pickPhoto,
                ),
                _media(
                  context,
                  'video',
                  Icons.videocam_outlined,
                  controller.pickVideo,
                ),
                _media(
                  context,
                  'audio',
                  Icons.mic_none_rounded,
                  controller.pickAudio,
                ),
                _item(
                  context,
                  Icons.edit_outlined,
                  MemoriesStrings.get('detail_note'),
                  controller.focusNoteEditor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _media(
    BuildContext context,
    String kind,
    IconData icon,
    VoidCallback onTap,
  ) => Expanded(
    child: Obx(() {
      final max = controller.maxPerDay(kind);
      final used = controller.usedToday(kind);
      return _button(
        context,
        icon,
        MemoriesStrings.get('detail_$kind'),
        onTap,
        // Empty while the plan is not known yet.
        usage: switch (max) {
          null => '',
          0 => controller.planWith(kind),
          _ => MemoriesStrings.get('detail_used', {
            'used': '$used',
            'max': '$max',
          }),
        },
        dimmed: max == 0,
      );
    }),
  );

  Widget _item(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) => Expanded(child: _button(context, icon, label, onTap));

  Widget _button(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    String usage = '',
    bool dimmed = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Opacity(
        opacity: dimmed ? 0.6 : 1,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.w(4),
            vertical: context.h(9),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: context.sp(25), color: AppColors.primary),
              SizedBox(height: context.h(2)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: context.sp(13.5),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  usage,
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// White card with a soft shadow, so nothing under it shines through.
BoxDecoration _paperDecoration(BuildContext context, {double radius = 18}) =>
    BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(context.w(radius)),
      border: Border.all(color: AppColors.cardBorder),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryShadow.withValues(alpha: 0.12),
          blurRadius: context.w(16),
          offset: Offset(0, context.h(5)),
        ),
      ],
    );

/// Back, the day with where its text is, and the menu.
class _EditorHeader extends GetView<MemoriesController> {
  const _EditorHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.w(16),
        context.h(8),
        context.w(16),
        0,
      ),
      child: Row(
        children: [
          const AppBackButton(),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.w(8)),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Obx(
                      () => Text(
                        AppDate.friendly(
                          controller.editingDate.value,
                          short: true,
                        ),
                        style: TextStyle(
                          fontFamily: AppFonts.title,
                          fontSize: context.sp(18),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const _NoteStatusLine(),
                ],
              ),
            ),
          ),
          AppRoundButton(
            icon: Icons.more_horiz_rounded,
            tooltip: MemoriesStrings.get('detail_options'),
            onTap: () {
              controller.closeKeyboard();
              _showMenu(context);
            },
          ),
        ],
      ),
    );
  }

  void _showMenu(BuildContext context) {
    Widget action(
      IconData icon,
      String label,
      VoidCallback? onTap, {
      Color color = AppColors.textPrimary,
    }) => ListTile(
      enabled: onTap != null,
      iconColor: color,
      textColor: color,
      leading: Icon(icon),
      title: Text(
        label,
        style: TextStyle(
          fontSize: context.sp(16.5),
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () {
        Get.back();
        onTap?.call();
      },
    );
    Get.bottomSheet(
      SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              action(
                Icons.undo_rounded,
                MemoriesStrings.get('undo_changes'),
                controller.canUndo ? controller.undoChanges : null,
              ),
              action(
                Icons.delete_outline_rounded,
                MemoriesStrings.get('delete_memory'),
                controller.canDelete ? controller.deleteMemory : null,
                color: AppColors.error,
              ),
            ],
          ),
        ),
      ),
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }
}

/// "Saving…", "Saved" or "Kept on this phone" under the date.
class _NoteStatusLine extends GetView<MemoriesController> {
  const _NoteStatusLine();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final (icon, label) = switch (controller.noteStatus.value) {
        // Keeps its height, so the page does not jump at the first letter.
        NoteStatus.none => (null, ' '),
        NoteStatus.saving => (Icons.cloud_upload_outlined, 'status_saving'),
        NoteStatus.saved => (Icons.cloud_done_outlined, 'status_saved'),
        NoteStatus.kept => (Icons.phone_android_rounded, 'status_kept'),
      };
      return Semantics(
        liveRegion: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: context.sp(15), color: AppColors.primary),
              SizedBox(width: context.w(4)),
            ],
            Flexible(
              child: Text(
                icon == null ? label : MemoriesStrings.get(label),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(13.5),
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
