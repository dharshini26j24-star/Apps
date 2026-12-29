import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';

/// License inventory & credential registry module for LICENSIA.
class LicensesScreen extends StatelessWidget {
  const LicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Licenses')),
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
                      label: 'Registry Module',
                      tone: StatusTone.success,
                      icon: Icons.verified_user_outlined,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'License Inventory',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Configured to display active credentials, expiration alerts, and downloadable license records across Android APK and Web Portal.',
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
