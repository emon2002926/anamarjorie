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
  });

  final String? url;
  final String? fallbackAsset;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Color placeholderColor;

  Widget _fallback() {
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
