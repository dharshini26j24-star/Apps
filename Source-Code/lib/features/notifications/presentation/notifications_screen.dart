import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/app_state.dart';
import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_metric_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/notification_settings.dart';

/// User-controlled Notification & Reminder Center supporting:
/// - Daily learning tips
/// - Scheduled lesson reminders
/// - Unfinished learning reminders
/// - Quiz notifications
/// with full per-category toggles, schedule picker, quiet hours, and previews.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationCategory? _selectedCategory;

  void _sendPreview(NotificationCategory category) {
    final appState = AppStateScope.of(context);
    final msg = NotificationEngine.previewMessage(
      category: category,
      prefs: appState.notificationPrefs,
      language: appState.language,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  IconData _categoryIcon(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.dailyTip:
        return Icons.lightbulb_outline_rounded;
      case NotificationCategory.lessonReminder:
        return Icons.schedule_rounded;
      case NotificationCategory.unfinishedLearning:
        return Icons.pending_actions_rounded;
      case NotificationCategory.quizNotification:
        return Icons.quiz_outlined;
    }
  }

  StatusTone _categoryTone(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.dailyTip:
        return StatusTone.info;
      case NotificationCategory.lessonReminder:
        return StatusTone.success;
      case NotificationCategory.unfinishedLearning:
        return StatusTone.warning;
      case NotificationCategory.quizNotification:
        return StatusTone.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final prefs = appState.notificationPrefs;
    final lang = appState.language;
    final ta = lang == AppLanguage.tamil;
    final allAlerts = appState.activeNotifications;
    final filteredAlerts = _selectedCategory == null
        ? allAlerts
        : allAlerts.where((a) => a.category == _selectedCategory).toList();
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.dashboard);
            }
          },
        ),
        title: Text(
          ta ? 'அறிவிப்புகள் & நினைவூட்டல்கள்' : 'Notifications & Reminders',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
              padding: ResponsiveLayout.pagePadding(context),
              children: [
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 280),
                  child: PageHeader(
                    title: ta
                        ? 'அறிவிப்புகள் & கற்றல் நினைவூட்டல்கள்'
                        : 'Notifications & Learning Reminders',
                    subtitle: ta
                        ? 'தினசரி கற்றல் குறிப்புகள், பாட நினைவூட்டல்கள், முடியாத பாடங்கள் மற்றும் வினாடி வினா அறிவிப்புகளை நீங்களே கட்டுப்படுத்துங்கள்.'
                        : 'Control daily learning tips, scheduled lesson reminders, unfinished learning nudges, and quiz notifications.',
                    trailing: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        LicensiaButton(
                          key: const ValueKey('notif_mark_all_read_btn'),
                          label: ta ? 'அனைத்தும் படித்தவை' : 'Mark All Read',
                          icon: Icons.done_all_rounded,
                          variant: LicensiaButtonVariant.secondary,
                          onPressed: appState.unreadNotificationCount == 0
                              ? null
                              : () => appState.markAllNotificationsRead(),
                        ),
                        LicensiaButton(
                          key: const ValueKey('notif_test_preview_btn'),
                          label: ta ? 'சோதனை அறிவிப்பு' : 'Test Notification',
                          icon: Icons.notifications_active_outlined,
                          onPressed: () =>
                              _sendPreview(NotificationCategory.dailyTip),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // KPI Summary
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 340),
                  child: ResponsiveGrid(
                    mobileColumns: 1,
                    tabletColumns: 3,
                    desktopColumns: 3,
                    children: [
                      StatMetricCard(
                        label: ta ? 'செயலில் உள்ள அறிவிப்புகள்' : 'Active Alerts',
                        value: '${allAlerts.length}',
                        subtitle:
                            '${appState.unreadNotificationCount} ${ta ? 'படிக்காதவை' : 'unread'}',
                        icon: Icons.notifications_rounded,
                        badgeLabel: prefs.masterEnabled ? 'Active' : 'Paused',
                        badgeTone: prefs.masterEnabled
                            ? StatusTone.success
                            : StatusTone.warning,
                      ),
                      StatMetricCard(
                        label: ta ? 'இயக்கப்பட்ட வகைகள்' : 'Enabled Channels',
                        value: '${prefs.enabledCategoryCount}/4',
                        subtitle: ta
                            ? 'பயனர் கட்டுப்பாட்டு அமைப்புகள்'
                            : 'User-controlled preferences',
                        icon: Icons.tune_rounded,
                        badgeLabel: prefs.quietHoursEnabled
                            ? 'Quiet Hours On'
                            : 'Standard',
                        badgeTone: StatusTone.info,
                      ),
                      StatMetricCard(
                        label: ta ? 'நினைவூட்டல் நேரம்' : 'Reminder Schedule',
                        value: prefs.reminderTime,
                        subtitle: prefs.reminderFrequency,
                        icon: Icons.alarm_rounded,
                        badgeLabel: prefs.reminderFrequency,
                        badgeTone: StatusTone.info,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // User-Controlled Notification Settings
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 400),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.settings_suggest_rounded,
                                color: colors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ta
                                    ? 'பயனர் அறிவிப்பு அமைப்புகள்'
                                    : 'User-Controlled Notification Settings',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            StatusChip(
                              label: prefs.masterEnabled
                                  ? '${prefs.enabledCategoryCount}/4 On'
                                  : 'All Muted',
                              tone: prefs.masterEnabled
                                  ? StatusTone.success
                                  : StatusTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          key: const ValueKey('notif_master_switch'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            ta
                                ? 'அனைத்து அறிவிப்புகளையும் இயக்கு'
                                : 'Enable LICENSIA Notifications',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: Text(
                            ta
                                ? 'அனைத்து குறிப்புகள், பாட மற்றும் வினாடி வினா நினைவூட்டல்களை உடனடியாக இயக்க/இடைநிறுத்த.'
                                : 'Master control to enable or pause all tips, reminders, and quiz alerts.',
                          ),
                          value: prefs.masterEnabled,
                          onChanged: (val) =>
                              appState.updateNotificationPreferences(
                            prefs.copyWith(masterEnabled: val),
                          ),
                        ),
                        const Divider(height: 14),
                        SwitchListTile(
                          key: const ValueKey('notif_toggle_daily_tips'),
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.lightbulb_outline_rounded),
                          title: Text(
                            NotificationCategory.dailyTip.label(lang),
                          ),
                          subtitle: const Text(
                            'Bite-sized daily copyright, Creative Commons, and TASL attribution tips',
                          ),
                          value: prefs.dailyTipsEnabled,
                          onChanged: prefs.masterEnabled
                              ? (val) => appState.updateNotificationPreferences(
                                    prefs.copyWith(dailyTipsEnabled: val),
                                  )
                              : null,
                        ),
                        SwitchListTile(
                          key: const ValueKey('notif_toggle_lesson_reminders'),
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.schedule_rounded),
                          title: Text(
                            NotificationCategory.lessonReminder.label(lang),
                          ),
                          subtitle: Text(
                            'Scheduled study prompt at ${prefs.reminderTime} (${prefs.reminderFrequency})',
                          ),
                          value: prefs.lessonRemindersEnabled,
                          onChanged: prefs.masterEnabled
                              ? (val) => appState.updateNotificationPreferences(
                                    prefs.copyWith(lessonRemindersEnabled: val),
                                  )
                              : null,
                        ),
                        SwitchListTile(
                          key: const ValueKey(
                              'notif_toggle_unfinished_learning'),
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.pending_actions_rounded),
                          title: Text(
                            NotificationCategory.unfinishedLearning.label(lang),
                          ),
                          subtitle: const Text(
                            'Friendly nudges to finish incomplete Beginner, Intermediate, and Advanced lessons',
                          ),
                          value: prefs.unfinishedLearningEnabled,
                          onChanged: prefs.masterEnabled
                              ? (val) => appState.updateNotificationPreferences(
                                    prefs.copyWith(
                                      unfinishedLearningEnabled: val,
                                    ),
                                  )
                              : null,
                        ),
                        SwitchListTile(
                          key: const ValueKey(
                              'notif_toggle_quiz_notifications'),
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.quiz_outlined),
                          title: Text(
                            NotificationCategory.quizNotification.label(lang),
                          ),
                          subtitle: const Text(
                            'Alerts for missed-question practice quizzes, new challenges, and Post-Learning Assessment',
                          ),
                          value: prefs.quizNotificationsEnabled,
                          onChanged: prefs.masterEnabled
                              ? (val) => appState.updateNotificationPreferences(
                                    prefs.copyWith(
                                      quizNotificationsEnabled: val,
                                    ),
                                  )
                              : null,
                        ),
                        const Divider(height: 18),
                        Text(
                          'Preferred Reminder Time',
                          style: textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final slot in kReminderTimeOptions)
                              ChoiceChip(
                                key: ValueKey('notif_time_$slot'),
                                label: Text(slot),
                                selected: prefs.reminderTime == slot,
                                onSelected: prefs.masterEnabled
                                    ? (_) =>
                                        appState.updateNotificationPreferences(
                                          prefs.copyWith(reminderTime: slot),
                                        )
                                    : null,
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Reminder Frequency',
                          style: textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final freq in kReminderFrequencyOptions)
                              ChoiceChip(
                                key: ValueKey('notif_freq_$freq'),
                                label: Text(freq),
                                selected: prefs.reminderFrequency == freq,
                                onSelected: prefs.masterEnabled
                                    ? (_) =>
                                        appState.updateNotificationPreferences(
                                          prefs.copyWith(
                                            reminderFrequency: freq,
                                          ),
                                        )
                                    : null,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          key: const ValueKey('notif_quiet_hours_switch'),
                          contentPadding: EdgeInsets.zero,
                          secondary: const Icon(Icons.bedtime_outlined),
                          title: const Text('Quiet Hours (10:00 PM – 7:00 AM)'),
                          subtitle: const Text(
                            'Suppress reminder alerts overnight so study nudges arrive only during daytime hours',
                          ),
                          value: prefs.quietHoursEnabled,
                          onChanged: prefs.masterEnabled
                              ? (val) => appState.updateNotificationPreferences(
                                    prefs.copyWith(quietHoursEnabled: val),
                                  )
                              : null,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Preview a Notification Channel',
                          style: textTheme.labelLarge,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final cat in NotificationCategory.values)
                              ActionChip(
                                key: ValueKey('notif_preview_${cat.key}'),
                                avatar: Icon(_categoryIcon(cat), size: 16),
                                label: Text(cat.label(lang)),
                                onPressed: () => _sendPreview(cat),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Smart Notification Feed
                AnimatedFadeSlide(
                  duration: const Duration(milliseconds: 460),
                  child: SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.inbox_rounded, color: colors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ta
                                    ? 'செயலில் உள்ள நினைவூட்டல் பெட்டி'
                                    : 'Active Smart Reminders & Alerts',
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: Text('All (${allAlerts.length})'),
                              selected: _selectedCategory == null,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = null),
                            ),
                            for (final cat in NotificationCategory.values)
                              ChoiceChip(
                                label: Text(cat.label(lang)),
                                selected: _selectedCategory == cat,
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = cat),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (filteredAlerts.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              prefs.masterEnabled
                                  ? 'No notifications active for this channel. Enable the toggle above to receive alerts.'
                                  : 'All notifications are paused by your notification settings.',
                              style: textTheme.bodyMedium,
                            ),
                          )
                        else
                          for (var i = 0; i < filteredAlerts.length; i++) ...[
                            _NotificationFeedCard(
                              item: filteredAlerts[i],
                              icon: _categoryIcon(filteredAlerts[i].category),
                              tone: _categoryTone(filteredAlerts[i].category),
                              categoryLabel:
                                  filteredAlerts[i].category.label(lang),
                              onAction: () async {
                                await appState
                                    .markNotificationRead(filteredAlerts[i].id);
                                if (context.mounted) {
                                  context.go(filteredAlerts[i].routePath);
                                }
                              },
                              onMarkRead: () => appState
                                  .markNotificationRead(filteredAlerts[i].id),
                            ),
                            if (i < filteredAlerts.length - 1)
                              const Divider(height: 18),
                          ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationFeedCard extends StatelessWidget {
  const _NotificationFeedCard({
    required this.item,
    required this.icon,
    required this.tone,
    required this.categoryLabel,
    required this.onAction,
    required this.onMarkRead,
  });

  final SmartNotificationItem item;
  final IconData icon;
  final StatusTone tone;
  final String categoryLabel;
  final VoidCallback onAction;
  final VoidCallback onMarkRead;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: item.isRead
              ? colors.surfaceContainerHighest
              : colors.primaryContainer,
          child: Icon(
            icon,
            size: 18,
            color: item.isRead ? colors.onSurfaceVariant : colors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    item.title,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  StatusChip(label: categoryLabel, tone: tone),
                  if (!item.isRead)
                    const StatusChip(label: 'New', tone: StatusTone.success),
                ],
              ),
              const SizedBox(height: 4),
              Text(item.body, style: textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                item.scheduleLabel,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  FilledButton.tonal(
                    key: ValueKey('notif_action_${item.id}'),
                    onPressed: onAction,
                    child: Text(item.actionLabel),
                  ),
                  if (!item.isRead)
                    TextButton(
                      key: ValueKey('notif_read_${item.id}'),
                      onPressed: onMarkRead,
                      child: const Text('Mark Read'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
