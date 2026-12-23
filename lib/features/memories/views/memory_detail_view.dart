import 'dart:math' as math;

import 'package:flutter/gestures.dart';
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
import '../models/day_model.dart';
import '../widgets/audio_player_tile.dart';
import '../widgets/remove_badge.dart';
import '../widgets/video_player_page.dart';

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

/// The note with its audio, photo and video cards. The cards start under the
/// note and can be dragged anywhere on the page, but never over the writing.
class _WritingArea extends StatefulWidget {
  const _WritingArea({required this.minHeight});

  final double minHeight;

  @override
  State<_WritingArea> createState() => _WritingAreaState();
}

class _WritingAreaState extends State<_WritingArea> {
  final MemoriesController controller = Get.find<MemoriesController>();
  final GlobalKey _paperKey = GlobalKey();

  /// Keep a drag going (and a voice memory playing) when a card leaves the
  /// column for the page.
  final Map<String, GlobalKey> _cardKeys = {
    'audio': GlobalKey(),
    'photo': GlobalKey(),
    'video': GlobalKey(),
  };

  /// The card with the day's [kind] of media; null when there is none.
  Widget? _card(String kind, List<MediaModel> media, double noteHeight) {
    final items = media.where((m) => m.kind == kind).toList();
    if (items.isEmpty) return null;
    return _MovableCard(
      key: _cardKeys[kind],
      paperKey: _paperKey,
      top: noteHeight,
      onMoved: (position) => controller.moveCard(kind, position),
      onDropped: () => controller.saveCardPosition(kind),
      child: switch (kind) {
        'audio' => _AudioCard(audio: items, onRemove: controller.removeMedia),
        'video' => _VideosCard(videos: items, onRemove: controller.removeMedia),
        _ => _PhotosCard(
          photos: items,
          onRemove: controller.removeMedia,
          onAddPhoto: controller.isFull('photo') ? null : controller.pickPhoto,
        ),
      },
    );
  }

  /// Height of the rows that are written on.
  double _noteHeight(double width) {
    final text = controller.noteController.text;
    if (text.trim().isEmpty) return 0;
    final rows = TextPainter(
      text: TextSpan(text: text, style: _noteStyle(context)),
      strutStyle: _noteStrut(context),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      // The text field keeps this much room for its cursor.
    )..layout(maxWidth: math.max(0, width - 3));
    final height = rows.height;
    rows.dispose();
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final side = context.w(26);
    return LayoutBuilder(
      builder: (context, box) => ListenableBuilder(
        listenable: controller.noteController,
        builder: (context, _) {
          final noteHeight = _noteHeight(box.maxWidth - side * 2);
          return Obx(() => _page(context, side, noteHeight));
        },
      ),
    );
  }

  Widget _page(BuildContext context, double side, double noteHeight) {
    final media = controller.media.toList();
    // A card the writing has reached goes back to its place under the note.
    final positions = {
      for (final MapEntry(key: kind, value: position)
          in controller.cardPositions.entries)
        if (position.dy >= noteHeight) kind: position,
    };
    return Stack(
      key: _paperKey,
      children: [
        Container(
          constraints: BoxConstraints(minHeight: widget.minHeight),
          padding: EdgeInsets.fromLTRB(side, 0, side, context.h(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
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
              SizedBox(height: context.h(14)),
              _MediaStrip(
                cards: [
                  for (final kind in _cardKeys.keys)
                    if (!positions.containsKey(kind))
                      ?_card(kind, media, noteHeight),
                ],
                isUploading: controller.isUploading.value,
              ),
            ],
          ),
        ),
        for (final MapEntry(key: kind, value: position) in positions.entries)
          if (_card(kind, media, noteHeight) case final card?)
            Positioned.fill(
              key: ValueKey(kind),
              child: CustomSingleChildLayout(
                delegate: _CardPositionDelegate(position),
                child: card,
              ),
            ),
      ],
    );
  }
}

/// Keeps a [card] of the given size fully on the [paper], and below [top].
Offset _keepOnPaper(Offset position, Size paper, Size card, {double top = 0}) {
  final right = math.max(0.0, paper.width - card.width);
  final bottom = math.max(0.0, paper.height - card.height);
  return Offset(
    position.dx.clamp(0, right),
    position.dy.clamp(math.min(top, bottom), bottom),
  );
}

