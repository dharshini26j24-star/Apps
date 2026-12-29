import 'package:material_ui/material_ui.dart';

/// Visual diagram style rendered by [ConceptIllustration].
enum ConceptIllustrationType {
  copyright,
  creativeCommons,
  ownership,
  permission,
  restrictions,
  licensing,
  publicDomain,
}

/// Plain-language legal concept with visual illustration and practical example.
class LegalConcept {
  const LegalConcept({
    required this.id,
    required this.title,
    required this.tagline,
    required this.simpleExplanation,
    required this.practicalExampleTitle,
    required this.practicalExampleScenario,
    required this.doPoints,
    required this.dontPoints,
    required this.illustrationType,
    required this.icon,
  });

  final String id;
  final String title;
  final String tagline;
  final String simpleExplanation;
  final String practicalExampleTitle;
  final String practicalExampleScenario;
  final List<String> doPoints;
  final List<String> dontPoints;
  final ConceptIllustrationType illustrationType;
  final IconData icon;
}

/// Curated plain-language explanations for the 7 core licensing & legal concepts.
abstract final class LegalConceptsData {
  static const List<LegalConcept> concepts = <LegalConcept>[
    LegalConcept(
      id: 'concept_copyright',
      title: 'Copyright',
      tagline: 'Automatic protection for original creations',
      simpleExplanation:
          'Copyright is the automatic legal protection you get the moment you create an original work—such as text, photos, code, music, or videos. It means others cannot copy, sell, or republish your work without asking first.',
      practicalExampleTitle: 'Example: Publishing a Blog & Photos',
      practicalExampleScenario:
          'Meera writes an article and takes original photographs for her website. Even without registering a form, copyright protects them immediately—another site cannot copy her article or photos without her consent.',
      doPoints: <String>[
        'Assume online images, articles, and code are copyrighted unless labeled otherwise.',
        'Keep dated drafts or repository history as proof of when you created your work.',
      ],
      dontPoints: <String>[
        'Do not copy Google Images into apps or presentations assuming they are free.',
        'Do not remove author watermarks or copyright notices.',
      ],
      illustrationType: ConceptIllustrationType.copyright,
      icon: Icons.copyright_rounded,
    ),
    LegalConcept(
      id: 'concept_creative_commons',
      title: 'Creative Commons',
      tagline: 'Some Rights Reserved—clear public sharing rules',
      simpleExplanation:
          'Creative Commons (CC) is a set of standardized free licenses that let creators share their work publicly while choosing simple rules—like requiring credit (BY), disallowing commercial use (NC), or requiring derivatives to use the same license (SA).',
      practicalExampleTitle: 'Example: Open Educational Slides (CC BY-SA)',
      practicalExampleScenario:
          'A university publishes study guides under CC BY-SA 4.0. Any teacher can translate or improve the slides as long as they credit the university and share the improved slides under CC BY-SA 4.0 too.',
      doPoints: <String>[
        'Always attribute using TASL: Title, Author, Source link, and License.',
        'Check whether NC (NonCommercial) or ND (NoDerivatives) applies.',
      ],
      dontPoints: <String>[
        'Do not treat all CC licenses as identical—each code has distinct conditions.',
        'Do not forget to mention if you modified the original work.',
      ],
      illustrationType: ConceptIllustrationType.creativeCommons,
      icon: Icons.public_rounded,
    ),
    LegalConcept(
      id: 'concept_ownership',
      title: 'Ownership',
      tagline: 'Who legally holds the title to a work',
      simpleExplanation:
          'Ownership means holding the legal title to a creation and deciding who can use or sell it. Usually the creator is the first owner, unless the work was created as part of an employment contract (work-for-hire) or transferred in writing.',
      practicalExampleTitle: 'Example: Freelancer vs Full-Time Employee',
      practicalExampleScenario:
          'A salaried developer builds an app feature at work—the employer owns the code. A freelance illustrator designs a logo—the freelancer owns it unless the contract explicitly transfers ownership to the client.',
      doPoints: <String>[
        'Clarify intellectual property ownership in writing before starting a project.',
        'Distinguish between owning a copy (like a book) and owning the copyright.',
      ],
      dontPoints: <String>[
        'Do not assume paying a freelancer automatically transfers full copyright without a clause.',
      ],
      illustrationType: ConceptIllustrationType.ownership,
      icon: Icons.badge_rounded,
    ),
    LegalConcept(
      id: 'concept_permission',
      title: 'Permission',
      tagline: 'Explicit approval to use someone else’s work',
      simpleExplanation:
          'Permission is clear consent from the copyright owner allowing you to copy, display, edit, or share their work. Permission can come directly via email/contract or automatically through a public license.',
      practicalExampleTitle: 'Example: Requesting Photo Consent',
      practicalExampleScenario:
          'Before printing a photographer’s city skyline on event flyers, an organizer emails the photographer explaining how and where it will be used and receives written approval.',
      doPoints: <String>[
        'Ask in writing and save the approval email or signed release.',
        'State exact usage details: print vs web, commercial vs non-profit, and duration.',
      ],
      dontPoints: <String>[
        'Do not treat silence or lack of reply as permission.',
        'Do not assume giving credit alone replaces permission on copyrighted works.',
      ],
      illustrationType: ConceptIllustrationType.permission,
      icon: Icons.how_to_reg_rounded,
    ),
    LegalConcept(
      id: 'concept_restrictions',
      title: 'Restrictions',
      tagline: 'Clear boundaries on what you cannot do',
      simpleExplanation:
          'Restrictions are specific limits placed on how a licensed work may be used—such as no commercial sales (NC), no edits or remixes (ND), geographic limits, or expiry dates.',
      practicalExampleTitle: 'Example: NonCommercial Icon Pack',
      practicalExampleScenario:
          'A startup downloads an icon set labeled "Free for Personal & Non-Commercial Use." Using those icons inside a paid SaaS product breaks the restriction even though the download was free.',
      doPoints: <String>[
        'Read the license restrictions before shipping commercial or modified versions.',
        'Track expiry dates and seat limits on commercial software licenses.',
      ],
      dontPoints: <String>[
        'Do not crop or edit a NoDerivatives (ND) work and redistribute it.',
        'Do not use NonCommercial (NC) assets in paid advertisements.',
      ],
      illustrationType: ConceptIllustrationType.restrictions,
      icon: Icons.block_rounded,
    ),
    LegalConcept(
      id: 'concept_licensing',
      title: 'Licensing',
      tagline: 'Granting usage rights while keeping ownership',
      simpleExplanation:
          'Licensing is a legal agreement where the owner lets another person or company use their work under specific rules—without giving away ownership. Software licenses (MIT, GPL) and music licenses work this way.',
      practicalExampleTitle: 'Example: Using an MIT-Licensed Flutter Package',
      practicalExampleScenario:
          'Your team adds an MIT-licensed package to LICENSIA. The package author keeps ownership of their code, while the MIT license legally permits you to ship it in your Android APK and Web Portal if you keep the license notice.',
      doPoints: <String>[
        'Include required attribution and license notices in your app releases.',
        'Verify license compatibility when combining multiple open-source libraries.',
      ],
      dontPoints: <String>[
        'Do not claim licensed third-party work as your own original creation.',
      ],
      illustrationType: ConceptIllustrationType.licensing,
      icon: Icons.vpn_key_rounded,
    ),
    LegalConcept(
      id: 'concept_public_domain',
      title: 'Public Domain',
      tagline: 'No exclusive rights—free for everyone to use',
      simpleExplanation:
          'The Public Domain contains works with no copyright restrictions—either because copyright expired over time, the work is ineligible for copyright, or the creator dedicated it freely using CC0.',
      practicalExampleTitle: 'Example: Classic Literature & NASA Imagery',
      practicalExampleScenario:
          'A student builds a commercial astronomy app using NASA public-domain space photos and quotes from Shakespeare. No permission or royalty is required because both are in the public domain.',
      doPoints: <String>[
        'Verify that a work is truly in the public domain (e.g., CC0 or expired term).',
        'Feel free to adapt, remix, and use public domain works commercially.',
      ],
      dontPoints: <String>[
        'Do not assume "publicly visible on the internet" means "public domain."',
        'Do not claim exclusive copyright over an unmodified public domain work.',
      ],
      illustrationType: ConceptIllustrationType.publicDomain,
      icon: Icons.lock_open_rounded,
    ),
  ];
}
