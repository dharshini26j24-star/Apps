import '../../licenses/data/legal_concepts_data.dart';

/// Curriculum difficulty tier for LICENSIA learning modules.
enum LearningLevel { beginner, intermediate, advanced }

/// Individual structured lesson with illustration, key concepts, and example.
class LearningLesson {
  const LearningLesson({
    required this.id,
    required this.moduleId,
    required this.level,
    required this.title,
    required this.durationMinutes,
    required this.summary,
    required this.keyPoints,
    required this.practicalExampleTitle,
    required this.practicalExample,
    required this.illustrationType,
  });

  final String id;
  final String moduleId;
  final LearningLevel level;
  final String title;
  final int durationMinutes;
  final String summary;
  final List<String> keyPoints;
  final String practicalExampleTitle;
  final String practicalExample;
  final ConceptIllustrationType illustrationType;
}

/// Grouped learning module for a specific difficulty tier.
class LearningModule {
  const LearningModule({
    required this.id,
    required this.level,
    required this.title,
    required this.subtitle,
    required this.lessons,
  });

  final String id;
  final LearningLevel level;
  final String title;
  final String subtitle;
  final List<LearningLesson> lessons;

  String get levelLabel {
    switch (level) {
      case LearningLevel.beginner:
        return 'Beginner';
      case LearningLevel.intermediate:
        return 'Intermediate';
      case LearningLevel.advanced:
        return 'Advanced';
    }
  }
}