class _CardPositionDelegate extends SingleChildLayoutDelegate {
  const _CardPositionDelegate(this.position);

  final Offset position;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      _keepOnPaper(position, size, childSize);

  @override
  bool shouldRelayout(_CardPositionDelegate old) => old.position != position;
}

/// Lets a card be dragged around the paper; taps and long-presses inside the
/// card still work.
class _MovableCard extends StatefulWidget {
  const _MovableCard({
    super.key,
    required this.paperKey,
    required this.top,
    required this.onMoved,
    required this.onDropped,
    required this.child,
  });

  final GlobalKey paperKey;

  /// Where the writing ends: the card stays below it.
  final double top;
  final ValueChanged<Offset> onMoved;
  final VoidCallback onDropped;
  final Widget child;

  @override
  State<_MovableCard> createState() => _MovableCardState();
}

class _MovableCardState extends State<_MovableCard> {
  Offset _position = Offset.zero;

  RenderBox get _card => context.findRenderObject()! as RenderBox;
  RenderBox get _paper =>
      widget.paperKey.currentContext!.findRenderObject()! as RenderBox;

  void _start(DragStartDetails details) {
    _position = _card.localToGlobal(Offset.zero, ancestor: _paper);
  }

  void _update(DragUpdateDetails details) {
    _position += details.delta;
    widget.onMoved(
      _keepOnPaper(_position, _paper.size, _card.size, top: widget.top),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      // Its empty parts can be grabbed too.
      behavior: HitTestBehavior.opaque,
      gestures: {
        PanGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
              PanGestureRecognizer.new,
              (pan) => pan
                // Starts sooner than the page's own scrolling, so dragging the
                // card moves the card.
                ..gestureSettings = const DeviceGestureSettings(touchSlop: 4)
                ..onStart = _start
                ..onUpdate = _update
                ..onEnd = ((_) => widget.onDropped()),
            ),
      },
      child: widget.child,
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
          0 => MemoriesStrings.get('detail_paid'),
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

/// The cards still in their default place under the note, one below the other.
class _MediaStrip extends StatelessWidget {
  const _MediaStrip({required this.cards, required this.isUploading});

  final List<Widget> cards;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final card in cards) ...[card, SizedBox(height: context.h(12))],
        if (isUploading)
          Padding(
            padding: EdgeInsets.symmetric(vertical: context.h(6)),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }
}

/// The day's voice memories.
class _AudioCard extends StatelessWidget {
  const _AudioCard({required this.audio, required this.onRemove});

  final List<MediaModel> audio;
  final ValueChanged<MediaModel> onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.w(252),
      child: _SectionCard(
        title: MemoriesStrings.get('detail_audio'),
        child: Column(
          spacing: context.h(8),
          children: [
            for (final item in audio)
              AudioPlayerTile(
                key: ValueKey('audio_${item.id}'),
                id: item.id,
                url: item.url,
                onRemove: () => onRemove(item),
              ),
          ],
        ),
      ),
    );
  }
}

/// The day's videos, two in a row. Tap plays one.
class _VideosCard extends StatelessWidget {
  const _VideosCard({required this.videos, required this.onRemove});

  final List<MediaModel> videos;
  final ValueChanged<MediaModel> onRemove;

