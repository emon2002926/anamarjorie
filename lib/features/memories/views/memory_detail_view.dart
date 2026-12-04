import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/screen_size.dart';
import '../../../core/theme/app_colors.dart';
import '../controllers/memories_controller.dart';

/// Full-screen memory viewer/editor using assets/memoryBackground.png
/// and assets/memoryAudioLayout.png.
class MemoryDetailView extends GetView<MemoriesController> {
  const MemoryDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/memoryBackground.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.w(18),
                    context.h(12),
                    context.w(18),
                    0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _TopActionPill(
                        label: 'SKIP',
                        filled: false,
                        onTap: controller.skip,
                      ),
                      _TopActionPill(
                        label: 'SAVE',
                        filled: true,
                        onTap: controller.saveMemory,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.h(155)),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.w(92)),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: context.h(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: controller.noteController,
                            focusNode: controller.noteFocusNode,
                            maxLines: null,
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: context.sp(13.5),
                              fontStyle: FontStyle.italic,
                              color: AppColors.textPrimary,
                              height: 1.65,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Type Here...',
                              hintStyle: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(13.5),
                                fontStyle: FontStyle.italic,
                                color: AppColors.textSecondary,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          SizedBox(height: context.h(14)),
                          Obx(() {
                            if (!controller.showMediaLayout.value) {
                              return const SizedBox.shrink();
                            }
                            return ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(context.w(12)),
                              child: Image.asset(
                                'assets/memoryAudioLayout.png',
                                fit: BoxFit.contain,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: context.h(62),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.w(88)),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: controller.toggleMediaLayout,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: controller.toggleMediaLayout,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: controller.toggleMediaLayout,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: controller.focusNoteEditor,
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopActionPill extends StatelessWidget {
  const _TopActionPill({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.w(28);
    return SizedBox(
      width: context.w(112),
      height: context.h(44),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: filled
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryLight,
                    AppColors.primaryDark,
                  ],
                )
              : null,
          color: filled ? null : Colors.white.withValues(alpha: 0.45),
          border: filled
              ? null
              : Border.all(
                  color: Colors.white.withValues(alpha: 0.75),
                  width: 1.2,
                ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: context.w(10),
              offset: Offset(0, context.h(3)),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(radius),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.sp(12.5),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                  shadows: filled
                      ? null
                      : [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 6,
                          ),
                        ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
