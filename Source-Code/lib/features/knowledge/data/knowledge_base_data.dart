/// Category classification inside the LICENSIA Knowledge Centre.
enum KnowledgeCategory {
  legalTerm,
  licenseInfo,
  educationalQuestion,
}

extension KnowledgeCategoryLabel on KnowledgeCategory {
  String get label {
    switch (this) {
      case KnowledgeCategory.legalTerm:
        return 'Legal Term';
      case KnowledgeCategory.licenseInfo:
        return 'License Info';
      case KnowledgeCategory.educationalQuestion:
        return 'Educational Q&A';
    }
  }
}

/// Verified educational knowledge entry with plain-language answer and
/// clear guidance on when professional legal advice is required.
class KnowledgeArticle {
  const KnowledgeArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.simpleAnswer,
    required this.verifiedSource,
    required this.keywords,
    required this.requiresLegalCounsel,
    required this.legalCounselGuidance,
    this.relatedRoute,
    this.relatedRouteLabel,
  });

  final String id;
  final KnowledgeCategory category;
  final String title;
  final String simpleAnswer;
  final String verifiedSource;
  final List<String> keywords;
  final bool requiresLegalCounsel;
  final String legalCounselGuidance;
  final String? relatedRoute;
  final String? relatedRouteLabel;
}

/// Verified, offline-first knowledge base for searching legal terms,
/// license information, and common educational licensing questions.
abstract final class KnowledgeBase {
  static const List<String> legalAdviceSituations = <String>[
    'You received a cease-and-desist letter, copyright infringement claim, or DMCA takedown notice.',
    'You need a custom commercial licensing agreement, contractor IP assignment, or NDA drafted.',
    'You plan to rely on Fair Use / Fair Dealing for a commercial product or public broadcast.',
    'You are unsure whether a monetized business use violates a NonCommercial (NC) restriction.',
  ];

