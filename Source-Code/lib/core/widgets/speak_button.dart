import 'package:material_ui/material_ui.dart';

import '../services/tts_service.dart';
import '../state/app_state.dart';

/// Accessible Text-to-Speech button that reads [text] aloud in the active
/// English or Tamil language, with full screen-reader Semantics support.
class SpeakButton extends StatelessWidget {
  const SpeakButton({
    super.key,
    required this.text,
    this.compact = false,
  });

  final String text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isTamil = appState.isTamil;
    final tts = TtsService.instance;

    return ValueListenableBuilder<bool>(
      valueListenable: tts.isSpeaking,
      builder: (context, speaking, _) {
        final label = speaking
            ? (isTamil ? 'நிறுத்து' : 'Stop Reading')
            : (isTamil ? 'படித்துக் காட்டு' : 'Read Aloud');

        void handleTap() {
          if (speaking) {
            tts.stop();
          } else {
            tts.speak(text, language: appState.language);
          }
        }

        if (compact) {
          return Semantics(
            button: true,
            label: label,
            child: IconButton(
              tooltip: label,
              icon: Icon(
                speaking
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_rounded,
              ),
              onPressed: handleTap,
            ),
          );
        }

        return Semantics(
          button: true,
          liveRegion: true,
          label: label,
          child: OutlinedButton.icon(
            onPressed: handleTap,
            icon: Icon(
              speaking ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
              size: 18,
            ),
            label: Text(label),
          ),
        );
      },
    );
  }
}
