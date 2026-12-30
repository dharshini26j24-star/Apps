import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_content.dart';
import '../../../core/router/app_routes.dart';
import '../../dashboard/data/dashboard_content.dart';
import '../../learning/data/learning_modules_data.dart';
import '../../profile/data/user_profile.dart';

/// Four user-controllable notification channels in LICENSIA.
enum NotificationCategory {
  dailyTip,
  lessonReminder,
  unfinishedLearning,
  quizNotification,
}

extension NotificationCategoryX on NotificationCategory {
  String get key => name;

  String label(AppLanguage language) {
    final ta = language == AppLanguage.tamil;
    switch (this) {
      case NotificationCategory.dailyTip:
        return ta ? 'தினசரி கற்றல் குறிப்புகள்' : 'Daily Learning Tips';
      case NotificationCategory.lessonReminder:
        return ta ? 'பாட நினைவூட்டல்கள்' : 'Lesson Reminders';
      case NotificationCategory.unfinishedLearning:
        return ta ? 'முடியாத பாட நினைவூட்டல்கள்' : 'Unfinished Learning';
      case NotificationCategory.quizNotification:
        return ta ? 'வினாடி வினா அறிவிப்புகள்' : 'Quiz Notifications';
    }
  }
}

/// Supported reminder schedule slots and cadences.
const List<String> kReminderTimeOptions = <String>[
  '08:00 AM',
  '09:00 AM',
  '01:00 PM',
  '06:00 PM',
  '08:30 PM',
];

const List<String> kReminderFrequencyOptions = <String>[
  'Daily',
  'Weekdays',
  'Weekends',
];

/// Persisted user-controlled notification settings.
class NotificationPreferences {
  const NotificationPreferences({
    this.masterEnabled = true,
    this.dailyTipsEnabled = true,
    this.lessonRemindersEnabled = true,
    this.unfinishedLearningEnabled = true,
    this.quizNotificationsEnabled = true,
    this.reminderTime = '09:00 AM',
    this.reminderFrequency = 'Daily',
    this.quietHoursEnabled = false,
  });

  final bool masterEnabled;
  final bool dailyTipsEnabled;
  final bool lessonRemindersEnabled;
  final bool unfinishedLearningEnabled;
  final bool quizNotificationsEnabled;
  final String reminderTime;
  final String reminderFrequency;
  final bool quietHoursEnabled;

  int get enabledCategoryCount {
    if (!masterEnabled) return 0;
    var count = 0;
    if (dailyTipsEnabled) count++;
    if (lessonRemindersEnabled) count++;
    if (unfinishedLearningEnabled) count++;
    if (quizNotificationsEnabled) count++;
    return count;
  }

  bool isCategoryEnabled(NotificationCategory category) {
    if (!masterEnabled) return false;
    switch (category) {
      case NotificationCategory.dailyTip:
        return dailyTipsEnabled;
      case NotificationCategory.lessonReminder:
        return lessonRemindersEnabled;
      case NotificationCategory.unfinishedLearning:
        return unfinishedLearningEnabled;
      case NotificationCategory.quizNotification:
        return quizNotificationsEnabled;
    }
  }

