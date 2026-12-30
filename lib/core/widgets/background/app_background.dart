import 'package:flutter/material.dart';

import '../../util/screen_size.dart';

/// The sunlit wall behind every page, with a [twig] in the corner. It stays
/// where it is while [child] scrolls over it.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child, this.twig = true});

  final bool twig;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return Stack(
      fit: StackFit.expand,
      // The twig hangs over the edge; clipping it would cut the wall too, short
      // of the button at the bottom.
      clipBehavior: Clip.none,
      children: [
        // Always as high as the screen, so it does not move or grow when the
        // keyboard opens, and it shows behind a button at the bottom too.
        ExcludeSemantics(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: screen.height,
            maxHeight: screen.height,
            child: Image.asset(
              'assets/home_wall.webp',
              width: double.infinity,
              height: screen.height,
              fit: BoxFit.cover,
            ),
          ),
        ),
        if (twig)
          Positioned(
            top: 0,
            // Android shows the battery nearer to the edge than an iPhone does.
            right: Theme.of(context).platform == TargetPlatform.iOS
                ? 0
                : -context.w(14),
            child: ExcludeSemantics(
              child: Image.asset(
                'assets/home_leaves.webp',
                width: context.w(36),
              ),
            ),
          ),
        // Above the picture, or it would hide what a tap draws.
        Material(type: MaterialType.transparency, child: child),
      ],
    );
  }
}
