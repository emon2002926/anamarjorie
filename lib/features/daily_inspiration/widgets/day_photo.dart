import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/widgets/image/app_network_image.dart';
import '../controllers/daily_inspiration_controller.dart';
import '../models/photo_mood.dart';

/// The photo of the day over the whole screen. It is a little alive: it drifts
/// slowly, and one day melts into the next. The old photo stays until the new
/// one is there.
class DayPhoto extends StatefulWidget {
  const DayPhoto({
    super.key,
    required this.item,
    required this.neighbours,
    required this.isLoading,
    required this.onMood,
  });

  final DailyInspirationItem item;

  /// The days next to it: their photos are loaded ahead.
  final List<DailyInspirationItem> neighbours;

  /// It is not known yet which photo the day has.
  final bool isLoading;

  /// Gets the colours of every photo that appears.
  final ValueChanged<PhotoMood> onMood;

  @override
  State<DayPhoto> createState() => _DayPhotoState();
}

class _DayPhotoState extends State<DayPhoto>
    with SingleTickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  );
  final _photos = <String, Future<_Photo?>>{};
  _Photo? _shown;
  Size? _screen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat(reverse: true);
    }
    // How a photo fills the screen depends on the shape of both.
    final screen = MediaQuery.sizeOf(context);
    if (_screen != screen) _photos.clear();
    _screen = screen;
    _show();
  }

  @override
  void didUpdateWidget(DayPhoto old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item || old.isLoading != widget.isLoading) _show();
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  Future<void> _show() async {
    final item = widget.item;
    if (item.backgroundUrl.isEmpty && widget.isLoading) return;
    final photo = await _load(item) ?? await _bundled();
    if (!mounted || widget.item != item) return;
    if (photo != null && photo != _shown) {
      setState(() => _shown = photo);
      widget.onMood(photo.mood);
    }
    widget.neighbours.forEach(_load);
  }

  /// Null when there is no photo or it cannot be loaded.
  Future<_Photo?> _load(DailyInspirationItem item) async {
    final url = item.backgroundUrl;
    if (url.isEmpty) return null;
    final photo = await (_photos[url] ??= _open(
      AppNetworkImage.provider(item.thumbnailUrl),
      AppNetworkImage.provider(url),
      item.focus,
    ));
    // Tried again the next time the day is shown.
    if (photo == null) _photos.remove(url);
    return photo;
  }

  /// The scene of the banner on Home, for a day without a photo.
  Future<_Photo?> _bundled() {
    const scene = AssetImage('assets/Daily1.webp');
    return _photos[scene.assetName] ??= _open(scene, scene, Alignment.center);
  }

  Future<_Photo?> _open(
    ImageProvider small,
    ImageProvider large,
    Alignment focus,
  ) async {
    if (!mounted) return null;
    final screen = MediaQuery.sizeOf(context);
    final height = screen.height * MediaQuery.devicePixelRatioOf(context);
    final info = await _decode(small);
    if (info == null) return null;
    final mood = await PhotoMood.of(
      info.image,
      screen,
      focus: focus,
    ).catchError((_) => PhotoMood.paper);
    info.dispose();
    if (!mounted) return null;
    final sharp = ResizeImage.resizeIfNeeded(null, height.round(), large);
    unawaited(precacheImage(sharp, context, onError: (_, _) {}));
    return _Photo(small, sharp, focus, mood);
  }

  Future<ImageInfo?> _decode(ImageProvider provider) {
    final done = Completer<ImageInfo?>();
    final stream = provider.resolve(createLocalImageConfiguration(context));
    late final ImageStreamListener listener;
    void finish(ImageInfo? info) {
      if (done.isCompleted) {
        info?.dispose();
      } else {
        done.complete(info);
      }
      // Later, so the picture stays in memory until the page shows it.
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => stream.removeListener(listener),
      );
    }

    listener = ImageStreamListener(
      (info, _) => finish(info),
      onError: (_, _) => finish(null),
    );
    stream.addListener(listener);
    return done.future;
  }

  @override
  Widget build(BuildContext context) {
    final photo = _shown;
    return RepaintBoundary(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 900),
        switchInCurve: Curves.easeOut,
        // The old photo stays as it is under the new one, until that covers it.
        switchOutCurve: const Threshold(0),
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: animation.drive(Tween(begin: 1.07, end: 1)),
            child: child,
          ),
        ),
        child: photo == null
            ? const SizedBox.expand()
            : _Drifting(key: ObjectKey(photo), photo: photo, drift: _drift),
      ),
    );
  }
}

/// A photo that is ready to be shown.
class _Photo {
  const _Photo(this.small, this.large, this.focus, this.mood);

  /// Shown until the sharp one is there.
  final ImageProvider small;
  final ImageProvider large;

  /// Which part of it the screen shows.
  final Alignment focus;
  final PhotoMood mood;
}

/// Moves slowly closer and back. A photo that is wider than the screen also moves
/// a little from side to side, around the part that was chosen.
class _Drifting extends StatefulWidget {
  const _Drifting({super.key, required this.photo, required this.drift});

  final _Photo photo;
  final Animation<double> drift;

  @override
  State<_Drifting> createState() => _DriftingState();
}

class _DriftingState extends State<_Drifting> {
  /// The sharp photo covers the small one, which need not be drawn any more.
  bool _isSharp = false;

  @override
  Widget build(BuildContext context) {
    final photo = widget.photo;
    return AnimatedBuilder(
      animation: widget.drift,
      builder: (context, _) {
        final way = Curves.easeInOut.transform(widget.drift.value);
        // Not past its edges.
        double around(double focus) =>
            (focus + (way - 0.5) * 0.3).clamp(-1.0, 1.0);
        final side = Alignment(around(photo.focus.x), around(photo.focus.y));
        Widget image(ImageProvider provider, [ImageFrameBuilder? appear]) =>
            Image(
              image: provider,
              fit: BoxFit.cover,
              alignment: side,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              filterQuality: FilterQuality.medium,
              frameBuilder: appear,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            );
        return Transform.scale(
          scale: 1 + 0.06 * way,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (!_isSharp) image(photo.small),
              image(
                photo.large,
                (_, child, frame, _) => AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 500),
                  onEnd: () => setState(() => _isSharp = true),
                  child: child,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
