import 'package:flutter/material.dart';

import '../../../core/screen_size.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/more_subpage_scaffold.dart';

class _DocumentSection {
  const _DocumentSection({
    this.heading,
    this.body,
    this.bullets = const [],
  });

  final String? heading;
  final String? body;
  final List<String> bullets;
}

class _LegalDocumentView extends StatelessWidget {
  const _LegalDocumentView({
    required this.title,
    this.lastUpdated,
    required this.sections,
  });

  final String title;
  final String? lastUpdated;
  final List<_DocumentSection> sections;

  @override
  Widget build(BuildContext context) {
    return MoreSubpageScaffold(
      title: title,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          context.pagePadding,
          context.h(8),
          context.pagePadding,
          context.h(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (lastUpdated != null) ...[
              Text(
                lastUpdated!,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: context.sp(13.5),
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: context.h(18)),
            ],
            for (final section in sections) ...[
              if (section.heading != null) ...[
                Text(
                  section.heading!,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(14.5),
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: context.h(8)),
              ],
              if (section.body != null) ...[
                Text(
                  section.body!,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: context.sp(13.5),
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
                              fontFamily: 'Georgia',
                              fontSize: context.sp(13.5),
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
    );
  }
}

/// Stateless About Us page.
class AboutUsView extends StatelessWidget {
  const AboutUsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalDocumentView(
      title: 'About Us',
      sections: [
        _DocumentSection(
          body:
              "Welcome to Mom's Diary, a special place to capture, save, and cherish life's most beautiful moments. We believe every little milestone, smile, and memory deserves to be remembered. Our mission is to help mothers preserve their motherhood journey through photos, videos, personal notes, and heartfelt stories. Because every memory tells a story, and every story deserves to last forever.",
        ),
        _DocumentSection(
          heading: 'Our Mission',
          body:
              "Our mission is to make preserving memories simple and meaningful. We want every mother to have a safe and personal space to document her child's growth, celebrate milestones, and keep precious memories alive.",
        ),
        _DocumentSection(
          heading: "Why Mom's Diary?",
          body:
              "Every moment matters, from the first smile to the first steps. Mom's Diary brings all these special moments together in one place, making it easy to record, organize, and revisit your family's beautiful journey.",
        ),
        _DocumentSection(
          heading: 'Third-Party Services',
          body:
              'Some app features may integrate with secure third-party services (like Google or Apple Sign-In). We never share your financial data without your consent.',
        ),
        _DocumentSection(
          heading: 'Our Promise',
          body:
              'We believe your memories are priceless. That’s why we aim to provide a simple, secure, and easy-to-use platform where your stories, photos, and special moments can stay with you for years to come.',
        ),
      ],
    );
  }
}

/// Stateless Terms & Conditions page.
class TermsConditionsView extends StatelessWidget {
  const TermsConditionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalDocumentView(
      title: 'Terms & Conditions',
      lastUpdated: 'Last Updated: November 25, 2026',
      sections: [
        _DocumentSection(
          heading: 'Acceptance of Terms',
          body:
              "By using Mom's Diary, you agree to follow these terms and conditions.",
        ),
        _DocumentSection(
          heading: 'Account Registration',
          body:
              'You are responsible for providing accurate information and keeping your account credentials secure.',
        ),
        _DocumentSection(
          heading: 'App Usage',
          body:
              "You may use Mom's Diary to create diary entries, upload photos, save memories, and manage child profiles for personal purposes.",
        ),
        _DocumentSection(
          heading: 'Subscription & Payments',
          body:
              "Some features require a paid subscription. Subscription fees, renewals, and cancellations are subject to your selected plan and payment provider's terms.",
        ),
        _DocumentSection(
          heading: 'User Content',
          body:
              'You retain ownership of the photos, videos, notes, and memories you upload. You are responsible for the content you share.',
        ),
        _DocumentSection(
          heading: 'Account Termination',
          body:
              'We reserve the right to restrict or terminate accounts that violate these terms.',
        ),
        _DocumentSection(
          heading: 'Changes to Terms',
          body:
              'We may update these terms from time to time. Continued use of the app means you accept the updated terms.',
        ),
        _DocumentSection(
          heading: 'Contact Us',
          body:
              'If you have questions about these terms, please contact our support team.',
        ),
      ],
    );
  }
}

/// Stateless Privacy Policy page.
class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LegalDocumentView(
      title: 'Privacy Policy',
      lastUpdated: 'Last Updated: November 25, 2026',
      sections: [
        _DocumentSection(
          heading: 'Information We Collect',
          body:
              'We may collect your name, email address, account details, diary entries, photos, videos, and other information you provide.',
        ),
        _DocumentSection(
          heading: 'How We Use Your Information',
          bullets: [
            'Manage your account.',
            'Save your diary entries and memories.',
            'Provide app features and services.',
            'Improve your user experience.',
            'Manage subscriptions and payments.',
          ],
        ),
        _DocumentSection(
          heading: 'Data Protection',
          body:
              'We take reasonable steps to protect your personal information and keep your memories secure.',
        ),
        _DocumentSection(
          heading: 'Information Sharing',
          body:
              'We do not sell your personal information. We may share necessary information with trusted service providers to operate our services.',
        ),
        _DocumentSection(
          heading: 'Your Data & Privacy',
          body:
              'You can manage your personal information and request account or data deletion through the available account settings or support channels.',
        ),
        _DocumentSection(
          heading: "Children's Information",
          body:
              "Mom's Diary allows parents to save information, photos, and memories about their children. Parents are responsible for ensuring that the content they upload is appropriate and shared lawfully.",
        ),
        _DocumentSection(
          heading: 'Policy Updates',
          body:
              'We may update this Privacy Policy when necessary. Any changes will be reflected on this page.',
        ),
        _DocumentSection(
          heading: 'Contact Us',
          body:
              'If you have questions about your privacy, please contact our support team.',
        ),
      ],
    );
  }
}
