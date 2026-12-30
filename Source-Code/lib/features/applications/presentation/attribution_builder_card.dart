import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';

/// Interactive TASL (Title, Author, Source, License) attribution generator.
class AttributionBuilderCard extends StatefulWidget {
  const AttributionBuilderCard({super.key});

  @override
  State<AttributionBuilderCard> createState() => _AttributionBuilderCardState();
}

class _AttributionBuilderCardState extends State<AttributionBuilderCard> {
  final _titleController = TextEditingController(text: 'Open Licensing Chart');
  final _authorController = TextEditingController(text: 'LICENSIA Team');
  final _sourceController =
      TextEditingController(text: 'https://licensia.example/chart');
  String _license = 'CC BY 4.0';
  bool _isAdapted = false;

  static const List<String> _licenses = <String>[
    'CC BY 4.0',
    'CC BY-SA 4.0',
    'CC BY-ND 4.0',
    'CC BY-NC 4.0',
    'CC BY-NC-SA 4.0',
    'CC BY-NC-ND 4.0',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  String _buildAttribution() {
    final title = _titleController.text.trim().isEmpty
        ? 'Untitled Work'
        : _titleController.text.trim();
    final author = _authorController.text.trim().isEmpty
        ? 'Unknown Creator'
        : _authorController.text.trim();
    final source = _sourceController.text.trim();
    final sourcePart = source.isEmpty ? '' : ' ($source)';
    final slug = _license
        .toLowerCase()
        .replaceAll('cc ', '')
        .replaceAll(' 4.0', '');
    final link = 'https://creativecommons.org/licenses/$slug/4.0/';
    final adaptNote = _isAdapted ? ' Adapted from the original.' : '';
    return '"$title" by $author$sourcePart is licensed under $_license ($link).$adaptNote';
  }

  Future<void> _copyOutput() async {
    final text = _buildAttribution();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Generated TASL attribution copied to clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final output = _buildAttribution();

    return SectionCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Interactive TASL Attribution Builder',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const StatusChip(label: 'Live Preview', tone: StatusTone.info),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Enter the work details to generate a legally accurate Title-Author-Source-License credit line.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          ResponsiveGrid(
            mobileColumns: 1,
            tabletColumns: 2,
            desktopColumns: 2,
            children: [
              TextField(
                key: const ValueKey('builder_title_field'),
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Title of Work',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
              ),
              TextField(
                key: const ValueKey('builder_author_field'),
                controller: _authorController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Creator / Author',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              TextField(
                key: const ValueKey('builder_source_field'),
                controller: _sourceController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Source URL',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
              ),
              DropdownButtonFormField<String>(
                key: const ValueKey('builder_license_dropdown'),
                initialValue: _license,
                decoration: const InputDecoration(
                  labelText: 'License',
                  prefixIcon: Icon(Icons.verified_user_outlined),
                ),
                items: [
                  for (final lic in _licenses)
                    DropdownMenuItem<String>(value: lic, child: Text(lic)),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _license = val);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            key: const ValueKey('builder_adapted_switch'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Include modification / adaptation note'),
            subtitle: const Text(
              'Required by CC 4.0 whenever you crop, translate, or remix a work',
            ),
            value: _isAdapted,
            onChanged: (val) => setState(() => _isAdapted = val),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Generated Attribution',
                  style: textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  output,
                  key: const ValueKey('builder_output_text'),
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                LicensiaButton(
                  key: const ValueKey('builder_copy_btn'),
                  label: 'Copy Attribution',
                  icon: Icons.copy_rounded,
                  variant: LicensiaButtonVariant.secondary,
                  onPressed: _copyOutput,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
