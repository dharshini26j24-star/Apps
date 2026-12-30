/// Supported interactive quiz question formats in LICENSIA.
enum QuizQuestionType {
  multipleChoice,
  trueFalse,
  scenarioBased,
}

/// Human-readable label helper for [QuizQuestionType].
extension QuizQuestionTypeLabel on QuizQuestionType {
  String get label {
    switch (this) {
      case QuizQuestionType.multipleChoice:
        return 'Multiple Choice';
      case QuizQuestionType.trueFalse:
        return 'True / False';
      case QuizQuestionType.scenarioBased:
        return 'Scenario-Based';
    }
  }
}

/// Single interactive quiz question with explanation for instant feedback and review.
class QuizQuestionItem {
  const QuizQuestionItem({
    required this.id,
    required this.type,
    required this.prompt,
    this.scenarioContext,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final QuizQuestionType type;
  final String prompt;
  final String? scenarioContext;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

/// Curated quiz pack combining Multiple-Choice, True/False, and Scenario questions.
class QuizPack {
  const QuizPack({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.category,
    required this.questions,
  });

  final String id;
  final String title;
  final String description;
  final String difficulty;
  final String category;
  final List<QuizQuestionItem> questions;

  int countByType(QuizQuestionType type) =>
      questions.where((q) => q.type == type).length;
}

/// Offline-first LICENSIA quiz bank covering all 3 question formats.
abstract final class QuizBank {
  static const List<QuizPack> packs = <QuizPack>[
    QuizPack(
      id: 'quiz_cc_mastery',
      title: 'Creative Commons & Attribution Mastery',
      description:
          'Test your command of CC license badges, TASL attribution, and public domain rules across MCQ, True/False, and scenario prompts.',
      difficulty: 'Beginner',
      category: 'Creative Commons',
      questions: <QuizQuestionItem>[
        QuizQuestionItem(
          id: 'q_cc_1',
          type: QuizQuestionType.multipleChoice,
          prompt: 'Which four elements make up the TASL attribution standard?',
          options: <String>[
            'Title, Author, Source, License',
            'Topic, Agency, Stamp, Law',
            'Time, Area, Scope, Link',
            'Type, Account, Share, Log',
          ],
          correctIndex: 0,
          explanation:
              'TASL stands for Title, Author, Source link, and License link—the core elements required for compliant Creative Commons attribution.',
        ),
        QuizQuestionItem(
          id: 'q_cc_2',
          type: QuizQuestionType.trueFalse,
          prompt:
              'True or False: Every image publicly visible on Google Images is automatically in the Public Domain.',
          options: <String>['True', 'False'],
          correctIndex: 1,
          explanation:
              'False. Publicly visible online works are still protected by copyright unless they carry a Public Domain / CC0 dedication or an open license.',
        ),
        QuizQuestionItem(
          id: 'q_cc_3',
          type: QuizQuestionType.scenarioBased,
          scenarioContext:
              'Scenario: You download an infographic licensed under CC BY 4.0 and crop it to fit your startup’s commercial blog banner.',
          prompt: 'What must you do to stay compliant with CC BY 4.0?',
          options: <String>[
            'Nothing, because cropping makes it a new work.',
            'Provide full TASL attribution and note that the image was cropped.',
            'Pay a mandatory commercial royalty fee first.',
            'Re-license your entire startup website under CC BY 4.0.',
          ],
          correctIndex: 1,
          explanation:
              'CC BY 4.0 permits commercial use and adaptations (like cropping), provided you give full TASL credit and indicate that changes were made.',
        ),
      ],
    ),
    QuizPack(
      id: 'quiz_commercial_remixes',
      title: 'Commercial Use, Remixes & Restrictions',
      description:
          'Practice distinguishing NonCommercial (NC), NoDerivatives (ND), and ShareAlike (SA) rules in real-world publishing.',
      difficulty: 'Intermediate',
      category: 'Licensing Rules',
      questions: <QuizQuestionItem>[
        QuizQuestionItem(
          id: 'q_cr_1',
          type: QuizQuestionType.multipleChoice,
          prompt:
              'Which Creative Commons license permits commercial reuse ONLY if the work is shared completely unchanged?',
          options: <String>[
            'CC BY-NC',
            'CC BY-ND',
            'CC BY-SA',
            'CC BY-NC-ND',
          ],
          correctIndex: 1,
          explanation:
              'CC BY-ND allows commercial and non-commercial redistribution, but strictly forbids distributing adapted or modified versions.',
        ),
        QuizQuestionItem(
          id: 'q_cr_2',
          type: QuizQuestionType.trueFalse,
          prompt:
              'True or False: Under CC BY-SA 4.0, if you translate an open textbook into another language, you must share your translation under CC BY-SA 4.0 as well.',
          options: <String>['True', 'False'],
          correctIndex: 0,
          explanation:
              'True. Translations are adaptations, so the ShareAlike (SA) condition requires distributing the translated work under the same license.',
        ),
        QuizQuestionItem(
          id: 'q_cr_3',
          type: QuizQuestionType.scenarioBased,
          scenarioContext:
              'Scenario: A mobile game studio wants to use a free instrumental music track licensed under CC BY-NC 4.0 inside a game that shows paid in-app ads.',
          prompt: 'Is this use allowed under CC BY-NC 4.0?',
          options: <String>[
            'Yes, because the game is free to download.',
            'Yes, as long as the composer is credited in the menu.',
            'No, ad-monetized apps are commercial and violate the NC restriction.',
            'Yes, if the track is trimmed under 30 seconds.',
          ],
          correctIndex: 2,
          explanation:
              'NonCommercial (NC) restricts uses primarily intended for commercial advantage or monetary compensation, including ad-supported apps, unless separate written permission is obtained.',
        ),
        QuizQuestionItem(
          id: 'q_cr_4',
          type: QuizQuestionType.scenarioBased,
          scenarioContext:
              'Scenario: An NGO wants to add its logo onto a creator’s CC BY-NC-ND 4.0 poster before reposting it on Instagram.',
          prompt: 'Which restriction does overlaying the NGO logo violate?',
          options: <String>[
            'NoDerivatives (ND) — the poster must be shared unmodified.',
            'Attribution (BY) — logos cannot appear on social media.',
            'ShareAlike (SA) — Instagram forbids ShareAlike content.',
            'None — non-profits are exempt from ND restrictions.',
          ],
          correctIndex: 0,
          explanation:
              'Overlaying a logo modifies the artwork, creating a derivative work that cannot be redistributed under an ND (NoDerivatives) license.',
        ),
      ],
    ),
    QuizPack(
      id: 'quiz_enterprise_compliance',
      title: 'Ownership, Open-Source & Audit Scenarios',
      description:
          'Challenge yourself with advanced scenarios covering contractor IP ownership, MIT/GPL software licenses, and compliance audits.',
      difficulty: 'Advanced',
      category: 'Legal Compliance',
      questions: <QuizQuestionItem>[
        QuizQuestionItem(
          id: 'q_ec_1',
          type: QuizQuestionType.trueFalse,
          prompt:
              'True or False: Paying a freelance designer an invoice automatically transfers full copyright ownership even if there is no written IP transfer clause.',
          options: <String>['True', 'False'],
          correctIndex: 1,
          explanation:
              'False. Independent contractors typically retain copyright in their creations unless a written contract explicitly assigns ownership to the client.',
        ),
        QuizQuestionItem(
          id: 'q_ec_2',
          type: QuizQuestionType.multipleChoice,
          prompt:
              'Which license family does Creative Commons recommend for software source code instead of CC licenses?',
          options: <String>[
            'Dedicated open-source software licenses like MIT, Apache 2.0, or GPL',
            'CC BY-NC-ND 4.0',
            'Verbal permission only',
            'No license is needed for source code',
          ],
          correctIndex: 0,
          explanation:
              'Creative Commons explicitly recommends software-specific licenses (MIT, Apache 2.0, GPL) because they address patents, source distribution, and binary builds.',
        ),
        QuizQuestionItem(
          id: 'q_ec_3',
          type: QuizQuestionType.scenarioBased,
          scenarioContext:
              'Scenario: Your team integrates an MIT-licensed Flutter package into an Android APK and Web Portal for a commercial client.',
          prompt: 'What is your key legal obligation under the MIT License?',
          options: <String>[
            'Open-source your entire proprietary application code.',
            'Include the original copyright and MIT license notice in distributed builds.',
            'Pay annual royalties per active Android user.',
            'Remove all author credits before compiling the release APK.',
          ],
          correctIndex: 1,
          explanation:
              'The MIT License is permissive: it allows commercial use and closed-source distribution as long as the original copyright and license notice are preserved.',
        ),
      ],
    ),
  ];

  static QuizPack byId(String id) {
    if (id == 'practice_mcq') {
      return _buildPracticePack(
        id: 'practice_mcq',
        title: 'Multiple-Choice Practice Quiz',
        description: 'All Multiple-Choice questions across LICENSIA.',
        type: QuizQuestionType.multipleChoice,
      );
    }
    if (id == 'practice_tf') {
      return _buildPracticePack(
        id: 'practice_tf',
        title: 'True / False Practice Quiz',
        description: 'Rapid-fire True or False licensing checks.',
        type: QuizQuestionType.trueFalse,
      );
    }
    if (id == 'practice_scenario') {
      return _buildPracticePack(
        id: 'practice_scenario',
        title: 'Scenario-Based Practice Quiz',
        description: 'Real-world licensing and compliance case studies.',
        type: QuizQuestionType.scenarioBased,
      );
    }
    return packs.firstWhere(
      (p) => p.id == id,
      orElse: () => packs.first,
    );
  }

  static QuizPack _buildPracticePack({
    required String id,
    required String title,
    required String description,
    required QuizQuestionType type,
  }) {
    final matching = packs
        .expand((p) => p.questions)
        .where((q) => q.type == type)
        .toList();
    return QuizPack(
      id: id,
      title: title,
      description: description,
      difficulty: 'Mixed',
      category: type.label,
      questions: matching,
    );
  }
}
