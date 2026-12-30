/// Assessment phase: before learning (baseline) or after learning (reassessment).
enum AssessmentPhase { pre, post }

/// Competency area tracked across Pre- and Post-Learning assessments.
class AssessmentDomain {
  const AssessmentDomain({
    required this.id,
    required this.label,
    required this.studyTip,
    required this.recommendedRoute,
  });

  final String id;
  final String label;
  final String studyTip;
  final String recommendedRoute;
}

/// Question tagged with a specific competency domain for targeted diagnostics.
class AssessmentQuestion {
  const AssessmentQuestion({
    required this.id,
    required this.domainId,
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String id;
  final String domainId;
  final String prompt;
  final List<String> options;
  final int correctIndex;
}

/// Recorded result for a Pre-Learning or Post-Learning assessment attempt.
class AssessmentAttempt {
  const AssessmentAttempt({
    required this.phase,
    required this.totalScore,
    required this.totalQuestions,
    required this.domainScores,
    required this.domainTotals,
    required this.completedAt,
  });

  final AssessmentPhase phase;
  final int totalScore;
  final int totalQuestions;
  final Map<String, int> domainScores;
  final Map<String, int> domainTotals;
  final String completedAt;

  int get percentage => totalQuestions <= 0
      ? 0
      : ((totalScore / totalQuestions) * 100).round().clamp(0, 100);

  int domainPercentage(String domainId) {
    final total = domainTotals[domainId] ?? 0;
    if (total <= 0) return 0;
    final score = domainScores[domainId] ?? 0;
    return ((score / total) * 100).round().clamp(0, 100);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'phase': phase.name,
        'totalScore': totalScore,
        'totalQuestions': totalQuestions,
        'domainScores': domainScores,
        'domainTotals': domainTotals,
        'completedAt': completedAt,
      };

  factory AssessmentAttempt.fromJson(Map<String, dynamic> json) {
    Map<String, int> parseIntMap(dynamic raw) {
      if (raw is! Map) return <String, int>{};
      return raw.map(
        (key, value) => MapEntry(key.toString(), (value as num?)?.toInt() ?? 0),
      );
    }

    return AssessmentAttempt(
      phase: json['phase'] == 'post'
          ? AssessmentPhase.post
          : AssessmentPhase.pre,
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 8,
      domainScores: parseIntMap(json['domainScores']),
      domainTotals: parseIntMap(json['domainTotals']),
      completedAt: (json['completedAt'] as String?) ?? '',
    );
  }
}

/// Before-vs-After comparison for a single competency domain.
class DomainComparison {
  const DomainComparison({
    required this.domain,
    required this.prePercent,
    required this.postPercent,
    required this.latestPercent,
    required this.improvementDelta,
    required this.requiresImprovement,
  });

  final AssessmentDomain domain;
  final int? prePercent;
  final int? postPercent;
  final int latestPercent;
  final int? improvementDelta;
  final bool requiresImprovement;
}

/// Aggregate comparison between Pre-Learning and Post-Learning assessments.
class AssessmentComparison {
  const AssessmentComparison({
    required this.pre,
    required this.post,
    required this.domains,
  });

  final AssessmentAttempt? pre;
  final AssessmentAttempt? post;
  final List<DomainComparison> domains;

  bool get hasPre => pre != null;
  bool get hasPost => post != null;
  bool get hasBoth => pre != null && post != null;

  /// Percentage-point improvement (Post % - Pre %).
  int? get improvementPoints =>
      hasBoth ? (post!.percentage - pre!.percentage) : null;

  /// Formatted signed improvement label (e.g. "+50%", "0%", "-12%").
  String get formattedImprovement {
    final diff = improvementPoints;
    if (diff == null) return 'Pending';
    if (diff > 0) return '+$diff%';
    return '$diff%';
  }

  /// Domains where the learner's latest score is below 75%, sorted lowest first.
  List<DomainComparison> get areasRequiringImprovement {
    final weak = domains.where((d) => d.requiresImprovement).toList()
      ..sort((a, b) => a.latestPercent.compareTo(b.latestPercent));
    return weak;
  }

  factory AssessmentComparison.compute({
    required AssessmentAttempt? pre,
    required AssessmentAttempt? post,
  }) {
    final rows = <DomainComparison>[];
    for (final domain in AssessmentBank.domains) {
      final prePct = pre?.domainPercentage(domain.id);
      final postPct = post?.domainPercentage(domain.id);
      final latest = postPct ?? prePct ?? 0;
      final delta =
          (prePct != null && postPct != null) ? (postPct - prePct) : null;
      rows.add(
        DomainComparison(
          domain: domain,
          prePercent: prePct,
          postPercent: postPct,
          latestPercent: latest,
          improvementDelta: delta,
          requiresImprovement: (pre != null || post != null) && latest < 75,
        ),
      );
    }
    return AssessmentComparison(pre: pre, post: post, domains: rows);
  }
}

/// Curated 4-domain Pre-Learning and Post-Learning benchmark assessments.
abstract final class AssessmentBank {
  static const List<AssessmentDomain> domains = <AssessmentDomain>[
    AssessmentDomain(
      id: 'domain_copyright',
      label: 'Copyright & Ownership',
      studyTip:
          'Review automatic copyright protection, work-for-hire, and Public Domain boundaries in the Licenses Legal Guide.',
      recommendedRoute: '/licenses',
    ),
    AssessmentDomain(
      id: 'domain_cc',
      label: 'Creative Commons Rules',
      studyTip:
          'Compare all 6 CC 4.0 licenses (BY, SA, NC, ND) side-by-side in the Comparison Table.',
      recommendedRoute: '/cc-compare',
    ),
    AssessmentDomain(
      id: 'domain_attribution',
      label: 'Attribution (TASL)',
      studyTip:
          'Practice Title, Author, Source, License credits using the Practical Examples & Attribution Builder.',
      recommendedRoute: '/applications',
    ),
    AssessmentDomain(
      id: 'domain_compliance',
      label: 'Commercial & Compliance',
      studyTip:
          'Complete the Intermediate & Advanced Learning Modules on commercial boundaries, MIT notices, and audits.',
      recommendedRoute: '/compliance',
    ),
  ];

  static const List<AssessmentQuestion> preQuestions = <AssessmentQuestion>[
    AssessmentQuestion(
      id: 'pre_1',
      domainId: 'domain_copyright',
      prompt: 'When does copyright protection begin for an original work?',
      options: <String>[
        'Automatically the moment it is created in fixed form',
        'Only after paying a government registration fee',
        'Only after publishing it on social media',
        'Only after 1 year of public display',
      ],
      correctIndex: 0,
    ),
    AssessmentQuestion(
      id: 'pre_2',
      domainId: 'domain_copyright',
      prompt: 'Which statement about the Public Domain is accurate?',
      options: <String>[
        'Any image on Google Images is Public Domain',
        'Public Domain works have no exclusive copyright restrictions',
        'Public Domain works cannot be used commercially',
        'Public Domain works require annual royalty payments',
      ],
      correctIndex: 1,
    ),
    AssessmentQuestion(
      id: 'pre_3',
      domainId: 'domain_cc',
      prompt: 'What does the "NC" badge require in a Creative Commons license?',
      options: <String>[
        'No Copying allowed',
        'Non-Commercial use only',
        'No Credit required',
        'National Copyright only',
      ],
      correctIndex: 1,
    ),
    AssessmentQuestion(
      id: 'pre_4',
      domainId: 'domain_cc',
      prompt: 'What does "SA" (ShareAlike) require when you remix a work?',
      options: <String>[
        'License your derivative under the same CC license terms',
        'Keep the derivative strictly private',
        'Remove the original author’s name',
        'Sell the remix only to schools',
      ],
      correctIndex: 0,
    ),
    AssessmentQuestion(
      id: 'pre_5',
      domainId: 'domain_attribution',
      prompt: 'What are the four elements of TASL attribution?',
      options: <String>[
        'Title, Author, Source, License',
        'Type, Area, Size, Link',
        'Topic, Agency, Stamp, Law',
        'Tag, Account, Share, Log',
      ],
      correctIndex: 0,
    ),
    AssessmentQuestion(
      id: 'pre_6',
      domainId: 'domain_attribution',
      prompt: 'If you crop a CC BY 4.0 photo, what must your credit include?',
      options: <String>[
        'Only "Photo from Internet"',
        'Full TASL credit plus a note indicating changes were made',
        'Nothing, because cropping removes copyright',
        'Only the file resolution',
      ],
      correctIndex: 1,
    ),
    AssessmentQuestion(
      id: 'pre_7',
      domainId: 'domain_compliance',
      prompt: 'Can you use a CC BY-NC-ND graphic in a paid ad campaign?',
      options: <String>[
        'Yes, if you credit the author',
        'No, commercial ad campaigns violate the NC restriction',
        'Yes, if you crop out the footer',
        'Yes, if it was free to download',
      ],
      correctIndex: 1,
    ),
    AssessmentQuestion(
      id: 'pre_8',
      domainId: 'domain_compliance',
      prompt: 'What is required when shipping an MIT-licensed library in an app?',
      options: <String>[
        'Open-source your entire proprietary codebase',
        'Preserve the original copyright and MIT license notice',
        'Pay royalties per download',
        'Delete all license files before release',
      ],
      correctIndex: 1,
    ),
  ];

  static const List<AssessmentQuestion> postQuestions = <AssessmentQuestion>[
    AssessmentQuestion(
      id: 'post_1',
      domainId: 'domain_copyright',
      prompt: 'Who typically owns copyright in artwork made by a freelancer without a written IP transfer?',
      options: <String>[
        'The freelance creator retains copyright until transferred in writing',
        'The client automatically owns all rights upon invoice payment',
        'The artwork automatically enters the Public Domain',
        'The social media platform where it is uploaded',
      ],
      correctIndex: 0,
    ),
    AssessmentQuestion(
      id: 'post_2',
      domainId: 'domain_copyright',
      prompt: 'What is the purpose of a CC0 dedication?',
      options: <String>[
        'Restrict a work to non-commercial schools',
        'Dedicate a work to the Public Domain worldwide without restrictions',
        'Forbid all adaptations and translations',
        'Require paid commercial licensing',
      ],
      correctIndex: 1,
    ),
    AssessmentQuestion(
      id: 'post_3',
      domainId: 'domain_cc',
      prompt: 'Which CC license allows commercial sharing ONLY in completely unmodified form?',
      options: <String>[
        'CC BY-NC',
        'CC BY-ND',
        'CC BY-SA',
        'CC BY-NC-SA',
      ],
      correctIndex: 1,
    ),
    AssessmentQuestion(
      id: 'post_4',
      domainId: 'domain_cc',
      prompt: 'Which Creative Commons license is the most restrictive?',
      options: <String>[
        'CC BY-NC-ND',
        'CC BY',
        'CC BY-SA',
        'CC BY-NC',
      ],
      correctIndex: 0,
    ),
    AssessmentQuestion(
      id: 'post_5',
      domainId: 'domain_attribution',
      prompt: 'Where should attribution be placed when using CC BY-NC music in a non-profit podcast?',
      options: <String>[
        'In episode show notes (with TASL links) and audio credits',
        'Nowhere, because audio has no text',
        'Only in a private internal folder',
        'Writing "Credit to owner" in a hashtag',
      ],
      correctIndex: 0,
    ),
    AssessmentQuestion(
      id: 'post_6',
      domainId: 'domain_attribution',
      prompt: 'Why is an academic citation alone (e.g., "Rao et al., 2025") incomplete for a CC BY figure?',
      options: <String>[
        'It omits the CC BY 4.0 license notice/link and any adaptation note',
        'Academic papers cannot be licensed under CC BY',
        'Figures do not require author names',
        'CC BY forbids citing DOIs',
      ],
      correctIndex: 0,
    ),
    AssessmentQuestion(
      id: 'post_7',
      domainId: 'domain_compliance',
      prompt: 'An NGO wants to overlay its logo onto a CC BY-NC-ND poster. Is this allowed?',
      options: <String>[
        'Yes, non-profits are exempt from ND rules',
        'No, overlaying a logo modifies the work and violates NoDerivatives (ND)',
        'Yes, if credited in comments',
        'Yes, if posted only on LinkedIn',
      ],
      correctIndex: 1,
    ),
    AssessmentQuestion(
      id: 'post_8',
      domainId: 'domain_compliance',
      prompt: 'Which practice best prepares a software team for licensing compliance audits?',
      options: <String>[
        'Maintain an asset & dependency ledger with URLs, licenses, and permissions',
        'Rely on memory after publishing the APK',
        'Strip third-party license notices to reduce APK size',
        'Assume free downloads never have commercial restrictions',
      ],
      correctIndex: 0,
    ),
  ];

  static List<AssessmentQuestion> questionsFor(AssessmentPhase phase) =>
      phase == AssessmentPhase.pre ? preQuestions : postQuestions;

  static AssessmentDomain domainById(String id) {
    return domains.firstWhere(
      (d) => d.id == id,
      orElse: () => domains.first,
    );
  }
}
