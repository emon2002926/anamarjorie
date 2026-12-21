import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../constants/language_controller.dart';
import '../constants/strings/common_strings.dart';
import '../util/screen_size.dart';

/// Bottom sheet to pick English or Spanish. Open with [showLanguageSelector].
Future<void> showLanguageSelector() {
  return Get.bottomSheet(
    const _LanguageSheet(),
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
  );
}

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LanguageController>();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.pagePadding,
          context.h(20),
          context.pagePadding,
          context.h(20),
        ),
        child: Obx(() {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                CommonStrings.get('language'),
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: context.h(8)),
              _LanguageOption(
                label: CommonStrings.get('english'),
                selected: controller.isEnglish,
                onTap: () => _select(controller, 'en'),
              ),
              _LanguageOption(
                label: CommonStrings.get('spanish'),
                selected: controller.isSpanish,
                onTap: () => _select(controller, 'es'),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _select(LanguageController controller, String code) {
    controller.setLanguage(code);
    Get.back();
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: selected
          ? const Icon(Icons.check_rounded, color: AppColors.primary)
          : null,
      onTap: onTap,
    );
  }
}
