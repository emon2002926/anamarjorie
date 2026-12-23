import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/strings/memories_strings.dart';

/// The ✕ that removes a photo, video or recording. [onPhoto] is the dark
/// version for the corner of a picture.
class RemoveBadge extends StatelessWidget {
  const RemoveBadge({super.key, required this.onTap, this.onPhoto = false});

  /// Bigger than it looks, so it is easy to hit.
  static const double touchSize = 40;

  final VoidCallback onTap;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: MemoriesStrings.get('remove_confirm'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: touchSize,
          child: Center(
            child: onPhoto
                ? Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.textPrimary,
                      border: Border.all(color: AppColors.paper, width: 2),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
          ),
        ),
      ),
    );
  }
}
