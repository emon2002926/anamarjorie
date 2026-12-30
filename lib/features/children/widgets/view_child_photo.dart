import 'package:flutter/material.dart';

import '../../../core/constants/strings/children_strings.dart';
import '../../auth/models/user_model.dart';
import '../../memories/widgets/photo_viewer.dart';

/// A tap on [circle] shows the whole photo of [child] over the screen. Without a
/// photo there is nothing to show, and the tap goes to what is behind.
class ViewChildPhoto extends StatelessWidget {
  const ViewChildPhoto({super.key, required this.child, required this.circle});

  final ChildModel? child;
  final Widget circle;

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    if (child == null || child.fullPhotoUrl.isEmpty) return circle;
    return Semantics(
      button: true,
      label: ChildrenStrings.get('child_photo_view', {'name': child.name}),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showPhotos(context, [child.fullPhotoUrl]),
        child: circle,
      ),
    );
  }
}
