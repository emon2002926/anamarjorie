import 'package:flutter/material.dart';

import '../../../core/util/screen_size.dart';

/// A sunlit wall with the shadows of leaves, and a twig in the corner. It stays
/// where it is while the page scrolls over it.
class HomeBackground extends StatelessWidget {
  const HomeBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/home_wall.webp', fit: BoxFit.cover),
          Positioned(
            top: 0,
            // Android shows the battery nearer to the edge than an iPhone does.
            right: Theme.of(context).platform == TargetPlatform.iOS
                ? 0
                : -context.w(14),
            child: Image.asset('assets/home_leaves.webp', width: context.w(36)),
          ),
        ],
      ),
    );
  }
}
