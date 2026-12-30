import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/image/app_network_image.dart';

/// Photos over the whole screen, starting with the one at [first]. Two fingers
/// zoom in, a swipe shows the next one. [bar] is shown above each of them, beside
/// the button that closes them.
Future<void> showPhotos(
  BuildContext context,
  List<String> urls, {
  int first = 0,
  Widget Function(int index)? bar,
}) => showDialog<void>(
  context: context,
  // Black up to the edges; the button keeps clear of the clock itself.
  useSafeArea: false,
  builder: (_) => Dialog.fullscreen(
    backgroundColor: Colors.black,
    child: PhotoViewer(urls: urls, first: first, bar: bar),
  ),
);

class PhotoViewer extends StatefulWidget {
  const PhotoViewer({super.key, required this.urls, this.first = 0, this.bar});

  final List<String> urls;
  final int first;
  final Widget Function(int index)? bar;

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final PageController _pages = PageController(initialPage: widget.first);
  final TransformationController _zoom = TransformationController();
  late int _index = widget.first;
  int _fingers = 0;

  /// With two fingers, or zoomed in, a move is for the photo, not for the next
  /// one.
  bool _still = false;

  void _count(int fingers) {
    _fingers = fingers;
    final still = fingers > 1 || _zoom.value.getMaxScaleOnAxis() > 1.01;
    // Until the last finger is lifted, or the page would jump under it.
    if (still == _still || (_still && fingers > 0)) return;
    setState(() => _still = still);
  }

  @override
  void dispose() {
    _pages.dispose();
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Listener(
          onPointerDown: (_) => _count(_fingers + 1),
          onPointerUp: (_) => _count(_fingers - 1),
          onPointerCancel: (_) => _count(_fingers - 1),
          child: PageView.builder(
            controller: _pages,
            physics: _still
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            itemCount: widget.urls.length,
            onPageChanged: (index) {
              _zoom.value = Matrix4.identity();
              setState(() => _index = index);
            },
            itemBuilder: (context, index) => InteractiveViewer(
              transformationController: index == _index ? _zoom : null,
              panEnabled: _still,
              child: AppNetworkImage(
                url: widget.urls[index],
                fit: BoxFit.contain,
                placeholderColor: Colors.black,
                spinner: true,
              ),
            ),
          ),
        ),
        ViewerTop(bar: widget.bar?.call(_index)),
      ],
    );
  }
}

/// [bar] and the button that closes a photo or video.
class ViewerTop extends StatelessWidget {
  const ViewerTop({super.key, this.bar});

  final Widget? bar;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    // A white clock and battery on the black page.
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: DecoratedBox(
        decoration: BoxDecoration(
          // Readable on a bright photo too.
          gradient: bar == null
              ? null
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black87, Colors.black54, Colors.transparent],
                  stops: [0, 0.72, 1],
                ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: bar == null ? 0 : 26),
            child: Row(
              children: [
                Expanded(child: bar ?? const SizedBox.shrink()),
                const CloseButton(color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
