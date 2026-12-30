import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_localizations.dart';
import '../router/app_routes.dart';
import '../state/app_state.dart';
import 'licensia_button.dart';
import 'status_chip.dart';

/// Displays live localized notifications (daily learning tips, lesson
/// reminders, unfinished learning reminders, and quiz notifications)
/// respecting user-controlled notification settings.
Future<void> showLocalizedNotificationsDialog(BuildContext context) {
  final strings = AppStrings.of(context);
  final appState = AppStateScope.of(context);
  final items = appState.activeNotifications;
  final prefs = appState.notificationPrefs;

  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final textTheme = Theme.of(ctx).textTheme;
      final colors = Theme.of(ctx).colorScheme;
      return AlertDialog(
        title: Row(
          children: [
            Icon(Icons.notifications_active_rounded, color: colors.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(strings.btnNotifications)),
            StatusChip(
              label: prefs.masterEnabled ? '${items.length}' : 'Muted',
              tone: prefs.masterEnabled ? StatusTone.info : StatusTone.warning,
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (items.isEmpty)
                  Text(
                    'Notifications are currently paused. Open Notification Settings to enable daily tips, lesson reminders, unfinished learning nudges, or quiz alerts.',
                    style: textTheme.bodyMedium,
                  )
                else
                  for (var i = 0; i < items.length; i++) ...[
                    Text(
                      items[i].title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(items[i].body, style: textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Text(
                      items[i].scheduleLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (i < items.length - 1) const Divider(height: 18),
                  ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            key: const ValueKey('notif_dialog_settings_btn'),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.push(AppRoutes.notifications);
            },
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Notification Settings'),
          ),
          LicensiaButton(
            label: strings.btnClose,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      );
    },
  );
}
