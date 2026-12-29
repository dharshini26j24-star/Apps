import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/licensia_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/dashboard_content.dart';

/// Interactive quick-quiz dialog launched directly from the LICENSIA dashboard.
/// Returns the integer score when completed, or null if dismissed.
class QuickQuizDialog extends StatefulWidget {
  const QuickQuizDialog({super.key, required this.quiz});

  final DashboardQuiz quiz;

  @override
  State<QuickQuizDialog> createState() => _QuickQuizDialogState();
}

class _QuickQuizDialogState extends State<QuickQuizDialog> {
  int _index = 0;
  int _score = 0;
  int? _selectedOption;
  bool _finished = false;

  void _submitOrNext() {
    final question = widget.quiz.questions[_index];
    if (_selectedOption == null) return;

    if (_selectedOption == question.correctIndex) {
      _score++;
    }

    if (_index + 1 < widget.quiz.questions.length) {
      setState(() {
        _index++;
        _selectedOption = null;
      });
    } else {
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final total = widget.quiz.questions.length;

    if (_finished) {
      final percent = ((_score / total) * 100).round();
      return AlertDialog(
        title: Text(widget.quiz.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              percent >= 60
                  ? Icons.emoji_events_rounded
                  : Icons.menu_book_rounded,
              size: 48,
              color: percent >= 60
                  ? LicensiaTheme.success
                  : LicensiaTheme.warning,
            ),
            const SizedBox(height: 12),
            Text(
              'You scored $_score / $total ($percent%)',
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Your score will be saved to your LICENSIA Quiz History.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          LicensiaButton(
            key: const ValueKey('quiz_dialog_finish_btn'),
            label: 'Save & Close',
            icon: Icons.check_rounded,
            onPressed: () => Navigator.of(context).pop(_score),
          ),
        ],
      );
    }

    final question = widget.quiz.questions[_index];
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(widget.quiz.title)),
          StatusChip(label: '${_index + 1}/$total', tone: StatusTone.info),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              question.prompt,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < question.options.length; i++) ...[
              InkWell(
                key: ValueKey('quiz_option_$i'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _selectedOption = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _selectedOption == i
                        ? colors.primaryContainer
                        : colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedOption == i
                          ? colors.primary
                          : colors.outlineVariant,
                      width: _selectedOption == i ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _selectedOption == i
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: _selectedOption == i
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(question.options[i])),
                    ],
                  ),
                ),
              ),
              if (i < question.options.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        LicensiaButton(
          key: const ValueKey('quiz_dialog_next_btn'),
          label: _index + 1 < total ? 'Next' : 'Submit',
          onPressed: _selectedOption == null ? null : _submitOrNext,
        ),
      ],
    );
  }
}