  NotificationPreferences copyWith({
    bool? masterEnabled,
    bool? dailyTipsEnabled,
    bool? lessonRemindersEnabled,
    bool? unfinishedLearningEnabled,
    bool? quizNotificationsEnabled,
    String? reminderTime,
    String? reminderFrequency,
    bool? quietHoursEnabled,
  }) {
    return NotificationPreferences(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      dailyTipsEnabled: dailyTipsEnabled ?? this.dailyTipsEnabled,
      lessonRemindersEnabled:
          lessonRemindersEnabled ?? this.lessonRemindersEnabled,
      unfinishedLearningEnabled:
          unfinishedLearningEnabled ?? this.unfinishedLearningEnabled,
      quizNotificationsEnabled:
          quizNotificationsEnabled ?? this.quizNotificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      reminderFrequency: reminderFrequency ?? this.reminderFrequency,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'masterEnabled': masterEnabled,
        'dailyTipsEnabled': dailyTipsEnabled,
        'lessonRemindersEnabled': lessonRemindersEnabled,
        'unfinishedLearningEnabled': unfinishedLearningEnabled,
        'quizNotificationsEnabled': quizNotificationsEnabled,
        'reminderTime': reminderTime,
        'reminderFrequency': reminderFrequency,
        'quietHoursEnabled': quietHoursEnabled,
      };

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      masterEnabled: (json['masterEnabled'] as bool?) ?? true,
      dailyTipsEnabled: (json['dailyTipsEnabled'] as bool?) ?? true,
      lessonRemindersEnabled: (json['lessonRemindersEnabled'] as bool?) ?? true,
      unfinishedLearningEnabled:
          (json['unfinishedLearningEnabled'] as bool?) ?? true,
      quizNotificationsEnabled:
          (json['quizNotificationsEnabled'] as bool?) ?? true,
      reminderTime: (json['reminderTime'] as String?) ?? '09:00 AM',
      reminderFrequency: (json['reminderFrequency'] as String?) ?? 'Daily',
      quietHoursEnabled: (json['quietHoursEnabled'] as bool?) ?? false,
    );
  }
}