  static const List<KnowledgeArticle> articles = <KnowledgeArticle>[
    // --- LEGAL TERMS ---
    KnowledgeArticle(
      id: 'kb_term_copyright',
      category: KnowledgeCategory.legalTerm,
      title: 'Copyright',
      simpleAnswer:
          'Automatic legal protection granted to creators the moment an original literary, artistic, musical, or software work is fixed in a tangible or digital medium. It gives the rights holder exclusive control over copying, distributing, and adapting the work.',
      verifiedSource: 'Berne Convention & Statutory Copyright Principles',
      keywords: <String>['copyright', 'automatic', 'protection', 'original', 'rights'],
      requiresLegalCounsel: false,
      legalCounselGuidance:
          'Consult an IP lawyer if you need formal copyright registration in a specific jurisdiction or enforcement against infringement.',
      relatedRoute: '/licenses',
      relatedRouteLabel: 'Open Legal Concepts',
    ),
    KnowledgeArticle(
      id: 'kb_term_tasl',
      category: KnowledgeCategory.legalTerm,
      title: 'TASL Attribution',
      simpleAnswer:
          'The standard best-practice formula for crediting Creative Commons works: Title of the work, Author name, Source link, and License name/link—plus a note if you modified the original.',
      verifiedSource: 'Creative Commons Attribution Best Practices (CC 4.0)',
      keywords: <String>['tasl', 'attribution', 'credit', 'title', 'author', 'source'],
      requiresLegalCounsel: false,
      legalCounselGuidance:
          'Routine TASL attribution can be handled directly; seek counsel if a third party demands custom trademark or attribution clauses.',
      relatedRoute: '/applications',
      relatedRouteLabel: 'Open TASL Builder',
    ),
    KnowledgeArticle(
      id: 'kb_term_derivative',
      category: KnowledgeCategory.legalTerm,
      title: 'Derivative Work (Adaptation)',
      simpleAnswer:
          'A new creation based on or modifying an existing work—such as a translation, remix, cropped collage, or edited video. Under CC BY-ND and CC BY-NC-ND, sharing adapted versions publicly is prohibited.',
      verifiedSource: 'Creative Commons 4.0 International Legal Code §1(a)',
      keywords: <String>['derivative', 'adaptation', 'remix', 'translation', 'edit', 'nd'],
      requiresLegalCounsel: true,
      legalCounselGuidance:
          'Consult an IP attorney if it is borderline whether your commercial project is a separate collection or a derivative work under ND or SA licenses.',
      relatedRoute: '/cc-compare',
      relatedRouteLabel: 'Compare CC Licenses',
    ),
    KnowledgeArticle(
      id: 'kb_term_fair_use',
      category: KnowledgeCategory.legalTerm,
      title: 'Fair Use / Fair Dealing',
      simpleAnswer:
          'A legal exception in certain countries allowing limited use of copyrighted material without permission for purposes like commentary, criticism, news reporting, teaching, or research—evaluated case by case.',
      verifiedSource: 'Comparative Copyright Doctrine (Fair Use / Fair Dealing)',
      keywords: <String>['fair use', 'fair dealing', 'exception', 'education', 'criticism'],
      requiresLegalCounsel: true,
      legalCounselGuidance:
          'Fair Use / Fair Dealing depends heavily on country-specific law and factual context. Always consult a qualified IP lawyer before relying on it commercially.',
    ),
    KnowledgeArticle(
      id: 'kb_term_public_domain',
      category: KnowledgeCategory.legalTerm,
      title: 'Public Domain & CC0',
      simpleAnswer:
          'Works with no exclusive copyright restrictions—either because copyright expired, the work is not copyrightable, or the author waived rights via CC0. Anyone may freely copy, adapt, and use them commercially.',
      verifiedSource: 'Creative Commons CC0 1.0 Universal Deed',
      keywords: <String>['public domain', 'cc0', 'expired', 'free', 'no copyright'],
      requiresLegalCounsel: false,
      legalCounselGuidance:
          'Verify copyright expiry dates by country with a legal advisor if using older international works in commercial publishing.',
      relatedRoute: '/licenses',
      relatedRouteLabel: 'Read Public Domain Guide',
    ),

    // --- LICENSE INFORMATION ---
    KnowledgeArticle(
      id: 'kb_lic_cc_by',
      category: KnowledgeCategory.licenseInfo,
      title: 'CC BY 4.0 (Attribution)',
      simpleAnswer:
          'The most permissive Creative Commons license: allows commercial use, sharing, and remixes in any format as long as you give proper TASL attribution and note any modifications.',
      verifiedSource: 'Creative Commons Attribution 4.0 International Deed',
      keywords: <String>['cc by', 'commercial', 'attribution', 'open', 'remix'],
      requiresLegalCounsel: false,
      legalCounselGuidance:
          'No lawyer is typically needed for standard CC BY reuse, provided attribution and no-endorsement rules are followed.',
      relatedRoute: '/cc/cc-by',
      relatedRouteLabel: 'View CC BY 4.0 Page',
    ),
    KnowledgeArticle(
      id: 'kb_lic_cc_by_sa',
      category: KnowledgeCategory.licenseInfo,
      title: 'CC BY-SA 4.0 (ShareAlike)',
      simpleAnswer:
          'Permits commercial use and adaptations with credit, but requires any distributed adaptations to carry the exact same CC BY-SA 4.0 (or compatible) license.',
      verifiedSource: 'Creative Commons BY-SA 4.0 International Deed',
      keywords: <String>['cc by-sa', 'sharealike', 'copyleft', 'wikipedia', 'commercial'],
      requiresLegalCounsel: true,
      legalCounselGuidance:
          'Seek legal advice before combining CC BY-SA assets into proprietary commercial software or closed-license publications.',
      relatedRoute: '/cc/cc-by-sa',
      relatedRouteLabel: 'View CC BY-SA 4.0 Page',
    ),
    KnowledgeArticle(
      id: 'kb_lic_cc_nc',
      category: KnowledgeCategory.licenseInfo,
      title: 'CC BY-NC / CC BY-NC-ND (NonCommercial)',
      simpleAnswer:
          'Restricts use to non-commercial purposes only (not primarily intended for commercial advantage or monetary compensation). Adding ND also prohibits distributing any modified version.',
      verifiedSource: 'Creative Commons 4.0 NonCommercial Legal Code',
      keywords: <String>['nc', 'noncommercial', 'cc by-nc', 'cc by-nc-nd', 'ads', 'monetized'],
      requiresLegalCounsel: true,
      legalCounselGuidance:
          'Consult an attorney if your organization is a non-profit running sponsored events, ad-supported channels, or paid fundraisers using NC works.',
      relatedRoute: '/cc/cc-by-nc',
      relatedRouteLabel: 'View CC BY-NC 4.0 Page',
    ),
    KnowledgeArticle(
      id: 'kb_lic_mit_gpl',
      category: KnowledgeCategory.licenseInfo,
      title: 'MIT vs Apache 2.0 vs GPL (Software Licenses)',
      simpleAnswer:
          'Creative Commons recommends dedicated open-source software licenses for code. MIT and Apache 2.0 are permissive (keep copyright/license notices), while GPL is copyleft (requires releasing derivative source code under GPL).',
      verifiedSource: 'Open Source Initiative (OSI) Approved License Standards',
      keywords: <String>['mit', 'apache', 'gpl', 'software', 'open source', 'code', 'apk'],
      requiresLegalCounsel: true,
      legalCounselGuidance:
          'Consult a software IP attorney when mixing GPL-licensed libraries with proprietary commercial mobile or web applications.',
      relatedRoute: '/compliance',
      relatedRouteLabel: 'Open Advanced Module',
    ),

    // --- EDUCATIONAL QUESTIONS ---
    KnowledgeArticle(
      id: 'kb_qa_google_images',
      category: KnowledgeCategory.educationalQuestion,
      title: 'Can I use an image found on Google Images if I give credit?',
      simpleAnswer:
          'No. Giving credit alone does NOT replace permission on copyrighted images. You may only reuse an online image if it is in the Public Domain/CC0, carries an open license matching your use, or you obtain written permission from the owner.',
      verifiedSource: 'LICENSIA Verified Copyright Education Guide',
      keywords: <String>['google images', 'photo', 'credit', 'permission', 'internet'],
      requiresLegalCounsel: false,
      legalCounselGuidance:
          'If you already published an unlicensed photo and received a demand letter, contact an IP attorney immediately.',
      relatedRoute: '/applications',
      relatedRouteLabel: 'See Photo Example',
    ),
    KnowledgeArticle(
      id: 'kb_qa_freelancer',
      category: KnowledgeCategory.educationalQuestion,
      title: 'If I pay a freelancer for a logo or code, do I automatically own the copyright?',
      simpleAnswer:
          'Usually no. Unlike full-time employees working within job scope, independent contractors generally keep copyright in their work unless a signed written agreement explicitly transfers IP ownership to you.',
      verifiedSource: 'Standard Work-for-Hire & IP Assignment Principles',
      keywords: <String>['freelancer', 'contractor', 'ownership', 'logo', 'work for hire', 'pay'],
      requiresLegalCounsel: true,
      legalCounselGuidance:
          'Have a qualified contract or IP attorney draft or review your freelancer IP assignment clause before project payment.',
      relatedRoute: '/compliance',
      relatedRouteLabel: 'Open Ownership Lesson',
    ),
    KnowledgeArticle(
      id: 'kb_qa_takedown',
      category: KnowledgeCategory.educationalQuestion,
      title: 'What should I do if I receive a copyright infringement or DMCA takedown notice?',
      simpleAnswer:
          'Do not ignore it. Pause distribution of the disputed material, gather all license links, receipts, or written permissions you relied on, and avoid filing a counter-notice unless you are legally certain your use is authorized.',
      verifiedSource: 'Digital Copyright Compliance & Notice-and-Takedown Basics',
      keywords: <String>['dmca', 'takedown', 'infringement', 'lawsuit', 'notice', 'claim'],
      requiresLegalCounsel: true,
      legalCounselGuidance:
          'Professional legal advice IS strongly recommended before responding to any takedown notice, demand letter, or infringement allegation.',
    ),
    KnowledgeArticle(
      id: 'kb_qa_cc_software',
      category: KnowledgeCategory.educationalQuestion,
      title: 'Should I apply a Creative Commons license to my Flutter app source code?',
      simpleAnswer:
          'No. Creative Commons advises using open-source software licenses (like MIT, BSD, Apache 2.0, or GPL) for source code, while using CC licenses for documentation, artwork, articles, and educational media.',
      verifiedSource: 'Creative Commons Official FAQ — Software Licensing',
      keywords: <String>['software', 'source code', 'flutter', 'cc license', 'app'],
      requiresLegalCounsel: false,
      legalCounselGuidance:
          'Consult an IP lawyer if choosing a dual-licensing or commercial enterprise license model for your software product.',
      relatedRoute: '/compliance',
      relatedRouteLabel: 'Read Software Lesson',
    ),
  ];

  static List<KnowledgeArticle> search({
    String query = '',
    KnowledgeCategory? category,
  }) {
    final normalized = query.trim().toLowerCase();
    final filtered = articles.where((article) {
      if (category != null && article.category != category) return false;
      if (normalized.isEmpty) return true;
      return article.title.toLowerCase().contains(normalized) ||
          article.simpleAnswer.toLowerCase().contains(normalized) ||
          article.verifiedSource.toLowerCase().contains(normalized) ||
          article.keywords.any((k) => k.toLowerCase().contains(normalized));
    }).toList();

    if (normalized.isNotEmpty) {
      filtered.sort((a, b) {
        final aTitle = a.title.toLowerCase().contains(normalized) ? 0 : 1;
        final bTitle = b.title.toLowerCase().contains(normalized) ? 0 : 1;
        return aTitle.compareTo(bTitle);
      });
    }
    return filtered;
  }
}
