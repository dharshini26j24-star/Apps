import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum StatusTone { success, warning, danger, info }

/// Compact status pill for license states, compliance health, and platform mode.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = StatusTone.info,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  Color _toneColor() {
    switch (tone) {
      case StatusTone.success:
        return LicensiaTheme.success;
      case StatusTone.warning:
        return LicensiaTheme.warning;
      case StatusTone.danger:
        return LicensiaTheme.danger;
      case StatusTone.info:
        return LicensiaTheme.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _toneColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
