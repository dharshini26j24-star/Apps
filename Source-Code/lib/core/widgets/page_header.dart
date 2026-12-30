import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import 'responsive_layout.dart';
import 'status_chip.dart';

/// Consistent header bar used across LICENSIA feature screens.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.showLayoutBadge = false,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final bool showLayoutBadge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final layout = ResponsiveLayout.of(context);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Semantics(
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            if (showLayoutBadge)
              StatusChip(
                label:
                    '${AppConfig.platformLabel} • ${AppConfig.layoutLabel(layout)}',
                tone: StatusTone.info,
                icon: layout == DeviceLayout.mobile
                    ? Icons.phone_android
                    : layout == DeviceLayout.tablet
                        ? Icons.tablet_mac
                        : Icons.desktop_windows,
              ),
            ?trailing,
          ],
        ),
      ],
    );
  }
}
