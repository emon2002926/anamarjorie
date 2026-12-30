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
import '../../../core/widgets/dialogs/app_action_sheet.dart';
import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/memories_controller.dart';
import '../widgets/media_tray.dart';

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
            previewUrl: controller.backgroundPreviewUrl.value,
            // The client wants the whole picture on every phone: of another
            // shape than the screen it is stretched, never cut off.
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
          // While writing they make room for the keyboard.
          bottomNavigationBar: keyboardOpen
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const MediaTray(),
                    SizedBox(height: context.h(8)),
                    const _MediaToolbar(),
                  ],
                ),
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
                                child: _WritingArea(minHeight: box.maxHeight),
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
        Obx(
          () => controller.isDeleting.value
              ? const _Deleting()
              : const SizedBox.shrink(),
        ),
      ],
    );
    return Obx(
      () => PopScope(
        // Leaving is always safe: the text is saved, or kept on this phone.
        // Only a wiped page asks whether the memory should go. The phone's
        // back button closes "My Media" first.
        canPop:
            !controller.pageEmptied &&
            !controller.isDeleting.value &&
            !controller.mediaOpen.value,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (controller.mediaOpen.value && !controller.isDeleting.value) {
            controller.showMedia(open: false);
          } else {
            controller.askAboutEmptyPage();
          }
        },
        child: page,
      ),
    );
  }
}

/// Over the page while the memory is deleted: every file takes its own request,
/// and nothing may be added or written meanwhile.
class _Deleting extends StatelessWidget {
  const _Deleting();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black26,
      child: Center(
        child: Material(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(context.w(18)),
          child: Padding(
            padding: EdgeInsets.all(context.w(20)),
            child: Semantics(
              liveRegion: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                  SizedBox(width: context.w(14)),
                  Flexible(
                    child: Text(
                      MemoriesStrings.get('deleting'),
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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

/// The note. A tap anywhere on the paper below it goes on writing.
class _WritingArea extends GetView<MemoriesController> {
  const _WritingArea({required this.minHeight});

  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: controller.tapPaper,
      child: Container(
        constraints: BoxConstraints(minHeight: minHeight),
        padding: EdgeInsets.symmetric(horizontal: context.w(26)),
        alignment: Alignment.topCenter,
        child: Obx(
          () => TextField(
            controller: controller.noteController,
            focusNode: controller.noteFocusNode,
            readOnly: controller.noteLocked,
            maxLines: null,
            // Leaves a few empty lines to tap and write on.
            minLines: 6,
            textCapitalization: TextCapitalization.sentences,
            style: _noteStyle(context),
            strutStyle: _noteStrut(context),
            decoration: InputDecoration(
              hintText: controller.isLoadingDay.value
                  ? CommonStrings.get('loading')
                  : controller.dayFailed.value
                  ? null
                  : MemoriesStrings.get('detail_hint'),
              hintStyle: _noteStyle(
                context,
              ).copyWith(color: AppColors.textSecondary),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ),
    );
  }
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
          _ when used > max => '$used',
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

/// Back, the child and the day with where its text is, and the menu.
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
          // The arrow leaves the page even with "My Media" open, unless there
          // is a question to ask first.
          AppBackButton(
            onTap: () => controller.mediaOpen.value && !controller.pageEmptied
                ? Navigator.of(context).pop()
                : Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.w(8)),
              child: Column(
                children: [
                  Obx(
                    () => Text(
                      controller
                              .childWith(controller.editing.value.childId)
                              ?.name ??
                          '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Obx(
                      () => Text(
                        AppDate.friendly(
                          controller.editing.value.day,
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

  void _showMenu(BuildContext context) => showAppActionSheet(context, [
    AppAction(
      icon: Icons.undo_rounded,
      label: MemoriesStrings.get('undo_changes'),
      onTap: controller.canUndo ? controller.undoChanges : null,
    ),
    AppAction(
      icon: Icons.delete_outline_rounded,
      label: MemoriesStrings.get('delete_memory'),
      onTap: controller.canDelete ? controller.deleteMemory : null,
      destructive: true,
    ),
  ]);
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
