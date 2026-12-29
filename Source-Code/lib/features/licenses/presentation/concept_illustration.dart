import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../data/legal_concepts_data.dart';

/// Offline-safe visual illustration widget explaining each legal concept
/// through a crisp white-and-blue diagram.
class ConceptIllustration extends StatelessWidget {
  const ConceptIllustration({
    super.key,
    required this.type,
  });

  final ConceptIllustrationType type;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final steps = _stepsForType(type);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primaryContainer.withValues(alpha: 0.55),
            colors.secondaryContainer.withValues(alpha: 0.45),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 10,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            _DiagramNode(
              icon: steps[i].icon,
              label: steps[i].label,
              accent: steps[i].accent,
            ),
            if (i < steps.length - 1)
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: colors.primary.withValues(alpha: 0.7),
              ),
          ],
        ],
      ),
    );
  }

  List<_DiagramStep> _stepsForType(ConceptIllustrationType type) {
    switch (type) {
      case ConceptIllustrationType.copyright:
        return const [
          _DiagramStep(Icons.draw_rounded, 'Create Work', LicensiaTheme.primaryBlue),
          _DiagramStep(Icons.copyright_rounded, 'Auto Protected', LicensiaTheme.deepBlue),
          _DiagramStep(Icons.shield_rounded, 'All Rights', LicensiaTheme.info),
        ];
      case ConceptIllustrationType.creativeCommons:
        return const [
          _DiagramStep(Icons.auto_stories_rounded, 'Creator Shares', LicensiaTheme.primaryBlue),
          _DiagramStep(Icons.tune_rounded, 'BY / SA / NC', LicensiaTheme.skyBlue),
          _DiagramStep(Icons.groups_rounded, 'Safe Reuse', LicensiaTheme.success),
        ];
      case ConceptIllustrationType.ownership:
        return const [
          _DiagramStep(Icons.person_rounded, 'Creator / Org', LicensiaTheme.primaryBlue),
          _DiagramStep(Icons.description_rounded, 'Legal Title', LicensiaTheme.deepBlue),
          _DiagramStep(Icons.verified_rounded, 'Control', LicensiaTheme.success),
        ];
      case ConceptIllustrationType.permission:
        return const [
          _DiagramStep(Icons.mail_outline_rounded, 'Request', LicensiaTheme.primaryBlue),
          _DiagramStep(Icons.check_circle_rounded, 'Owner Approves', LicensiaTheme.success),
          _DiagramStep(Icons.task_alt_rounded, 'Legal Use', LicensiaTheme.skyBlue),
        ];
      case ConceptIllustrationType.restrictions:
        return const [
          _DiagramStep(Icons.rule_rounded, 'License Terms', LicensiaTheme.primaryBlue),
          _DiagramStep(Icons.money_off_rounded, 'No Commercial', LicensiaTheme.warning),
          _DiagramStep(Icons.block_rounded, 'No Remix (ND)', LicensiaTheme.danger),
        ];
      case ConceptIllustrationType.licensing:
        return const [
          _DiagramStep(Icons.badge_rounded, 'Owner Keeps Title', LicensiaTheme.deepBlue),
          _DiagramStep(Icons.vpn_key_rounded, 'License Key', LicensiaTheme.primaryBlue),
          _DiagramStep(Icons.apps_rounded, 'User Rights', LicensiaTheme.success),
        ];
      case ConceptIllustrationType.publicDomain:
        return const [
          _DiagramStep(Icons.lock_open_rounded, 'CC0 / Expired', LicensiaTheme.success),
          _DiagramStep(Icons.public_rounded, 'Public Domain', LicensiaTheme.primaryBlue),
          _DiagramStep(Icons.rocket_launch_rounded, 'Free for All', LicensiaTheme.skyBlue),
        ];
    }
  }
}

class _DiagramStep {
  const _DiagramStep(this.icon, this.label, this.accent);
  final IconData icon;
  final String label;
  final Color accent;
}

class _DiagramNode extends StatelessWidget {
  const _DiagramNode({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: accent.withValues(alpha: 0.4)),
          ),
          child: Icon(icon, size: 18, color: accent),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
        ),
      ],
    );
  }
}
