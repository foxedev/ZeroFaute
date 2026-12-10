import 'package:flutter_tts/flutter_tts.dart';

/// Lecture à voix haute pour les dictées (voix française du système).
class Speaker {
  Speaker._();
  static final Speaker instance = Speaker._();

  FlutterTts? _tts;
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    try {
      _tts = FlutterTts();
      await _tts!.setLanguage('fr-FR');
      await _tts!.setPitch(1.0);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// Lit [text] ; [slow] ralentit le débit pour mieux entendre.
  /// Retourne false si la synthèse vocale n'est pas disponible.
  Future<bool> speak(String text, {bool slow = false}) async {
    await _init();
    if (!_ready) return false;
    try {
      await _tts!.stop();
      await _tts!.setSpeechRate(slow ? 0.25 : 0.45);
      await _tts!.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
