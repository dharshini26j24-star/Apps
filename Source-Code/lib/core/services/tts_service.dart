import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../localization/app_localizations.dart';

/// Cross-platform Text-to-Speech controller for LICENSIA (Android APK & Web Portal).
/// Gracefully handles environments where native TTS plugins are unavailable.
class TtsService {
  TtsService._internal();

  static final TtsService instance = TtsService._internal();

  FlutterTts? _tts;
  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);
  String? _lastSpokenText;
  double _speechRate = 0.5;

  String? get lastSpokenText => _lastSpokenText;
  double get speechRate => _speechRate;

  FlutterTts _ensureEngine() {
    if (_tts != null) return _tts!;
    final engine = FlutterTts();
    try {
      engine.setCompletionHandler(() {
        isSpeaking.value = false;
      });
      engine.setCancelHandler(() {
        isSpeaking.value = false;
      });
      engine.setErrorHandler((_) {
        isSpeaking.value = false;
      });
    } catch (_) {
      // Ignore handler errors on headless/test platforms.
    }
    _tts = engine;
    return engine;
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.3, 1.0);
    try {
      await _ensureEngine().setSpeechRate(_speechRate);
    } catch (_) {
      // Safe fallback when plugin channel is unavailable.
    }
  }

  Future<void> speak(
    String text, {
    AppLanguage language = AppLanguage.english,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _lastSpokenText = trimmed;
    isSpeaking.value = true;
    try {
      final engine = _ensureEngine();
      await engine.stop();
      await engine.setLanguage(
        language == AppLanguage.tamil ? 'ta-IN' : 'en-US',
      );
      await engine.setSpeechRate(_speechRate);
      await engine.setPitch(1.0);
      await engine.speak(trimmed);
    } catch (_) {
      // In widget tests or unsupported platforms, keep state clean without crashing.
      isSpeaking.value = false;
    }
  }

  Future<void> stop() async {
    isSpeaking.value = false;
    try {
      await _tts?.stop();
    } catch (_) {
      // Ignore stop errors when plugin channel is unavailable.
    }
  }
}