  @override
  Widget build(BuildContext context) {
    final columns = math.min(videos.length, 2);
    final tileWidth = context.w(112);
    final gap = context.w(8);
    return SizedBox(
      width:
          columns * tileWidth +
          (columns - 1) * gap +
          _SectionCard.sidePadding(context) * 2 +
          // The card's border, and room for rounding: the second video must
          // not move to the next row.
          2.5,
      child: _SectionCard(
        title: MemoriesStrings.get('detail_video'),
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in videos)
              GestureDetector(
                key: ValueKey('video_${item.id}'),
                onTap: () => showVideo(context, item.url),
                onLongPress: () => onRemove(item),
                child: _Removable(
                  onRemove: () => onRemove(item),
                  child: Container(
                    width: tileWidth,
                    height: context.w(74),
                    decoration: BoxDecoration(
                      color: AppColors.tint,
                      borderRadius: BorderRadius.circular(context.w(12)),
                    ),
                    child: Center(
                      child: Container(
                        width: context.w(32),
                        height: context.w(32),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: context.sp(20),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The day's photos and a button to add one.
class _PhotosCard extends StatelessWidget {
  const _PhotosCard({
    required this.photos,
    required this.onRemove,
    required this.onAddPhoto,
  });

  final List<MediaModel> photos;
  final ValueChanged<MediaModel> onRemove;

  /// Null when the plan has no room for another photo today.
  final VoidCallback? onAddPhoto;

  static const int _visiblePhotos = 2;

  @override
  Widget build(BuildContext context) {
    final shown = photos.take(_visiblePhotos).toList();
    final thumbWidth = context.w(78);
    final gap = context.w(8);
    final addWidth = context.w(66);
    final width =
        shown.length * thumbWidth +
        (shown.length - 1) * gap +
        (onAddPhoto == null ? 0 : gap + addWidth) +
        _SectionCard.sidePadding(context) * 2 +
        2;
    return SizedBox(
      // Only as wide as what is in it, but the title always fits.
      width: math.max(width, context.w(132)),
      child: _SectionCard(
        title: MemoriesStrings.get('detail_photos'),
        onViewAll: photos.length > _visiblePhotos
            ? () => _showAllPhotos(context, photos)
            : null,
        child: Row(
          children: [
            for (final (i, item) in shown.indexed) ...[
              if (i > 0) SizedBox(width: gap),
              SizedBox(
                width: thumbWidth,
                child: _PhotoThumb(item: item, onRemove: onRemove),
              ),
            ],
            if (onAddPhoto != null) ...[
              SizedBox(width: gap),
              SizedBox(
                width: addWidth,
                child: InkWell(
                  onTap: onAddPhoto,
                  borderRadius: BorderRadius.circular(context.w(12)),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: context.h(8)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: context.sp(26),
                          color: AppColors.primary,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            MemoriesStrings.get('detail_add_image'),
                            style: TextStyle(
                              fontSize: context.sp(13),
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAllPhotos(BuildContext context, List<MediaModel> photos) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.w(16)),
          child: GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            mainAxisSpacing: context.w(8),
            crossAxisSpacing: context.w(8),
            children: [
              for (final item in photos)
                _PhotoThumb(
                  item: item,
                  onRemove: (m) {
                    Navigator.of(sheetContext).pop();
                    onRemove(m);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.item, required this.onRemove});

  final MediaModel item;
  final ValueChanged<MediaModel> onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => onRemove(item),
      onTap: () => showDialog<void>(
        context: context,
        // Black up to the edges; the button keeps clear of the clock itself.
        useSafeArea: false,
        builder: (context) => Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                child: AppNetworkImage(url: item.url, fit: BoxFit.contain),
              ),
              const SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: CloseButton(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
      child: _Removable(
        onRemove: () => onRemove(item),
        child: AspectRatio(
          aspectRatio: 0.9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(context.w(12)),
            child: AppNetworkImage(url: item.previewUrl ?? item.url),
          ),
        ),
      ),
    );
  }
}

/// A picture with the ✕ in its corner.
class _Removable extends StatelessWidget {
  const _Removable({required this.onRemove, required this.child});

  final VoidCallback onRemove;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned(
        top: -4,
        right: -4,
        child: RemoveBadge(onTap: onRemove, onPhoto: true),
      ),
    ],
  );
}

/// White card with a title, an optional "View all" and a grip showing it can
/// be moved.
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.onViewAll,
  });

  final String title;
  final Widget child;
  final VoidCallback? onViewAll;

  static double sidePadding(BuildContext context) => context.w(12);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _paperDecoration(context),
      padding: EdgeInsets.fromLTRB(
        sidePadding(context),
        context.h(10),
        sidePadding(context),
        context.h(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppFonts.title,
                    fontSize: context.sp(15.5),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (onViewAll != null)
                GestureDetector(
                  onTap: onViewAll,
                  child: Text(
                    MemoriesStrings.get('detail_view_all'),
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(left: context.w(6)),
                child: Icon(
                  Icons.drag_indicator_rounded,
                  size: context.sp(20),
                  color: AppColors.primaryLight,
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(8)),
          child,
        ],
      ),
    );
  }
}
