import 'package:material_ui/material_ui.dart';

import '../localization/app_localizations.dart';
import 'licensia_button.dart';
import 'status_chip.dart';

/// Displays localized in-app legal awareness, renewal, and study notifications.
Future<void> showLocalizedNotificationsDialog(BuildContext context) {
  final strings = AppStrings.of(context);
  final items = strings.sampleNotifications;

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
            StatusChip(label: '${items.length}', tone: StatusTone.info),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                    items[i].timeLabel,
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
          LicensiaButton(
            label: strings.btnClose,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      );
    },
  );
}
