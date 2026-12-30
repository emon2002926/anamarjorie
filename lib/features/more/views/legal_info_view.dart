import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/feature/pull_to_refresh.dart';
import '../../../core/util/screen_size.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/util/app_date.dart';
import '../controllers/more_controller.dart';
import '../widgets/more_subpage_scaffold.dart';
import '../widgets/warm_panel.dart';
import '../../../core/constants/strings/more_strings.dart';

class _DocumentSection {
  const _DocumentSection({this.heading, this.body, this.bullets = const []});

  final String? heading;
  final String? body;
  final List<String> bullets;
}

class _LegalDocumentView extends StatelessWidget {
  const _LegalDocumentView({
    required this.title,
    this.lastUpdated,
    required this.sections,
    required this.onRefresh,
  });

  final String title;
  final String? lastUpdated;
  final List<_DocumentSection> sections;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return MoreSubpageScaffold(
      title: title,
      body: PullToRefresh(
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: PullToRefresh.physics,
          padding: EdgeInsets.fromLTRB(
            context.pagePadding,
            context.h(8),
            context.pagePadding,
            context.h(28),
          ),
          child: WarmPanel(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                context.w(18),
                context.h(18),
                context.w(18),
                context.h(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (lastUpdated != null) ...[
                    Text(
                      lastUpdated!,
                      style: TextStyle(
                        fontSize: context.sp(14.5),
                        fontWeight: FontWeight.w600,
                        color: AppColors.warm,
                      ),
                    ),
                    SizedBox(height: context.h(14)),
                  ],
                  for (final section in sections) ...[
                    if (section.heading != null) ...[
                      Text(
                        section.heading!,
                        style: TextStyle(
                          fontFamily: AppFonts.title,
                          fontSize: context.sp(18),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: context.h(8)),
                    ],
                    if (section.body != null) ...[
                      Text(
                        section.body!,
                        style: TextStyle(
                          fontSize: context.sp(15.5),
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: context.h(16)),
                    ],
                    if (section.bullets.isNotEmpty) ...[
                      for (final bullet in section.bullets)
                        Padding(
                          padding: EdgeInsets.only(
                            left: context.w(10),
                            bottom: context.h(4),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '•  ',
                                style: TextStyle(
                                  fontSize: context.sp(14),
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  bullet,
                                  style: TextStyle(
                                    fontSize: context.sp(15.5),
                                    color: AppColors.textPrimary,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: context.h(14)),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Turns a page body from the API into sections: blocks are separated by
/// blank lines, "# " starts a heading and "- " lines are bullets.
List<_DocumentSection> _parseBody(String body) {
  final sections = <_DocumentSection>[];
  for (final block in body.split(RegExp(r'\n\s*\n'))) {
    final lines = block
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) continue;
    if (lines.length == 1 && lines.first.startsWith('# ')) {
      sections.add(_DocumentSection(heading: lines.first.substring(2).trim()));
    } else if (lines.every((l) => l.startsWith('- '))) {
      sections.add(
        _DocumentSection(
          bullets: lines.map((l) => l.substring(2).trim()).toList(),
        ),
      );
    } else {
      sections.add(_DocumentSection(body: lines.join(' ')));
    }
  }
  return sections;
}

/// A legal / info page served by `GET /pages/<slug>`. It loads itself, so it
/// works from wherever it is opened.
class _RemoteLegalPage extends StatefulWidget {
  const _RemoteLegalPage({
    required this.slug,
    required this.title,
    this.showLastUpdated = true,
  });

  final String slug;
  final String title;
  final bool showLastUpdated;

  @override
  State<_RemoteLegalPage> createState() => _RemoteLegalPageState();
}

class _RemoteLegalPageState extends State<_RemoteLegalPage> {
  final MoreController controller = Get.find<MoreController>();

  @override
  void initState() {
    super.initState();
    // After this frame: it changes values that pages may be showing.
    Future.microtask(() => controller.loadPage(widget.slug));
  }

  @override
  Widget build(BuildContext context) {
    final _RemoteLegalPage(:slug, :title, :showLastUpdated) = widget;
    Future<void> refresh() => controller.loadPage(slug);
    return Obx(() {
      final page = controller.pages[slug];
      if (page == null) {
        final failed = controller.failedPages.contains(slug);
        return MoreSubpageScaffold(
          title: title,
          body: PullToRefresh.centered(
            onRefresh: refresh,
            child: failed
                ? TextButton(
                    onPressed: () => controller.loadPage(slug),
                    child: Text(MoreStrings.get('legal_load_failed')),
                  )
                : const DiaryLoading(),
          ),
        );
      }
      final updated = page.updatedAt;
      return _LegalDocumentView(
        title: page.title.isNotEmpty ? page.title : title,
        lastUpdated: showLastUpdated && updated != null
            ? MoreStrings.get('legal_last_updated', {
                'date': AppDate.long(updated.toLocal()),
              })
            : null,
        sections: _parseBody(page.body),
        onRefresh: refresh,
      );
    });
  }
}

/// About Us page.
class AboutUsView extends StatelessWidget {
  const AboutUsView({super.key});

  static const slug = 'about';

  @override
  Widget build(BuildContext context) => _RemoteLegalPage(
    slug: slug,
    title: MoreStrings.get('legal_about_title'),
    showLastUpdated: false,
  );
}

/// Terms & Conditions page.
class TermsConditionsView extends StatelessWidget {
  const TermsConditionsView({super.key});

  static const slug = 'terms';

  @override
  Widget build(BuildContext context) =>
      _RemoteLegalPage(slug: slug, title: MoreStrings.get('legal_terms_title'));
}

/// Privacy Policy page.
class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  static const slug = 'privacy';

  @override
  Widget build(BuildContext context) => _RemoteLegalPage(
    slug: slug,
    title: MoreStrings.get('legal_privacy_title'),
  );
}
