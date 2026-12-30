import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';

/// Active UI language supported across LICENSIA (Android APK & Web Portal).
enum AppLanguage { english, tamil }

extension AppLanguageMeta on AppLanguage {
  String get code => this == AppLanguage.tamil ? 'ta' : 'en';
  String get displayName => this == AppLanguage.tamil ? 'தமிழ்' : 'English';
  String get profileValue => this == AppLanguage.tamil ? 'Tamil' : 'English';
}

/// Complete English & Tamil translations for navigation, buttons, screens,
/// and notifications.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isTamil => language == AppLanguage.tamil;

  static AppStrings of(BuildContext context) {
    return AppStrings(AppStateScope.of(context).language);
  }

  static AppStrings forLanguage(AppLanguage lang) => AppStrings(lang);

  String t(String en, String ta) => isTamil ? ta : en;

  // --- Navigation ---
  String get navDashboard => t('Dashboard', 'முகப்பு');
  String get navLicenses => t('Licenses', 'உரிமங்கள்');
  String get navApplications => t('Applications', 'உதாரணங்கள்');
  String get navCompliance => t('Compliance', 'பாடங்கள்');
  String get navSettings => t('Settings', 'அமைப்புகள்');

  // --- Buttons ---
  String get btnGetStarted => t('Get Started', 'தொடங்குங்கள்');
  String get btnLogin => t('Login', 'உள்நுழைய');
  String get btnSignIn => t('Sign In', 'உள்நுழைய');
  String get btnExplore => t('Explore', 'ஆராய்க');
  String get btnExploreLicenses => t('Explore Licenses', 'உரிமங்களை ஆராய்க');
  String get btnMyProfile => t('My Profile', 'எனது சுயவிவரம்');
  String get btnOpenProfile => t('Open Profile', 'சுயவிவரம் திறக்க');
  String get btnLogout => t('Logout', 'வெளியேறு');
  String get btnClose => t('Close', 'மூடுக');
  String get btnCompareAll6 => t('Compare All 6', '6 உரிமங்களை ஒப்பிடுக');
  String get btnQuizCenter => t('Quiz Center', 'வினாடி வினா மையம்');
  String get btnStartQuiz => t('Start Quiz', 'வினாடி வினா தொடங்கு');
  String get btnTakeQuiz => t('Take Quiz', 'வினாடி வினா எழுதுக');
  String get btnNextQuestion => t('Next Question', 'அடுத்த கேள்வி');
  String get btnViewScoreReview =>
      t('View Score & Answer Review', 'மதிப்பெண் & விடை மதிப்பாய்வு');
  String get btnRetakeQuiz => t('Retake Quiz', 'மீண்டும் எழுதுக');
  String get btnBackToQuizCenter =>
      t('Back to Quiz Center', 'வினாடி வினா மையம் திரும்புக');
  String get btnStartLesson => t('Start Lesson', 'பாடம் தொடங்கு');
  String get btnReviewLesson => t('Review Lesson', 'பாடம் மதிப்பாய்வு');
  String get btnMarkComplete => t('Mark Complete', 'நிறைவு என குறிக்க');
  String get btnCompleted => t('Completed', 'நிறைவடைந்தது');
  String get btnAssessment => t('Pre/Post Assessment', 'முன்/பின் மதிப்பீடு');
  String get btnRecommendations =>
      t('Recommended For You', 'உங்களுக்கான பரிந்துரைகள்');
  String get btnKnowledgeCentre => t('Knowledge Centre', 'அறிவு மையம்');
  String get btnNotifications => t('Notifications', 'அறிவிப்புகள்');

  // --- Welcome & Dashboard ---
  String get welcomeEyebrow => t(
        'LICENSING • COMPLIANCE • LEGAL AWARENESS',
        'உரிமம் • இணக்கம் • சட்ட விழிப்புணர்வு',
      );
  String get welcomeHeadline => t(
        'Know Your Licensing Rights.\nStay Compliant with Confidence.',
        'உங்கள் உரிம உரிமைகளை அறிந்து கொள்ளுங்கள்.\nநம்பிக்கையுடன் சட்ட இணக்கத்தில் இருங்கள்.',
      );
  String get welcomePurposeTitle =>
      t('Why LICENSIA Exists', 'LICENSIA ஏன் உருவாக்கப்பட்டது');
  String get welcomeBenefitsTitle => t('Key Benefits', 'முக்கிய நன்மைகள்');
  String get welcomeObjectivesTitle =>
      t('Legal Awareness Objectives', 'சட்ட விழிப்புணர்வு நோக்கங்கள்');

  String welcomeBack(String name) =>
      isTamil ? 'மீண்டும் வருக, $name' : 'Welcome back, $name';
  String get dashboardHeroTitle => t(
        'Your Legal Awareness & Licensing Command Center',
        'உங்கள் சட்ட விழிப்புணர்வு மற்றும் உரிம மையம்',
      );
  String get sectionDailyTip => t('Daily Legal Tip', 'தினசரி சட்ட குறிப்பு');
  String get sectionProgressTracking =>
      t('Progress Tracking', 'முன்னேற்ற கண்காணிப்பு');
  String get sectionLearningCategories =>
      t('Learning Categories', 'கற்றல் வகைகள்');
  String get sectionPopularTopics => t('Popular Topics', 'பிரபல தலைப்புகள்');
  String get sectionCcInfo =>
      t('Creative Commons Information', 'கிரியேட்டிவ் காமன்ஸ் தகவல்');
  String get sectionInteractiveQuizzes =>
      t('Interactive Quizzes', 'ஊடாடும் வினாடி வினாக்கள்');
  String get sectionQuickNavigation =>
      t('Quick Navigation', 'விரைவு வழிசெலுத்தல்');

  // --- Learning Modules ---
  String get learningModulesTitle => t(
        'Learning Modules & Compliance',
        'கற்றல் தொகுதிகள் & சட்ட இணக்கம்',
      );
  String get learningModulesSubtitle => t(
        'Beginner, Intermediate, and Advanced lessons with illustrations, examples, and saved progress.',
        'ஆரம்ப, இடைநிலை மற்றும் மேம்பட்ட நிலை பாடங்கள், விளக்கப்படங்கள், உதாரணங்கள் மற்றும் சேமிக்கப்பட்ட முன்னேற்றம்.',
      );
  String get curriculumProgressTitle =>
      t('Curriculum Progress Tracker', 'பாடத்திட்ட முன்னேற்ற கண்காணிப்பு');
  String get levelAll => t('All Levels (9)', 'அனைத்து நிலைகளும் (9)');
  String get levelBeginner => t('Beginner', 'ஆரம்ப நிலை');
  String get levelIntermediate => t('Intermediate', 'இடைநிலை');
  String get levelAdvanced => t('Advanced', 'மேம்பட்ட நிலை');
  String get keyTakeaways => t('Key Takeaways', 'முக்கிய குறிப்புகள்');

  // --- Quizzes ---
  String get quizCenterTitle =>
      t('Interactive Quizzes & Assessment', 'ஊடாடும் வினாடி வினா & மதிப்பீடு');
  String get quizCenterSubtitle => t(
        'Multiple-Choice, True/False, and Scenario-Based quizzes with automatic scoring, explanations, answer review, and history.',
        'பல தேர்வு, சரி/தவறு மற்றும் சூழ்நிலை அடிப்படையிலான வினாடி வினாக்கள், தானியங்கி மதிப்பீடு, விளக்கங்கள் மற்றும் வரலாறு.',
      );
  String get quizPracticeByFormat =>
      t('Practice by Question Format', 'கேள்வி வகைப்படி பயிற்சி');
  String get quizAssessmentPacks => t('Assessment Packs', 'மதிப்பீட்டு தொகுப்புகள்');
  String get quizHistoryTitle => t('Quiz History', 'வினாடி வினா வரலாறு');
  String get quizTypeMcq => t('Multiple Choice', 'பல தேர்வு');
  String get quizTypeTf => t('True / False', 'சரி / தவறு');
  String get quizTypeScenario => t('Scenario-Based', 'சூழ்நிலை அடிப்படையிலான');
  String get quizAnswerReview => t('Answer Review', 'விடை மதிப்பாய்வு');
  String get quizCorrectExplanation =>
      t('Correct! Explanation', 'சரியான விடை! விளக்கம்');
  String get quizExplanation => t('Explanation', 'விளக்கம்');
  String quizQuestionProgress(int current, int total) => isTamil
      ? 'கேள்வி $current / $total'
      : 'Question $current of $total';
  String quizFinalScore(int score, int total, int percent) => isTamil
      ? 'இறுதி மதிப்பெண்: $score / $total ($percent%)'
      : 'Final Score: $score / $total ($percent%)';

  // --- Settings & Language ---
  String get settingsLanguageTitle =>
      t('Language & Translations', 'மொழி & மொழிபெயர்ப்புகள்');
  String get settingsLanguageSubtitle => t(
        'Switch instantaneously between English and Tamil across navigation, lessons, quizzes, buttons, and notifications.',
        'வழிசெலுத்தல், பாடங்கள், வினாடி வினாக்கள், பொத்தான்கள் மற்றும் அறிவிப்புகள் முழுவதும் ஆங்கிலம் மற்றும் தமிழ் மொழிகளுக்கு இடையே உடனடியாக மாறுங்கள்.',
      );
  String get settingsAppearance => t('Appearance', 'தோற்றம்');
  String get settingsNotificationsTitle =>
      t('Notifications & Alerts', 'அறிவிப்புகள் & எச்சரிக்கைகள்');

  // --- Notifications & Snackbars ---
  String get notifLanguageSwitched => t(
        'Language switched to English.',
        'மொழி தமிழாக மாற்றப்பட்டது.',
      );
  String get notifLessonCompleted => t(
        'Lesson marked completed and progress saved!',
        'பாடம் நிறைவடைந்ததாக குறிக்கப்பட்டு முன்னேற்றம் சேமிக்கப்பட்டது!',
      );
  String get notifLessonUnchecked => t(
        'Lesson marked incomplete.',
        'பாடம் நிறைவடையாததாக மாற்றப்பட்டது.',
      );
  String get notifQuizSaved => t(
        'Quiz score automatically saved to Quiz History!',
        'வினாடி வினா மதிப்பெண் தானாகவே வரலாற்றில் சேமிக்கப்பட்டது!',
      );
  String get notifAttributionCopied => t(
        'Attribution copied to clipboard.',
        'ஆதாரக் குறிப்பு கிளிப்போர்டில் நகலெடுக்கப்பட்டது.',
      );

  /// Localized in-app notification alerts shown in the Notifications panel.
  List<LocalizedNotificationItem> get sampleNotifications =>
      <LocalizedNotificationItem>[
        LocalizedNotificationItem(
          id: 'notif_1',
          title: t(
            'Daily Legal Tip Available',
            'தினசரி சட்ட குறிப்பு தயாராக உள்ளது',
          ),
          body: t(
            'Remember TASL (Title, Author, Source, License) when attributing Creative Commons works.',
            'கிரியேட்டிவ் காமன்ஸ் படைப்புகளுக்கு TASL (தலைப்பு, ஆசிரியர், ஆதாரம், உரிமம்) குறிப்பிடுவதை நினைவில் கொள்ளுங்கள்.',
          ),
          timeLabel: t('Just now', 'இப்போது'),
        ),
        LocalizedNotificationItem(
          id: 'notif_2',
          title: t(
            'Continue Your Learning Streak',
            'உங்கள் கற்றல் தொடர்ச்சியை தொடருங்கள்',
          ),
          body: t(
            'Complete your next uncompleted module to raise your curriculum progress.',
            'உங்கள் பாடத்திட்ட முன்னேற்றத்தை உயர்த்த அடுத்த பாடத்தை நிறைவு செய்யுங்கள்.',
          ),
          timeLabel: t('Today', 'இன்று'),
        ),
        LocalizedNotificationItem(
          id: 'notif_3',
          title: t(
            'Renewal & Compliance Reminder',
            'புதுப்பித்தல் & இணக்க நினைவூட்டல்',
          ),
          body: t(
            'Review license attributions and expiry dates 30 days ahead of release.',
            'வெளியீட்டிற்கு 30 நாட்களுக்கு முன்பே உரிமக் குறிப்புகள் மற்றும் காலாவதி தேதிகளை சரிபாருங்கள்.',
          ),
          timeLabel: t('This week', 'இந்த வாரம்'),
        ),
      ];
}

/// Localized notification entry displayed in the LICENSIA Notifications center.
class LocalizedNotificationItem {
  const LocalizedNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
}
