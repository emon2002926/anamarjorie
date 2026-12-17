import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// Pull-to-refresh wrapper used by every screen that loads remote data.
///
/// [child] must be a vertical scrollable; give it
/// [AlwaysScrollableScrollPhysics] (see [PullToRefresh.physics]) so the
/// gesture also works when the content is shorter than the screen.
class PullToRefresh extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: child,
    );
  }
}
