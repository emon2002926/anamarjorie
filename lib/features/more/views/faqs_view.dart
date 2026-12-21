import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';
import '../../../core/constants/strings/more_strings.dart';

/// Stateless FAQ's accordion screen driven by [MoreController].
class FaqsView extends GetView<MoreController> {
  const FaqsView({super.key});

  @override
  Widget build(BuildContext context) {
    final radius = context.w(12);
    return MoreSubpageScaffold(
      title: MoreStrings.get('faqs_title'),
      body: Obx(() {
        Future<void> refresh() => controller.loadFaqs(force: true);
        if (controller.isLoadingFaqs.value && controller.faqs.isEmpty) {
          return PullToRefresh.centered(
            onRefresh: refresh,
            child: const DiaryLoading(),
          );
        }
        if (controller.faqs.isEmpty) {
          return PullToRefresh.centered(
            onRefresh: refresh,
            child: Text(
              MoreStrings.get('faqs_empty'),
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: context.sp(14),
                color: AppColors.textSecondary,
              ),
            ),
          );
        }
        return PullToRefresh(
          onRefresh: refresh,
          child: ListView.separated(
            physics: PullToRefresh.physics,
            padding: EdgeInsets.fromLTRB(
              context.pagePadding,
              context.h(12),
              context.pagePadding,
              context.h(28),
            ),
            itemCount: controller.faqs.length,
            separatorBuilder: (_, _) => SizedBox(height: context.h(12)),
            itemBuilder: (context, index) {
              final item = controller.faqs[index];
              return Obx(() {
                final expanded = item.isExpanded.value;
                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(radius),
                  child: InkWell(
                    onTap: () => controller.toggleFaq(index),
                    borderRadius: BorderRadius.circular(radius),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.w(16),
                        vertical: context.h(16),
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(radius),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.question,
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: context.sp(14.5),
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Icon(
                                expanded ? Icons.remove : Icons.add,
                                size: context.sp(20),
                                color: AppColors.textPrimary,
                              ),
                            ],
                          ),
                          if (expanded) ...[
                            SizedBox(height: context.h(10)),
                            Text(
                              item.answer,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: context.sp(13),
                                color: AppColors.textSecondary,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              });
            },
          ),
        );
      }),
    );
  }
}
