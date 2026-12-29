import 'package:material_ui/material_ui.dart';

/// Learning category shown on the dynamic dashboard.
class LearningCategory {
  const LearningCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.lessonCount,
  });

  final String id;
  final String name;
  final IconData icon;
  final int lessonCount;
}

/// Creative Commons license reference entry.
class CreativeCommonsLicense {
  const CreativeCommonsLicense({
    required this.code,
    required this.title,
    required this.summary,
    required this.allowsCommercial,
    required this.allowsDerivatives,
    required this.requiresShareAlike,
  });

  final String code;
  final String title;
  final String summary;
  final bool allowsCommercial;
  final bool allowsDerivatives;
  final bool requiresShareAlike;
}

/// Popular legal awareness or licensing topic.
class PopularTopic {
  const PopularTopic({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.categoryLabel,
    required this.readMinutes,
    required this.summary,
    required this.routePath,
  });

  final String id;
  final String title;
  final String categoryId;
  final String categoryLabel;
  final int readMinutes;
  final String summary;
  final String routePath;
}

/// Rotating daily legal tip.
class DailyLegalTip {
  const DailyLegalTip({
    required this.id,
    required this.title,
    required this.body,
    required this.tag,
  });

  final String id;
  final String title;
  final String body;
  final String tag;
}

/// Multiple-choice quiz question for dashboard quick quizzes.
class QuickQuizQuestion {
  const QuickQuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
}

/// Interactive quiz module available from the dashboard.
class DashboardQuiz {
  const DashboardQuiz({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.category,
    required this.questions,
  });

  final String id;
  final String title;
  final String difficulty;
  final String category;
  final List<QuickQuizQuestion> questions;
}

/// Curated offline-first content backing the LICENSIA dynamic dashboard.
abstract final class DashboardContent {
  static const List<LearningCategory> categories = <LearningCategory>[
    LearningCategory(
      id: 'all',
      name: 'All Topics',
      icon: Icons.apps_rounded,
      lessonCount: 18,
    ),
    LearningCategory(
      id: 'creative_commons',
      name: 'Creative Commons',
      icon: Icons.copyright_rounded,
      lessonCount: 6,
    ),
    LearningCategory(
      id: 'open_source',
      name: 'Open Source',
      icon: Icons.code_rounded,
      lessonCount: 4,
    ),
    LearningCategory(
      id: 'business',
      name: 'Business Permits',
      icon: Icons.business_center_rounded,
      lessonCount: 4,
    ),
    LearningCategory(
      id: 'compliance',
      name: 'Legal Compliance',
      icon: Icons.gavel_rounded,
      lessonCount: 4,
    ),
  ];

  static const List<CreativeCommonsLicense> creativeCommonsLicenses =
      <CreativeCommonsLicense>[
    CreativeCommonsLicense(
      code: 'CC BY',
      title: 'Attribution',
      summary:
          'Distribute, remix, adapt, and build upon the material in any medium or format, even commercially, as long as attribution is given.',
      allowsCommercial: true,
      allowsDerivatives: true,
      requiresShareAlike: false,
    ),
    CreativeCommonsLicense(
      code: 'CC BY-SA',
      title: 'Attribution-ShareAlike',
      summary:
          'Allows commercial reuse and adaptations, provided credit is given and new creations are licensed under identical terms.',
      allowsCommercial: true,
      allowsDerivatives: true,
      requiresShareAlike: true,
    ),
    CreativeCommonsLicense(
      code: 'CC BY-NC',
      title: 'Attribution-NonCommercial',
      summary:
          'Allows remixing and adaptation for non-commercial purposes only, with mandatory credit to the original creator.',
      allowsCommercial: false,
      allowsDerivatives: true,
      requiresShareAlike: false,
    ),
    CreativeCommonsLicense(
      code: 'CC BY-ND',
      title: 'Attribution-NoDerivatives',
      summary:
          'Permits copying and distribution (including commercial use) only in unadapted form with creator attribution.',
      allowsCommercial: true,
      allowsDerivatives: false,
      requiresShareAlike: false,
    ),
    CreativeCommonsLicense(
      code: 'CC BY-NC-SA',
      title: 'Attribution-NonCommercial-ShareAlike',
      summary:
          'Permits non-commercial adaptations with credit, and requires derivatives to carry the same CC BY-NC-SA license.',
      allowsCommercial: false,
      allowsDerivatives: true,
      requiresShareAlike: true,
    ),
    CreativeCommonsLicense(
      code: 'CC BY-NC-ND',
      title: 'Attribution-NonCommercial-NoDerivatives',
      summary:
          'Most restrictive CC license: others may download and share unadapted work non-commercially with proper credit.',
      allowsCommercial: false,
      allowsDerivatives: false,
      requiresShareAlike: false,
    ),
  ];

