import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/strings/daily_inspiration_strings.dart';
import '../../../core/util/app_date.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/daily_inspiration_controller.dart';

/// A small print of every day of this month, the newest first. The one that is
/// open is bigger; a tap opens another one.
class DayPrints extends StatefulWidget {
  const DayPrints({
    super.key,
    required this.items,
    required this.selected,
    required this.onTap,
  });

  final List<DailyInspirationItem> items;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  State<DayPrints> createState() => _DayPrintsState();
}

class _DayPrintsState extends State<DayPrints> {
  final _scroll = ScrollController();

  /// How much bigger the open one is.
  static const _open = 1.26;

  /// How far each print leans, in degrees, as if laid down by hand.
  static const _tilts = [1.5, -1.8, 1.1, -1.3, 1.9, -1.0];

  double get _width => context.w(42);
  double get _gap => context.w(11);

  @override
  void initState() {
    super.initState();
    // It can be built with an older day open already, e.g. from Favorites.
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow(jump: true));
  }

  @override
  void didUpdateWidget(DayPrints old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _follow();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps the open one in the middle, where there is enough on both sides.
  void _follow({bool jump = false}) {
    if (!mounted || !_scroll.hasClients) return;
    final ScrollPosition(:viewportDimension, :maxScrollExtent) =
        _scroll.position;
    final left = context.pagePadding + widget.selected * (_width + _gap);
    final to = (left + _width / 2 - viewportDimension / 2).clamp(
      0.0,
      maxScrollExtent,
    );
    if (jump) return _scroll.jumpTo(to);
    _scroll.animateTo(
      to,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = _width * 1.76;
    final row = widget.items.length * (_width + _gap) - _gap;
    return SizedBox(
      height: height * _open,
      child: ListView.separated(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        // A few prints lie in the middle, a whole row starts at the left.
        padding: EdgeInsets.symmetric(
          horizontal: math.max(
            context.pagePadding,
            (context.screenWidth - row) / 2,
          ),
        ),
        itemCount: widget.items.length,
        separatorBuilder: (_, _) => SizedBox(width: _gap),
        itemBuilder: (context, i) {
          final isOpen = i == widget.selected;
          return Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedScale(
              scale: isOpen ? _open : 1,
              alignment: Alignment.bottomCenter,
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutBack,
              child: AnimatedRotation(
                turns: isOpen ? 0 : _tilts[i % _tilts.length] / 360,
                duration: const Duration(milliseconds: 320),
                child: SizedBox(
                  width: _width,
                  height: height,
                  child: _Print(
                    item: widget.items[i],
                    isOpen: isOpen,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      widget.onTap(i);
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Print extends StatelessWidget {
  const _Print({required this.item, required this.isOpen, required this.onTap});

  final DailyInspirationItem item;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final edge = context.w(3);
    final isToday = AppDate.sameDay(item.date, AppDate.today());
    final url = item.thumbnailUrl;
    return Semantics(
      button: true,
      selected: isOpen,
      label: AppDate.friendly(item.date),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(context.w(3)),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.3),
                blurRadius: context.w(9),
                offset: Offset(0, context.w(3)),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(edge, edge, edge, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(context.w(1.5)),
                    child: ColoredBox(
                      color: AppColors.creamDark,
                      child: url.isEmpty
                          ? const SizedBox.expand()
                          : Image(
                              image: ResizeImage.resizeIfNeeded(
                                200,
                                null,
                                AppNetworkImage.provider(url),
                              ),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              gaplessPlayback: true,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: context.w(17),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: edge * 1.5),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      isToday
                          ? DailyInspirationStrings.get('today')
                          : '${item.date.day}',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: AppFonts.title,
                        fontSize: context.w(12),
                        fontWeight: FontWeight.w700,
                        height: 1,
                        color: AppColors.textPrimary,
                      ),
                    ),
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
