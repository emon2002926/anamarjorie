import 'package:flutter/material.dart';

/// Turns where a new photo, video or recording is going to be. On a long note
/// that can be far below, so the page and the photo line scroll to it.
class UploadSpinner extends StatefulWidget {
  const UploadSpinner({super.key});

  @override
  State<UploadSpinner> createState() => _UploadSpinnerState();
}

class _UploadSpinnerState extends State<UploadSpinner> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(
      dimension: 22,
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
  );
}
