import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/animated_fade_slide.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';

/// License application submission & renewal workflow module.
class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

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
                  title: 'Applications',
                  subtitle:
                      'Submit new license requests, upload documents, and track renewals.',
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
                        label: 'Workflow Hub',
                        tone: StatusTone.info,
                        icon: Icons.assignment_outlined,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Applications & Renewals',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Structured for guided multi-step applications, document verification, and real-time review status updates.',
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
