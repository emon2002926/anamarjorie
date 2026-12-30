import 'package:flutter/material.dart';

import '../../constants/strings/common_strings.dart';
import 'app_dialog.dart';

/// Back asks first when the page holds something that was not saved. Saving
/// closes the page directly and is never asked about.
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({
    super.key,
    required this.watch,
    required this.isDirty,
    required this.child,
  });

  /// Anything that may change the answer of [isDirty].
  final List<Listenable> watch;
  final bool Function() isDirty;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(watch),
    child: child,
    builder: (context, child) => PopScope(
      canPop: !isDirty(),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final leave = await AppDialog.confirm(
          title: CommonStrings.get('discard_title'),
          message: CommonStrings.get('discard_message'),
          confirmLabel: CommonStrings.get('discard'),
          cancelLabel: CommonStrings.get('keep_editing'),
          destructive: true,
        );
        if (leave && context.mounted) navigator.pop();
      },
      child: child!,
    ),
  );
}
