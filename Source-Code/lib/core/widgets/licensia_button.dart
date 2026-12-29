import 'package:material_ui/material_ui.dart';

enum LicensiaButtonVariant { primary, secondary, outline }

/// Reusable accessible button with 48px minimum tap target and loading state.
class LicensiaButton extends StatelessWidget {
  const LicensiaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = LicensiaButtonVariant.primary,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final LicensiaButtonVariant variant;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLoading) ...[
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );

    switch (variant) {
      case LicensiaButtonVariant.primary:
        return FilledButton(onPressed: effectiveOnPressed, child: child);
      case LicensiaButtonVariant.secondary:
        return FilledButton.tonal(onPressed: effectiveOnPressed, child: child);
      case LicensiaButtonVariant.outline:
        return OutlinedButton(onPressed: effectiveOnPressed, child: child);
    }
  }
}