/// Complete Beginner, Intermediate, and Advanced LICENSIA curriculum (9 lessons).
abstract final class LearningModulesData {
  static const List<LearningModule> modules = <LearningModule>[
    LearningModule(
      id: 'mod_beginner',
      level: LearningLevel.beginner,
      title: 'Beginner Track — Licensing & Copyright Foundations',
      subtitle:
          'Start here to master automatic copyright, Creative Commons icons, and public domain basics.',
      lessons: <LearningLesson>[
        LearningLesson(
          id: 'les_beg_1',
          moduleId: 'mod_beginner',
          level: LearningLevel.beginner,
          title: 'How Copyright Protects Your Work Automatically',
          durationMinutes: 5,
          summary:
              'Learn what triggers copyright protection, what types of creative works are covered, and why "found online" does not mean free to copy.',
          keyPoints: <String>[
            'Copyright begins automatically when an original work is fixed in tangible or digital form.',
            'Protects expression (text, photos, music, code), not bare ideas or raw facts.',
            'You need permission or a valid license before republishing someone else’s work.',
          ],
          practicalExampleTitle: 'Example: Original App Screenshots & Blog Copy',
          practicalExample:
              'A student writes a study guide and draws custom diagrams. Both are protected by copyright immediately—no registration form is needed to stop unauthorized copying.',
          illustrationType: ConceptIllustrationType.copyright,
        ),
        LearningLesson(
          id: 'les_beg_2',
          moduleId: 'mod_beginner',
          level: LearningLevel.beginner,
          title: 'Reading Creative Commons Badges (BY, SA, NC, ND)',
          durationMinutes: 6,
          summary:
              'Decode the four modular Creative Commons building blocks so you can recognize any license at a glance.',
          keyPoints: <String>[
            'BY (Attribution): Always credit the creator.',
            'SA (ShareAlike): Share adaptations under the same license.',
            'NC (NonCommercial): No commercial advantage or monetary gain.',
            'ND (NoDerivatives): Share only in unmodified form.',
          ],
          practicalExampleTitle: 'Example: Picking Slides for a Class Workshop',
          practicalExample:
              'A slide deck labeled CC BY-NC 4.0 can be translated and adapted for a free university workshop as long as credit is included and no commercial fee is charged.',
          illustrationType: ConceptIllustrationType.creativeCommons,
        ),
        LearningLesson(
          id: 'les_beg_3',
          moduleId: 'mod_beginner',
          level: LearningLevel.beginner,
          title: 'Public Domain & CC0 Safety Essentials',
          durationMinutes: 4,
          summary:
              'Understand when works enter the Public Domain and how to verify CC0 dedications before reusing assets.',
          keyPoints: <String>[
            'Public Domain works carry no exclusive copyright restrictions.',
            'CC0 lets creators waive copyright worldwide for unrestricted reuse.',
            'Always verify the source—re-uploaded images on free sites may still be copyrighted.',
          ],
          practicalExampleTitle: 'Example: Using NASA Imagery in an App',
          practicalExample:
              'An astronomy app embeds NASA public-domain photographs on its welcome banner with zero royalty fees, while still avoiding NASA trademark logos.',
          illustrationType: ConceptIllustrationType.publicDomain,
        ),
      ],
    ),
    LearningModule(
      id: 'mod_intermediate',
      level: LearningLevel.intermediate,
      title: 'Intermediate Track — Attribution, Remixes & Commercial Rules',
      subtitle:
          'Apply TASL attribution accurately, evaluate NonCommercial boundaries, and handle adaptations safely.',
      lessons: <LearningLesson>[
        LearningLesson(
          id: 'les_int_1',
          moduleId: 'mod_intermediate',
          level: LearningLevel.intermediate,
          title: 'Mastering TASL Attribution Across Media Formats',
          durationMinutes: 7,
          summary:
              'Craft compliant attribution lines for blogs, YouTube videos, podcasts, slides, and academic figures.',
          keyPoints: <String>[
            'TASL stands for Title, Author, Source URL, and License link.',
            'Always indicate if you cropped, translated, or modified the original work.',
            'Place attribution close to the asset or in standard credits/show notes.',
          ],
          practicalExampleTitle: 'Example: Cropped Photo in a Web Portal',
          practicalExample:
              'Credit reads: "City Skyline" by A. Nair (source URL), CC BY 4.0 (license URL). Cropped to 16:9 banner.',
          illustrationType: ConceptIllustrationType.permission,
        ),
        LearningLesson(
          id: 'les_int_2',
          moduleId: 'mod_intermediate',
          level: LearningLevel.intermediate,
          title: 'Commercial vs NonCommercial Boundaries',
          durationMinutes: 8,
          summary:
              'Evaluate real-world monetization edge cases—ads, sponsorships, paid apps, and non-profit fundraisers.',
          keyPoints: <String>[
            'NC focuses on the nature of the use, not just whether you are a non-profit or individual.',
            'Ad-monetized websites and paid mobile apps are generally commercial uses.',
            'When unsure, either choose CC BY / CC0 assets or request written commercial permission.',
          ],
          practicalExampleTitle: 'Example: Ad-Supported Blog Using CC BY-NC',
          practicalExample:
              'Replacing a CC BY-NC photo with a CC BY 4.0 photo on an ad-monetized news blog eliminates NonCommercial infringement risk.',
          illustrationType: ConceptIllustrationType.restrictions,
        ),
        LearningLesson(
          id: 'les_int_3',
          moduleId: 'mod_intermediate',
          level: LearningLevel.intermediate,
          title: 'Adapting Works Safely Under ShareAlike & NoDerivatives',
          durationMinutes: 7,
          summary:
              'Know when an edit becomes an adaptation, how ShareAlike propagates, and when ND stops redistribution.',
          keyPoints: <String>[
            'Translations, remixes, and substantial edits create derivative works.',
            'Under CC BY-SA, derivatives must adopt the same CC BY-SA license.',
            'Under CC BY-ND, you may edit privately but cannot publicly share the adapted result.',
          ],
          practicalExampleTitle: 'Example: Translating an Open Handbook',
          practicalExample:
              'Translating a CC BY-SA 4.0 guide into Hindi is allowed, and the Hindi PDF must also carry a CC BY-SA 4.0 notice.',
          illustrationType: ConceptIllustrationType.licensing,
        ),
      ],
    ),
    LearningModule(
      id: 'mod_advanced',
      level: LearningLevel.advanced,
      title: 'Advanced Track — Software Licenses, IP Ownership & Audits',
      subtitle:
          'Navigate enterprise compliance, open-source package compatibility, contractor IP, and audit readiness.',
      lessons: <LearningLesson>[
        LearningLesson(
          id: 'les_adv_1',
          moduleId: 'mod_advanced',
          level: LearningLevel.advanced,
          title: 'Open-Source Software vs Creative Commons Compatibility',
          durationMinutes: 10,
          summary:
              'Why software code uses MIT, Apache 2.0, or GPL instead of CC licenses, and how to combine dependencies cleanly.',
          keyPoints: <String>[
            'Creative Commons recommends dedicated software licenses (MIT, Apache 2.0, GPL) for source code.',
            'Permissive licenses (MIT/BSD/Apache) allow commercial apps while keeping copyright notices.',
            'Copyleft licenses (GPL) require disclosing derivative source code under matching terms.',
          ],
          practicalExampleTitle: 'Example: Shipping a Flutter APK + Web Portal',
          practicalExample:
              'LICENSIA ships MIT/BSD Flutter packages in its Android APK and Web build by preserving package license notices in an About/Licenses ledger.',
          illustrationType: ConceptIllustrationType.licensing,
        ),
        LearningLesson(
          id: 'les_adv_2',
          moduleId: 'mod_advanced',
          level: LearningLevel.advanced,
          title: 'Ownership, Work-for-Hire & Contractor IP Agreements',
          durationMinutes: 9,
          summary:
              'Avoid ownership disputes between founders, employees, and freelancers through clear written assignments.',
          keyPoints: <String>[
            'Employee creations made within job scope typically belong to the employer.',
            'Independent contractors retain copyright unless a written agreement assigns ownership.',
            'Track third-party stock, font, and icon licenses separately from proprietary IP.',
          ],
          practicalExampleTitle: 'Example: Commissioning Brand Artwork',
          practicalExample:
              'A startup signs a written IP assignment with a freelance illustrator so the company legally owns its app icon and brand illustrations.',
          illustrationType: ConceptIllustrationType.ownership,
        ),
        LearningLesson(
          id: 'les_adv_3',
          moduleId: 'mod_advanced',
          level: LearningLevel.advanced,
          title: 'Compliance Audits & Attribution Record-Keeping',
          durationMinutes: 8,
          summary:
              'Build a repeatable compliance checklist and asset register so your organization passes legal audits smoothly.',
          keyPoints: <String>[
            'Maintain a central inventory listing every third-party asset, URL, license, and date.',
            'Archive written permission emails alongside project release records.',
            'Audit attribution placement before every major APK or Web release.',
          ],
          practicalExampleTitle: 'Example: Pre-Release Asset Audit Log',
          practicalExample:
              'Before releasing v1.0, the team reviews its asset ledger confirming every photo, font, and library has verified license proof and proper notices.',
          illustrationType: ConceptIllustrationType.permission,
        ),
      ],
    ),
  ];

  static List<LearningLesson> get allLessons =>
      modules.expand((m) => m.lessons).toList();

  static int get totalLessonCount => allLessons.length;
}
