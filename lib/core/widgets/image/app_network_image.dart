import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// Network image with a loading tint and a fallback (asset or soft fill)
/// when the URL is empty or fails to load.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fallbackAsset,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholderColor = AppColors.iconSurface,
    this.fallbackIcon,
  });

  final String? url;
  final String? fallbackAsset;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Color placeholderColor;

  /// Shown, centered on [placeholderColor], when there is no image (instead of
  /// [fallbackAsset]) — e.g. a person icon for a missing profile photo.
  final IconData? fallbackIcon;

  Widget _fallback() {
    if (fallbackIcon != null) return _iconFill();
    if (fallbackAsset != null) {
      return Image.asset(
        fallbackAsset!,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => _fill(),
      );
    }
    return _fill();
  }

  Widget _iconFill() => Container(
        width: width,
        height: height,
        color: placeholderColor,
        alignment: Alignment.center,
        child: LayoutBuilder(
          builder: (context, box) {
            final side = [
              ?width,
              ?height,
              if (box.maxWidth.isFinite) box.maxWidth,
              if (box.maxHeight.isFinite) box.maxHeight,
            ].fold<double>(double.infinity, (a, b) => b < a ? b : a);
            return Icon(
              fallbackIcon,
              size: side.isFinite ? side * 0.55 : 40,
              color: AppColors.primary,
            );
          },
        ),
      );

  Widget _fill() => Container(width: width, height: height, color: placeholderColor);

  @override
  Widget build(BuildContext context) {
    final src = url ?? '';
    if (src.isEmpty) return _fallback();
    return Image.network(
      src,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _fill(),
      errorBuilder: (_, _, _) => _fallback(),
    );
  }
}
