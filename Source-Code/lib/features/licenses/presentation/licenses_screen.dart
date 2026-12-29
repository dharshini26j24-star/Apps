import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';

/// License inventory & credential registry module for LICENSIA.
class LicensesScreen extends StatelessWidget {
  const LicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: ListView(
            padding: ResponsiveLayout.pagePadding(context),
            children: [
              const AnimatedFadeSlide(
                child: PageHeader(
                  title: 'Licenses',
                  subtitle:
                      'Centralized credential registry for active permits and certificates.',
                ),
              ),
              const SizedBox(height: 18),
              AnimatedFadeSlide(
                duration: const Duration(milliseconds: 480),
                child: SectionCard(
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
                        'Ready to browse active credentials, filter by category, monitor expiry timelines, and download certificates across mobile and web.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
