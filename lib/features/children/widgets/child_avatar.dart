import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/widgets/image/app_network_image.dart';

/// A child's photo in a circle. Without one it shows the first letter of the
/// name, or a small face while there is no name either.
class ChildAvatar extends StatelessWidget {
  const ChildAvatar({
    super.key,
    required this.size,
    this.name = '',
    this.photoUrl = '',
    this.file,
    this.color = AppColors.tintStrong,
  });

  final double size;
  final String name;
  final String photoUrl;

  /// Just chosen on this phone; shown instead of [photoUrl].
  final File? file;

  /// Behind the letter, and while the photo loads.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: _picture(),
    );
  }

  Widget _picture() {
    if (file case final chosen?) {
      return Image.file(
        chosen,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _letter(),
      );
    }
    if (photoUrl.isEmpty) return _letter();
    return AppNetworkImage(
      url: photoUrl,
      width: size,
      height: size,
      placeholderColor: color,
      isCropped: true,
    );
  }

  Widget _letter() {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return Icon(
        Icons.child_care_rounded,
        size: size * 0.5,
        color: AppColors.primary,
      );
    }
    return ExcludeSemantics(
      child: Text(
        trimmed.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: AppFonts.title,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
