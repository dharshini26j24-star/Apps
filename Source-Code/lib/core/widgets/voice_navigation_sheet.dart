import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../services/tts_service.dart';
import '../services/voice_command_router.dart';
import '../state/app_state.dart';
import 'licensia_button.dart';
import 'status_chip.dart';

/// Opens the Voice-Friendly Navigation dialog supporting spoken dictation
/// (via OS microphone keyboard / voice input) and accessible one-tap voice chips
/// with TTS spoken confirmation.
Future<void> showVoiceNavigationDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => const _VoiceNavigationDialog(),
  );
}

class _VoiceNavigationDialog extends StatefulWidget {
  const _VoiceNavigationDialog();

  @override
  State<_VoiceNavigationDialog> createState() => _VoiceNavigationDialogState();
}

class _VoiceNavigationDialogState extends State<_VoiceNavigationDialog> {
  final TextEditingController _commandController = TextEditingController();
  String? _feedback;

  @override
  void dispose() {
    _commandController.dispose();
    super.dispose();
  }

  Future<void> _executeCommand(String raw) async {
    final appState = AppStateScope.of(context);
    final match = VoiceCommandRouter.resolveCommand(raw);
    if (match == null) {
      setState(() {
        _feedback = appState.isTamil
            ? 'கட்டளை புரியவில்லை. "வினாடி வினா", "பாடங்கள்", "உரிமங்கள்" அல்லது "அமைப்புகள்" என முயற்சிக்கவும்.'
            : 'Command not recognized. Try "open quizzes", "go to lessons", "compare licenses", or "knowledge centre".';
      });
      return;
    }

    final language = appState.language;
    final announcement = appState.isTamil
        ? '${match.labelTa} பக்கத்திற்கு செல்கிறது'
        : 'Navigating to ${match.labelEn}';
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(match.routePath);
    TtsService.instance.speak(announcement, language: language);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isTamil = appState.isTamil;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Semantics(
        header: true,
        child: Row(
          children: [
            Icon(Icons.mic_rounded, color: colors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isTamil ? 'குரல் வழிசெலுத்தல்' : 'Voice-Friendly Navigation',
              ),
            ),
            StatusChip(
              label: isTamil ? 'தமிழ் / EN' : 'EN / தமிழ்',
              tone: StatusTone.info,
            ),
          ],
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isTamil
                    ? 'மைக்ரோஃபோன் மூலம் கட்டளையைச் சொல்லுங்கள் அல்லது கீழே உள்ள பெரிய பொத்தானைத் தட்டவும்.'
                    : 'Dictate a voice command (e.g. "open quizzes", "go to lessons", "compare licenses") or tap a voice destination below.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('voice_command_field'),
                controller: _commandController,
                textInputAction: TextInputAction.go,
                onSubmitted: _executeCommand,
                decoration: InputDecoration(
                  labelText:
                      isTamil ? 'குரல் கட்டளை' : 'Speak or type command',
                  hintText: isTamil
                      ? 'உதாரணம்: வினாடி வினா, பாடங்கள், உரிமங்கள்'
                      : 'e.g. open quizzes, knowledge centre, profile',
                  prefixIcon: const Icon(Icons.record_voice_over_rounded),
                ),
              ),
              if (_feedback != null) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _feedback!,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              LicensiaButton(
                key: const ValueKey('voice_command_go_btn'),
                label: isTamil ? 'இயக்கு' : 'Run Voice Command',
                icon: Icons.play_arrow_rounded,
                onPressed: () => _executeCommand(_commandController.text),
              ),
              const SizedBox(height: 16),
              Text(
                isTamil ? 'விரைவு குரல் இடங்கள்' : 'Quick Voice Destinations',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in VoiceCommandRouter.quickCommands)
                    ActionChip(
                      key: ValueKey('voice_quick_${item.routePath}'),
                      avatar: const Icon(Icons.mic_none_rounded, size: 16),
                      label: Text(isTamil ? item.labelTa : item.labelEn),
                      onPressed: () => _executeCommand(
                        isTamil ? item.labelTa : item.labelEn,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isTamil ? 'மூடுக' : 'Close'),
        ),
      ],
    );
  }
}
