/// Comprehensive learning guide and comparison metadata for an official
/// Creative Commons 4.0 license.
class CcLicenseGuide {
  const CcLicenseGuide({
    required this.slug,
    required this.code,
    required this.versionLabel,
    required this.fullName,
    required this.freedomLevel,
    required this.badges,
    required this.allowsCommercial,
    required this.allowsAdaptations,
    required this.requiresShareAlike,
    required this.redistributionRule,
    required this.sharingConditions,
    required this.shortSummary,
    required this.permissions,
    required this.restrictions,
    required this.attributionRequirements,
    required this.sampleAttribution,
    required this.idealUseCases,
    required this.legalUrl,
  });

  final String slug;
  final String code;
  final String versionLabel;
  final String fullName;
  final String freedomLevel;
  final List<String> badges;
  final bool allowsCommercial;
  final bool allowsAdaptations;
  final bool requiresShareAlike;
  final String redistributionRule;
  final String sharingConditions;
  final String shortSummary;
  final List<String> permissions;
  final List<String> restrictions;
  final List<String> attributionRequirements;
  final String sampleAttribution;
  final List<String> idealUseCases;
  final String legalUrl;
}

/// Official learning pages and comparison matrix for all 6 Creative Commons 4.0 licenses.
abstract final class CcLicenseGuides {
  static const List<CcLicenseGuide> all = <CcLicenseGuide>[
    CcLicenseGuide(
      slug: 'cc-by',
      code: 'CC BY',
      versionLabel: 'CC BY 4.0 International',
      fullName: 'Attribution',
      freedomLevel: 'Most Open',
      badges: <String>['BY'],
      allowsCommercial: true,
      allowsAdaptations: true,
      requiresShareAlike: false,
      redistributionRule: 'Any medium, commercial or non-commercial',
      sharingConditions: 'Attribution (BY) only',
      shortSummary:
          'Allows others to copy, distribute, remix, adapt, and build upon your work in any medium or format—even commercially—as long as they credit you.',
      permissions: <String>[
        'Share: Copy and redistribute the material in any medium or format.',
        'Adapt: Remix, transform, translate, and build upon the material.',
        'Commercial Use: Permitted for paid products, ads, and enterprise apps.',
      ],
      restrictions: <String>[
        'No Additional Restrictions: You may not apply legal terms or DRM/technological measures that legally restrict others from doing anything the license permits.',
        'No Implied Endorsement: You cannot imply that the original creator endorses you or your use.',
      ],
      attributionRequirements: <String>[
        'Title: State the title of the work if supplied by the creator.',
        'Author: Credit the creator or rights holder clearly.',
        'Source: Include a link or URI to the original work where reasonably practicable.',
        'License: Provide the license name (CC BY 4.0) and a link to the license deed.',
        'Changes: Indicate if you modified or adapted the original material.',
      ],
      sampleAttribution:
          '"Licensing Basics Infographic" by LICENSIA Editorial Team (https://licensia.example/infographic) is licensed under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).',
      idealUseCases: <String>[
        'Open datasets, public educational guides, and developer documentation.',
        'Maximizing reach and reuse across both academic and commercial projects.',
      ],
      legalUrl: 'https://creativecommons.org/licenses/by/4.0/',
    ),
    CcLicenseGuide(
      slug: 'cc-by-sa',
      code: 'CC BY-SA',
      versionLabel: 'CC BY-SA 4.0 International',
      fullName: 'Attribution-ShareAlike',
      freedomLevel: 'Open Copyleft',
      badges: <String>['BY', 'SA'],
      allowsCommercial: true,
      allowsAdaptations: true,
      requiresShareAlike: true,
      redistributionRule: 'Any medium, derivatives under same license',
      sharingConditions: 'Attribution (BY) + ShareAlike (SA)',
      shortSummary:
          'Permits commercial use and adaptations, provided you give proper credit and license any derivative works under the exact same CC BY-SA terms.',
      permissions: <String>[
        'Share: Copy and redistribute the material in any medium or format.',
        'Adapt: Remix, translate, and build upon the work for any purpose.',
        'Commercial Use: Allowed, including in commercial books, courses, and apps.',
      ],
      restrictions: <String>[
        'ShareAlike (SA): If you remix, transform, or build upon the material, you MUST distribute your contributions under the same license (CC BY-SA 4.0) or a compatible one.',
        'No Additional Restrictions: Cannot lock down derivatives with proprietary terms or DRM.',
      ],
      attributionRequirements: <String>[
        'Include full TASL credit: Title, Author, Source link, and CC BY-SA 4.0 license link.',
        'Clearly note all modifications made to the original work.',
        'Display the CC BY-SA 4.0 license notice on your adapted derivative work.',
      ],
      sampleAttribution:
          'Adapted from "Open Legal Handbook" by LICENSIA Contributors (https://licensia.example/handbook), licensed under CC BY-SA 4.0. This adaptation is also licensed under CC BY-SA 4.0.',
      idealUseCases: <String>[
        'Wikis (like Wikipedia), open textbooks, and community-maintained legal guides.',
        'Ensuring derivative improvements stay open for the entire community.',
      ],
      legalUrl: 'https://creativecommons.org/licenses/by-sa/4.0/',
    ),
    CcLicenseGuide(
      slug: 'cc-by-nd',
      code: 'CC BY-ND',
      versionLabel: 'CC BY-ND 4.0 International',
      fullName: 'Attribution-NoDerivatives',
      freedomLevel: 'Share Unmodified',
      badges: <String>['BY', 'ND'],
      allowsCommercial: true,
      allowsAdaptations: false,
      requiresShareAlike: false,
      redistributionRule: 'Allowed (commercial OK) if unmodified',
      sharingConditions: 'Attribution (BY) + Unmodified Only (ND)',
      shortSummary:
          'Allows redistribution—both commercial and non-commercial—only if the work is passed along unchanged and in whole, with credit to the creator.',
      permissions: <String>[
        'Share: Copy and redistribute the unadapted material in any medium or format.',
        'Commercial Use: Allowed as long as the work remains completely unmodified.',
      ],
      restrictions: <String>[
        'NoDerivatives (ND): You may NOT distribute remixed, transformed, translated, or edited versions of the material.',
        'No Additional Restrictions: You cannot restrict others from sharing the unmodified original.',
      ],
      attributionRequirements: <String>[
        'Include Title, Author, Source link, and a link to the CC BY-ND 4.0 license.',
        'Preserve existing copyright and integrity notices without alteration.',
        'Do not suggest endorsement by the original author.',
      ],
      sampleAttribution:
          '"2026 Compliance Standard Report" by LICENSIA Research (https://licensia.example/report) is licensed under CC BY-ND 4.0. Shared unmodified.',
      idealUseCases: <String>[
        'Official policy briefs, signed essays, and legal summaries where wording must stay exact.',
        'Photography or artwork that should be shared intact without edits.',
      ],
      legalUrl: 'https://creativecommons.org/licenses/by-nd/4.0/',
    ),
    CcLicenseGuide(
      slug: 'cc-by-nc',
      code: 'CC BY-NC',
      versionLabel: 'CC BY-NC 4.0 International',
      fullName: 'Attribution-NonCommercial',
      freedomLevel: 'Non-Commercial Open',
      badges: <String>['BY', 'NC'],
      allowsCommercial: false,
      allowsAdaptations: true,
      requiresShareAlike: false,
      redistributionRule: 'Non-commercial sharing & remixes allowed',
      sharingConditions: 'Attribution (BY) + Non-Commercial (NC)',
      shortSummary:
          'Lets others remix, adapt, and build upon your work non-commercially, with required credit, while reserving commercial rights for the creator.',
      permissions: <String>[
        'Share: Copy and redistribute the material for non-commercial purposes.',
        'Adapt: Remix, translate, and build upon the material for non-commercial projects.',
      ],
      restrictions: <String>[
        'NonCommercial (NC): You may NOT use the material for commercial advantage or monetary compensation.',
        'Commercial Clearance Required: Paid apps, ads, or commercial sales require separate written permission from the owner.',
      ],
      attributionRequirements: <String>[
        'Provide Title, Author, Source URL, and CC BY-NC 4.0 license link.',
        'Indicate clearly if you made changes or adaptations.',
        'Do not imply author endorsement of your non-commercial project.',
      ],
      sampleAttribution:
          '"Citizen Rights Study Pack" by LICENSIA Foundation (https://licensia.example/study-pack) is licensed under CC BY-NC 4.0. Used for non-commercial classroom training.',
      idealUseCases: <String>[
        'University lecture materials, student study packs, and non-profit awareness campaigns.',
        'Creators who want free community reuse while monetizing commercial licenses separately.',
      ],
      legalUrl: 'https://creativecommons.org/licenses/by-nc/4.0/',
    ),
    CcLicenseGuide(
      slug: 'cc-by-nc-sa',
      code: 'CC BY-NC-SA',
      versionLabel: 'CC BY-NC-SA 4.0 International',
      fullName: 'Attribution-NonCommercial-ShareAlike',
      freedomLevel: 'Non-Commercial Copyleft',
      badges: <String>['BY', 'NC', 'SA'],
      allowsCommercial: false,
      allowsAdaptations: true,
      requiresShareAlike: true,
      redistributionRule: 'Non-commercial; derivatives must match terms',
      sharingConditions: 'Attribution (BY) + Non-Commercial (NC) + ShareAlike (SA)',
      shortSummary:
          'Allows non-commercial sharing and adaptations with credit, and requires all new creations based on the work to carry the same CC BY-NC-SA license.',
      permissions: <String>[
        'Share: Copy and redistribute the material for non-commercial use.',
        'Adapt: Remix, translate, and improve the work for non-commercial purposes.',
      ],
      restrictions: <String>[
        'NonCommercial (NC): Strictly prohibited for commercial advantage or monetary compensation.',
        'ShareAlike (SA): All derivatives MUST be licensed under CC BY-NC-SA 4.0.',
        'No Additional Restrictions: Cannot add DRM or restrictive terms to derivatives.',
      ],
      attributionRequirements: <String>[
        'Give full TASL credit: Title, Author, Source link, and CC BY-NC-SA 4.0 license link.',
        'Document any changes made to the original material.',
        'Apply the CC BY-NC-SA 4.0 license notice to your adapted version.',
      ],
      sampleAttribution:
          'Translated from "Community Legal Toolkit" by LICENSIA Network (https://licensia.example/toolkit), licensed under CC BY-NC-SA 4.0. This translation is shared under CC BY-NC-SA 4.0.',
      idealUseCases: <String>[
        'Open non-profit curricula and collaborative civic education resources.',
        'Preventing commercial enclosure while encouraging community translations.',
      ],
      legalUrl: 'https://creativecommons.org/licenses/by-nc-sa/4.0/',
    ),
    CcLicenseGuide(
      slug: 'cc-by-nc-nd',
      code: 'CC BY-NC-ND',
      versionLabel: 'CC BY-NC-ND 4.0 International',
      fullName: 'Attribution-NonCommercial-NoDerivatives',
      freedomLevel: 'Most Restrictive',
      badges: <String>['BY', 'NC', 'ND'],
      allowsCommercial: false,
      allowsAdaptations: false,
      requiresShareAlike: false,
      redistributionRule: 'Non-commercial, unmodified sharing only',
      sharingConditions: 'Attribution (BY) + Non-Commercial (NC) + NoDerivatives (ND)',
      shortSummary:
          'The most restrictive Creative Commons license: others may only download and share your work unchanged for non-commercial purposes with credit.',
      permissions: <String>[
        'Share: Download and redistribute the unadapted work for non-commercial purposes only.',
      ],
      restrictions: <String>[
        'NonCommercial (NC): Cannot be used for commercial advantage or monetary gain.',
        'NoDerivatives (ND): Cannot distribute modified, cropped, translated, or remixed versions.',
        'No Additional Restrictions: Must keep the original license terms intact when sharing.',
      ],
      attributionRequirements: <String>[
        'Include Title, Author, Source URL, and a link to CC BY-NC-ND 4.0.',
        'Share the work strictly in its original, unmodified form.',
        'Do not imply creator endorsement.',
      ],
      sampleAttribution:
          '"Official Legal Awareness Poster" by LICENSIA (https://licensia.example/poster) is licensed under CC BY-NC-ND 4.0. Shared unmodified for non-commercial awareness.',
      idealUseCases: <String>[
        'Free promotional downloads, public posters, and authored whitepapers shared verbatim.',
        'Maximum creator control while still permitting free non-commercial distribution.',
      ],
      legalUrl: 'https://creativecommons.org/licenses/by-nc-nd/4.0/',
    ),
  ];

  static CcLicenseGuide bySlug(String slug) {
    return all.firstWhere(
      (item) => item.slug == slug.toLowerCase(),
      orElse: () => all.first,
    );
  }

  static String slugForCode(String code) {
    return code.trim().toLowerCase().replaceAll(' ', '-');
  }
}
