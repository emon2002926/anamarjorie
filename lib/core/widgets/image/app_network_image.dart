import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../constants/strings/common_strings.dart';
import '../../util/storage_service.dart';
import 'covering_image.dart';
import 'diary_image_cache.dart';

import '../../constants/app_colors.dart';

/// Network image with a loading tint and a fallback (asset or soft fill)
/// when the URL is empty or fails to load.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.previewUrl,
    this.fallbackAsset,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholderColor = AppColors.iconSurface,
    this.fallbackIcon,
    this.alignment = Alignment.center,
    this.spinner = false,
  });

  /// The picture at [url] from the diary's own cache, for a page that draws it in
  /// its own way.
  static ImageProvider provider(String url) => CachedNetworkImageProvider(
    url,
    cacheKey: DiaryImageCache.key(StorageService.accessToken, url),
    cacheManager: DiaryImageCache.files,
  );

  final String? url;

  /// A small copy of the same picture: shown at once, until the sharp one is there.
  final String? previewUrl;
  final String? fallbackAsset;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Color placeholderColor;

  /// Shown, centered on [placeholderColor], when there is no image (instead of
  /// [fallbackAsset]) — e.g. a person icon for a missing profile photo.
  final IconData? fallbackIcon;

  /// Which part of the picture is shown when it has another shape than the box.
  final Alignment alignment;

  /// A spinner instead of the shimmer while it loads, for a photo alone on a
  /// black page.
  final bool spinner;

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

  Widget _fill() =>
      Container(width: width, height: height, color: placeholderColor);

  @override
  Widget build(BuildContext context) {
    final src = url ?? '';
    if (src.isEmpty) return _fallback();
    return _VisibleImage(key: ValueKey(src), config: this);
  }
}

/// IndexedStack and scroll caches build children that have never been painted.
class _VisibleImage extends StatefulWidget {
  const _VisibleImage({super.key, required this.config});
  final AppNetworkImage config;

  @override
  State<_VisibleImage> createState() => _VisibleImageState();
}

class _VisibleImageState extends State<_VisibleImage> {
  final _detector = UniqueKey();
  bool _visible = false;
  int _attempt = 0;

  Widget _loading() {
    final image = widget.config;
    if (image.spinner) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    final fill = Container(
      width: image.width,
      height: image.height,
      color: AppColors.creamDark,
    );
    if (MediaQuery.disableAnimationsOf(context)) return fill;
    return Shimmer.fromColors(
      baseColor: AppColors.creamDark,
      highlightColor: AppColors.cream,
      period: const Duration(milliseconds: 1250),
      child: fill,
    );
  }

  /// [provider] just as big in memory as it is seen, and not more.
  ImageProvider _sized(ImageProvider provider, BoxConstraints box) {
    final image = widget.config;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    int? pixels(double size) =>
        size.isFinite && size > 0 ? (size * ratio).ceil() : null;
    final across = pixels(image.width ?? box.maxWidth) ?? 1600;
    final down = pixels(image.height ?? box.maxHeight) ?? 2400;
    // Stretched over the box, it needs enough pixels in both directions as well.
    return image.fit == BoxFit.cover || image.fit == BoxFit.fill
        ? CoveringImage(provider, width: across, height: down)
        : ResizeImage(
            provider,
            width: across,
            height: down,
            policy: ResizeImagePolicy.fit,
          );
  }

  /// The small copy, or null when there is none of its own.
  Widget? _preview(BoxConstraints box) {
    final image = widget.config;
    final src = image.previewUrl ?? '';
    if (src.isEmpty || src == image.url) return null;
    return Image(
      image: _sized(AppNetworkImage.provider(src), box),
      fit: image.fit,
      alignment: image.alignment,
      width: image.width,
      height: image.height,
      excludeFromSemantics: true,
      frameBuilder: (_, child, frame, sync) =>
          sync || frame != null ? child : _loading(),
      errorBuilder: (_, _, _) => _loading(),
    );
  }

  Widget _image(BuildContext context, BoxConstraints box) {
    final image = widget.config;
    final src = image.url!;
    final cacheKey = DiaryImageCache.key(StorageService.accessToken, src);
    final resized = _sized(AppNetworkImage.provider(src), box);
    final preview = _preview(box);
    return Image(
      key: ValueKey(_attempt),
      image: resized,
      fit: image.fit,
      alignment: image.alignment,
      width: image.width,
      height: image.height,
      frameBuilder: (_, child, frame, sync) {
        if (sync) return child;
        if (preview == null) return frame != null ? child : _loading();
        return Stack(
          fit: StackFit.passthrough,
          children: [
            preview,
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              child: child,
            ),
          ],
        );
      },
      errorBuilder: (_, error, stack) => SizedBox(
        width: image.width,
        height: image.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            preview ?? image._fallback(),
            Center(
              child: IconButton.filledTonal(
                tooltip: CommonStrings.get('retry'),
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () async {
                  await resized.evict();
                  try {
                    await DiaryImageCache.files.removeFile(cacheKey);
                  } catch (_) {
                    // A failed request may have no disk entry.
                  }
                  if (mounted) setState(() => _attempt++);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => VisibilityDetector(
    key: _detector,
    onVisibilityChanged: (info) {
      final visible = info.visibleFraction > 0;
      if (mounted && visible != _visible) setState(() => _visible = visible);
    },
    child: _visible ? LayoutBuilder(builder: _image) : widget.config._fill(),
  );
}
