import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/strings/common_strings.dart';

/// Pull-to-refresh wrapper used by every screen that loads remote data.
///
/// [child] must be a vertical scrollable; give it
/// [AlwaysScrollableScrollPhysics] (see [PullToRefresh.physics]) so the
/// gesture also works when the content is shorter than the screen.
class PullToRefresh extends StatefulWidget {
  const PullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// Loading, empty and error states: [child] is centered in a scrollable that
  /// fills the viewport, so the screen can still be pulled to refresh.
  factory PullToRefresh.centered({
    Key? key,
    required Future<void> Function() onRefresh,
    required Widget child,
  }) => PullToRefresh(
    key: key,
    onRefresh: onRefresh,
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: physics,
        child: SizedBox(
          height: constraints.maxHeight,
          width: constraints.maxWidth,
          child: Center(child: child),
        ),
      ),
    ),
  );

  static const ScrollPhysics physics = AlwaysScrollableScrollPhysics();

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<PullToRefresh> createState() => _PullToRefreshState();
}

class _PullToRefreshState extends State<PullToRefresh> {
  RefreshIndicatorStatus? _status;
  bool _pulling = false;

  bool _onScroll(ScrollNotification event) {
    if (event.depth != 0 || _status != RefreshIndicatorStatus.drag) {
      return false;
    }
    // A drag also starts when scrolling down the list. Only show the hint
    // once the user pulls past its leading edge (clamping or bouncing).
    final pulling =
        event.metrics.pixels < event.metrics.minScrollExtent ||
        (event is OverscrollNotification && event.overscroll < 0);
    if (_pulling != pulling) setState(() => _pulling = pulling);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final armed = _status == RefreshIndicatorStatus.armed;
    final busy =
        _status == RefreshIndicatorStatus.snap ||
        _status == RefreshIndicatorStatus.refresh;
    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: RefreshIndicator.noSpinner(
            onStatusChange: (status) => setState(() {
              _status = status;
              if (status != RefreshIndicatorStatus.drag) _pulling = false;
            }),
            onRefresh: widget.onRefresh,
            child: widget.child,
          ),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + 10,
          left: 12,
          right: 12,
          child: IgnorePointer(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: !_pulling && !armed && !busy
                    ? const SizedBox.shrink()
                    : Material(
                        elevation: 4,
                        shadowColor: AppColors.primaryShadow.withValues(
                          alpha: .3,
                        ),
                        color: AppColors.paper,
                        shape: const StadiumBorder(
                          side: BorderSide(color: AppColors.cardBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (busy)
                                const SizedBox(width: 38, child: _ProgressBar())
                              else
                                AnimatedRotation(
                                  turns: armed ? .5 : 0,
                                  duration: const Duration(milliseconds: 160),
                                  child: const Icon(
                                    Icons.arrow_downward_rounded,
                                    size: 18,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  CommonStrings.get(
                                    busy
                                        ? 'refreshing'
                                        : armed
                                        ? 'release'
                                        : 'pull',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 13,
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
          ),
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar();

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    minHeight: 4,
    borderRadius: BorderRadius.circular(8),
    backgroundColor: AppColors.creamDarker,
    color: AppColors.primaryDark,
    semanticsLabel: CommonStrings.get('loading'),
  );
}

class DiaryLoading extends StatelessWidget {
  const DiaryLoading({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.auto_stories_outlined,
          color: AppColors.primary,
          size: 32,
        ),
        const SizedBox(height: 14),
        const SizedBox(width: 120, child: _ProgressBar()),
        const SizedBox(height: 10),
        Text(
          CommonStrings.get('loading'),
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

class RefreshError extends StatelessWidget {
  const RefreshError({super.key, required this.onRetry, this.message});
  final RefreshCallback onRetry;

  /// Replaces the default "Couldn't load all updates".
  final String? message;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.tint,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 18,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message ?? CommonStrings.get('refresh_failed'),
              style: const TextStyle(fontSize: 14.5),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(CommonStrings.get('retry')),
          ),
        ],
      ),
    ),
  );
}