/// Generated smart notification ready for in-app feed, dialog, or scheduled alert.
class SmartNotificationItem {
  const SmartNotificationItem({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.scheduleLabel,
    required this.actionLabel,
    required this.routePath,
    this.isRead = false,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final String scheduleLabel;
  final String actionLabel;
  final String routePath;
  final bool isRead;
}

/// Generates dynamic notifications for daily learning tips, scheduled lesson
/// reminders, unfinished learning nudges, and quiz notifications based on
/// the user's real progress and notification preferences.
abstract final class NotificationEngine {
  static List<SmartNotificationItem> buildFeed({
    required NotificationPreferences prefs,
    required UserProfile profile,
    required AppLanguage language,
    Set<String> readIds = const <String>{},
  }) {
    if (!prefs.masterEnabled) return const <SmartNotificationItem>[];

    final ta = language == AppLanguage.tamil;
    final items = <SmartNotificationItem>[];
    final completedIds = profile.learningProgress.completedLessonIds;
    final unfinishedLessons = LearningModulesData.allLessons
        .where((lesson) => !completedIds.contains(lesson.id))
        .toList();

    // 1. Daily Learning Tip
    if (prefs.dailyTipsEnabled) {
      final tipIndex = DateTime.now().day % DashboardContent.dailyTips.length;
      final tip = DashboardContent.dailyTips[tipIndex];
      items.add(
        SmartNotificationItem(
          id: 'notif_daily_tip',
          category: NotificationCategory.dailyTip,
          title: ta
              ? 'தினசரி சட்ட குறிப்பு தயாராக உள்ளது'
              : 'Daily Learning Tip: ${tip.title}',
          body: ta
              ? 'படைப்புகளைப் பகிரும்போது TASL (தலைப்பு, ஆசிரியர், மூலம், உரிமம்) குறிப்பை மறக்காதீர்கள்.'
              : tip.body,
          scheduleLabel: ta
              ? 'தினசரி • ${prefs.reminderTime}'
              : '${prefs.reminderFrequency} • ${prefs.reminderTime}',
          actionLabel: ta ? 'முகப்பில் காண்க' : 'Read Tip',
          routePath: AppRoutes.dashboard,
          isRead: readIds.contains('notif_daily_tip'),
        ),
      );
    }

    // 2. Lesson Reminder
    if (prefs.lessonRemindersEnabled) {
      final nextLesson = unfinishedLessons.isNotEmpty
          ? unfinishedLessons.first
          : LearningModulesData.allLessons.first;
      final lessonTitle = LocalizedContent.lessonTitle(nextLesson, language);
      items.add(
        SmartNotificationItem(
          id: 'notif_lesson_reminder',
          category: NotificationCategory.lessonReminder,
          title: ta ? 'பாட நினைவூட்டல்' : 'Scheduled Lesson Reminder',
          body: ta
              ? '${prefs.reminderTime} கற்றல் நேரம்: "$lessonTitle" பாடத்தைத் தொடங்குங்கள் (${nextLesson.durationMinutes} நிமிடங்கள்).'
              : 'Your ${prefs.reminderTime} study slot is ready: "$lessonTitle" (${nextLesson.durationMinutes} min read).',
          scheduleLabel:
              '${prefs.reminderFrequency} • ${prefs.reminderTime}',
          actionLabel: ta ? 'பாடத்தைத் திற' : 'Open Lesson',
          routePath: AppRoutes.compliance,
          isRead: readIds.contains('notif_lesson_reminder'),
        ),
      );
    }

    // 3. Unfinished Learning Reminder
    if (prefs.unfinishedLearningEnabled) {
      final remainingCount = unfinishedLessons.length;
      if (remainingCount > 0) {
        final nextTitle =
            LocalizedContent.lessonTitle(unfinishedLessons.first, language);
        items.add(
          SmartNotificationItem(
            id: 'notif_unfinished_learning',
            category: NotificationCategory.unfinishedLearning,
            title: ta
                ? 'முடியாத பாட நினைவூட்டல் ($remainingCount மீதம்)'
                : 'Unfinished Learning Reminder ($remainingCount left)',
            body: ta
                ? 'நீங்கள் ${completedIds.length}/${LearningModulesData.totalLessonCount} பாடங்களை முடித்துள்ளீர்கள். அடுத்து "$nextTitle" பாடத்தைத் தொடரவும்.'
                : 'You have completed ${completedIds.length} of ${LearningModulesData.totalLessonCount} lessons. Pick up where you left off with "$nextTitle".',
            scheduleLabel: ta ? 'செயலில் உள்ள நினைவூட்டல்' : 'Active Nudge',
            actionLabel: ta ? 'கற்றலைத் தொடரவும்' : 'Resume Learning',
            routePath: AppRoutes.compliance,
            isRead: readIds.contains('notif_unfinished_learning'),
          ),
        );
      } else {
        items.add(
          SmartNotificationItem(
            id: 'notif_unfinished_learning',
            category: NotificationCategory.unfinishedLearning,
            title: ta
                ? 'அனைத்து பாடங்களும் முடிந்தன!'
                : 'All Learning Modules Complete!',
            body: ta
                ? 'அனைத்து 9 பாடங்களையும் முடித்துவிட்டீர்கள். உங்கள் சேமித்த குறிப்புகளை மீள்பார்வை செய்யுங்கள்.'
                : 'You completed all 9 lessons! Review your saved notes or favourite lessons to keep concepts fresh.',
            scheduleLabel: ta ? 'நிறைவு நினைவூட்டல்' : 'Refresher',
            actionLabel: ta ? 'சேமித்தவை' : 'Review Notes',
            routePath: AppRoutes.saved,
            isRead: readIds.contains('notif_unfinished_learning'),
          ),
        );
      }
    }

    // 4. Quiz Notification
    if (prefs.quizNotificationsEnabled) {
      final missedCount = profile.missedQuestionIds.length;
      final needsPostAssessment =
          profile.preAssessment != null && profile.postAssessment == null;
      final String title;
      final String body;
      final String route;
      final String cta;

      if (missedCount > 0) {
        title = ta
            ? 'தவறவிட்ட கேள்விகள் பயிற்சி அறிவிப்பு'
            : 'Quiz Practice Needed ($missedCount missed)';
        body = ta
            ? 'நீங்கள் தவறவிட்ட $missedCount கேள்விகளுக்கான தனிப்பயன் வினாடி வினா தயாராக உள்ளது.'
            : 'Targeted practice is ready for the $missedCount quiz question${missedCount == 1 ? '' : 's'} you missed recently.';
        route = AppRoutes.recommendations;
        cta = ta ? 'பயிற்சி தொடங்கவும்' : 'Practice Now';
      } else if (needsPostAssessment) {
        title = ta
            ? 'கற்றலுக்குப் பின் மதிப்பீடு தயார்'
            : 'Post-Learning Assessment Ready';
        body = ta
            ? 'உங்கள் முன்னேற்ற சதவீதத்தைக் காண கற்றலுக்குப் பின் மதிப்பீட்டை எடுத்துக் கொள்ளுங்கள்.'
            : 'Take your Post-Learning Assessment to measure your improvement percentage.';
        route = AppRoutes.assessment;
        cta = ta ? 'மதிப்பீடு எடு' : 'Take Assessment';
      } else {
        title = ta
            ? 'வினாடி வினா சவால் தயாராக உள்ளது'
            : 'Quiz Challenge Ready';
        body = ta
            ? 'Creative Commons மற்றும் பதிப்புரிமை வினாடி வினாவை முயற்சி செய்து உங்கள் மதிப்பெண்ணை உயர்த்துங்கள்.'
            : 'Test your Creative Commons & copyright mastery with a quick 5-question quiz.';
        route = AppRoutes.quizzes;
        cta = ta ? 'வினாடி வினா எடு' : 'Start Quiz';
      }

      items.add(
        SmartNotificationItem(
          id: 'notif_quiz_alert',
          category: NotificationCategory.quizNotification,
          title: title,
          body: body,
          scheduleLabel: ta ? 'வினாடி வினா எச்சரிக்கை' : 'Quiz Alert',
          actionLabel: cta,
          routePath: route,
          isRead: readIds.contains('notif_quiz_alert'),
        ),
      );
    }

    return items;
  }

  /// Builds an instant preview message when the user tests a channel.
  static String previewMessage({
    required NotificationCategory category,
    required NotificationPreferences prefs,
    required AppLanguage language,
  }) {
    final ta = language == AppLanguage.tamil;
    if (!prefs.masterEnabled || !prefs.isCategoryEnabled(category)) {
      return ta
          ? '${category.label(language)} முடக்கப்பட்டுள்ளது. முன்னோட்டம் பார்க்க முதலில் இயக்கவும்.'
          : '${category.label(language)} is currently turned off. Enable it to receive alerts.';
    }
    switch (category) {
      case NotificationCategory.dailyTip:
        return ta
            ? 'முன்னோட்டம்: தினசரி கற்றல் குறிப்பு — Creative Commons 4.0 உரிமத்திற்கு TASL குறிப்பைப் பயன்படுத்தவும்.'
            : 'Preview: Daily Learning Tip — Remember TASL (Title, Author, Source, License) when attributing CC works.';
      case NotificationCategory.lessonReminder:
        return ta
            ? 'முன்னோட்டம்: பாட நினைவூட்டல் (${prefs.reminderTime}) — இன்றைய உரிமப் பாடத்தைத் தொடங்குங்கள்.'
            : 'Preview: Lesson Reminder (${prefs.reminderTime}) — Time for your scheduled LICENSIA study session.';
      case NotificationCategory.unfinishedLearning:
        return ta
            ? 'முன்னோட்டம்: முடியாத பாட நினைவூட்டல் — உங்கள் நிலுவையில் உள்ள பாடத்தைத் தொடரவும்.'
            : 'Preview: Unfinished Learning — Continue your in-progress learning module to keep your streak alive.';
      case NotificationCategory.quizNotification:
        return ta
            ? 'முன்னோட்டம்: வினாடி வினா அறிவிப்பு — புதிய சூழ்நிலை கேள்விகள் காத்திருக்கின்றன!'
            : 'Preview: Quiz Notification — New scenario questions are ready to sharpen your licensing skills!';
    }
  }
}
