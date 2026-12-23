import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_fonts.dart';
import '../../constants/language_controller.dart';
import '../../constants/strings/nav_strings.dart';
import '../../util/screen_size.dart';

class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final int currentIndex;
  final Function(int) onTabSelected;

  static const List<IconData> _icons = [
    Icons.home_rounded,
    Icons.emoji_events_rounded,
    Icons.person_rounded,
    Icons.settings_rounded,
  ];
  static const List<String> _labelKeys = [
    'home',
    'results',
    'profile',
    'settings',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final _ = Get.find<LanguageController>().code.value;
      final count = _labelKeys.length;

      return Container(
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.96),
          border: const Border(
            top: BorderSide(color: AppColors.navBarBorder, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandBlue.withValues(alpha: 0.1),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: context.h(66),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tabWidth = constraints.maxWidth / count;
                final pillWidth = context.w(54);
                final pillHeight = context.h(36);
                final pillLeft =
                    (tabWidth * currentIndex) + (tabWidth - pillWidth) / 2;

                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 340),
                      curve: Curves.easeOutCubic,
                      left: pillLeft,
                      top: context.h(6),
                      width: pillWidth,
                      height: pillHeight,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: AppColors.brandBlueGradient,
                          ),
                          borderRadius: BorderRadius.circular(context.w(16)),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brandBlue.withValues(
                                alpha: 0.32,
                              ),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(count, (index) {
                        final isSelected = currentIndex == index;
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (!isSelected) {
                                HapticFeedback.selectionClick();
                              }
                              onTabSelected(index);
                            },
                            child: _NavTabContent(
                              icon: _icons[index],
                              label: NavStrings.get(_labelKeys[index]),
                              isSelected: isSelected,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    });
  }
}

class _NavTabContent extends StatefulWidget {
  const _NavTabContent({
    required this.icon,
    required this.label,
    required this.isSelected,
  });

  final IconData icon;
  final String label;
  final bool isSelected;

  @override
  State<_NavTabContent> createState() => _NavTabContentState();
}

class _NavTabContentState extends State<_NavTabContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1.28), weight: 35),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.28,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 65,
      ),
    ]).animate(_pop);
    if (widget.isSelected) _pop.value = 1;
  }

  @override
  void didUpdateWidget(covariant _NavTabContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _pop.forward(from: 0);
    } else if (!widget.isSelected) {
      _pop.value = 0;
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = widget.isSelected
        ? AppColors.white
        : AppColors.navInactiveBlue;
    final labelColor = widget.isSelected
        ? AppColors.brandBlueDeep
        : AppColors.navInactiveBlue;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: context.h(36),
          child: Center(
            child: ScaleTransition(
              scale: _scale,
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(begin: iconColor, end: iconColor),
                duration: const Duration(milliseconds: 240),
                builder: (context, color, _) {
                  return Icon(widget.icon, size: context.sp(22), color: color);
                },
              ),
            ),
          ),
        ),
        SizedBox(height: context.h(4)),
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 240),
          style: TextStyle(
            fontFamily: AppFonts.body,
            fontSize: context.sp(11),
            fontWeight: widget.isSelected ? FontWeight.w800 : FontWeight.w500,
            color: labelColor,
          ),
          child: Text(widget.label),
        ),
      ],
    );
  }
}