  static const List<PopularTopic> popularTopics = <PopularTopic>[
    PopularTopic(
      id: 'topic_cc_tasl',
      title: 'How to Attribute Creative Commons Works (TASL)',
      categoryId: 'creative_commons',
      categoryLabel: 'Creative Commons',
      readMinutes: 4,
      summary:
          'Include Title, Author, Source link, and License version whenever reusing CC-licensed content.',
      routePath: '/licenses',
    ),
    PopularTopic(
      id: 'topic_oss_mit_gpl',
      title: 'MIT vs Apache 2.0 vs GPL: Choosing Software Licenses',
      categoryId: 'open_source',
      categoryLabel: 'Open Source',
      readMinutes: 6,
      summary:
          'Compare permissive and copyleft obligations before shipping commercial mobile or web apps.',
      routePath: '/licenses',
    ),
    PopularTopic(
      id: 'topic_trade_renewal',
      title: 'Trade License Renewal Timelines & Grace Periods',
      categoryId: 'business',
      categoryLabel: 'Business Permits',
      readMinutes: 5,
      summary:
          'Avoid late penalties by preparing renewal documentation 30 days ahead of statutory expiry.',
      routePath: '/applications',
    ),
    PopularTopic(
      id: 'topic_audit_ready',
      title: 'Preparing Digital Compliance Records for Audits',
      categoryId: 'compliance',
      categoryLabel: 'Legal Compliance',
      readMinutes: 5,
      summary:
          'Organize license certificates, attribution notices, and renewal receipts in one audit trail.',
      routePath: '/compliance',
    ),
  ];

  static const List<DailyLegalTip> dailyTips = <DailyLegalTip>[
    DailyLegalTip(
      id: 'tip_1',
      title: 'Remember TASL for Creative Commons Attribution',
      body:
          'Proper CC attribution always lists four elements: Title, Author, Source URL, and License link (e.g., CC BY 4.0).',
      tag: 'Creative Commons',
    ),
    DailyLegalTip(
      id: 'tip_2',
      title: 'NonCommercial (NC) Applies to Use, Not the User',
      body:
          'Even a non-profit cannot use a CC BY-NC asset in a primarily commercial campaign, while commercial entities must verify scope carefully.',
      tag: 'Licensing Law',
    ),
    DailyLegalTip(
      id: 'tip_3',
      title: 'Keep Open-Source License Notices in Release Builds',
      body:
          'Permissive licenses like MIT and Apache 2.0 require retaining copyright and license notices in distributed Android APKs and Web apps.',
      tag: 'Open Source',
    ),
    DailyLegalTip(
      id: 'tip_4',
      title: 'Track Renewal Windows 30 Days Early',
      body:
          'Initiating permit renewals a month before expiry protects against processing queues and statutory late fees.',
      tag: 'Compliance',
    ),
  ];

  static const List<DashboardQuiz> quizzes = <DashboardQuiz>[
    DashboardQuiz(
      id: 'quiz_cc_basics',
      title: 'Creative Commons Mastery',
      difficulty: 'Beginner',
      category: 'Creative Commons',
      questions: <QuickQuizQuestion>[
        QuickQuizQuestion(
          prompt: 'What does the "SA" stand for in CC BY-SA?',
          options: [
            'ShareAlike',
            'Strict Attribution',
            'Standard Access',
            'Source Archived',
          ],
          correctIndex: 0,
        ),
        QuickQuizQuestion(
          prompt: 'Which CC license prohibits both commercial use and adaptations?',
          options: ['CC BY', 'CC BY-NC', 'CC BY-NC-ND', 'CC BY-SA'],
          correctIndex: 2,
        ),
        QuickQuizQuestion(
          prompt: 'What are the four TASL elements of good CC attribution?',
          options: [
            'Type, Area, Size, Link',
            'Title, Author, Source, License',
            'Time, Agency, Stamp, Law',
            'Tag, Account, Share, Log',
          ],
          correctIndex: 1,
        ),
      ],
    ),
    DashboardQuiz(
      id: 'quiz_compliance',
      title: 'Licensing & Compliance Essentials',
      difficulty: 'Intermediate',
      category: 'Legal Compliance',
      questions: <QuickQuizQuestion>[
        QuickQuizQuestion(
          prompt: 'When is the safest time to start a business license renewal?',
          options: [
            'After expiry',
            '30 days before expiry',
            'Only after a notice arrives',
            'Every 5 years regardless of term',
          ],
          correctIndex: 1,
        ),
        QuickQuizQuestion(
          prompt: 'Which open-source license requires preserving the copyright notice?',
          options: [
            'MIT License',
            'No license requires notices',
            'Only proprietary licenses',
            'None of the above',
          ],
          correctIndex: 0,
        ),
      ],
    ),
  ];
}
