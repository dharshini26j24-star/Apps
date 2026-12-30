import 'package:material_ui/material_ui.dart';

import '../localization/app_localizations.dart';
import '../state/app_state.dart';

/// Compact bilingual toggle (EN | தமிழ்) that switches LICENSIA's language
/// live across navigation, lessons, buttons, quizzes, and notifications.
class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({
    super.key,
    this.compact = false,
  });

  final bool compact;

  Future<void> _select(BuildContext context, AppLanguage lang) async {
    final appState = AppStateScope.of(context);
    if (appState.language == lang) return;
    await appState.setLanguage(lang);
    if (!context.mounted) return;
    final strings = AppStrings.forLanguage(lang);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(strings.notifLanguageSwitched),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final current = appState.language;

    if (compact) {
      return SegmentedButton<AppLanguage>(
        showSelectedIcon: false,
        style: const ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        segments: const <ButtonSegment<AppLanguage>>[
          ButtonSegment<AppLanguage>(
            value: AppLanguage.english,
            label: Text('EN', key: ValueKey('lang_switch_en')),
          ),
          ButtonSegment<AppLanguage>(
            value: AppLanguage.tamil,
            label: Text('தமிழ்', key: ValueKey('lang_switch_ta')),
          ),
        ],
        selected: <AppLanguage>{current},
        onSelectionChanged: (sel) => _select(context, sel.first),
      );
    }

    return SegmentedButton<AppLanguage>(
      segments: const <ButtonSegment<AppLanguage>>[
        ButtonSegment<AppLanguage>(
          value: AppLanguage.english,
          icon: Icon(Icons.translate_rounded),
          label: Text('English', key: ValueKey('lang_switch_en')),
        ),
        ButtonSegment<AppLanguage>(
          value: AppLanguage.tamil,
          icon: Icon(Icons.language_rounded),
          label: Text('தமிழ்', key: ValueKey('lang_switch_ta')),
        ),
      ],
      selected: <AppLanguage>{current},
      onSelectionChanged: (sel) => _select(context, sel.first),
    );
  }
}
