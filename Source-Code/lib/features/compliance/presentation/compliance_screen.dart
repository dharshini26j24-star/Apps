import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';

/// Regulatory compliance & audit readiness module.
class ComplianceScreen extends StatelessWidget {
  const ComplianceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Compliance')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StatusChip(
                      label: 'Audit & Standards',
                      tone: StatusTone.warning,
                      icon: Icons.gavel_outlined,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Compliance & Audit Readiness',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Structured for regulatory checklists, renewal reminders, and verification logs.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
