import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';
import '../constants/language_controller.dart';
import '../constants/strings/common_strings.dart';
import '../util/screen_size.dart';

/// Bottom sheet to pick English or Spanish. Open with [showLanguageSelector].
Future<void> showLanguageSelector() {
  return Get.bottomSheet(
    const _LanguageSheet(),
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
  );
}

/// Shows the current language; tapping it opens [showLanguageSelector]. For
/// screens before sign-in, where there is no settings page yet.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => TextButton.icon(
        onPressed: showLanguageSelector,
        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        icon: Icon(Icons.language_rounded, size: context.sp(18)),
        label: Text(
          CommonStrings.get(
            Get.find<LanguageController>().isSpanish ? 'spanish' : 'english',
          ),
          style: TextStyle(fontSize: context.sp(14.5)),
        ),
      ),
    );
  }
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
                  fontFamily: AppFonts.title,
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w700,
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
