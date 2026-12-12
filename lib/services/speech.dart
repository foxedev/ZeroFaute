import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Synthèse vocale (interface, pour pouvoir la remplacer dans les tests).
abstract class SpeechEngine {
  /// Lit [text] et se termine quand la lecture est finie.
  /// Retourne false si la synthèse vocale n'est pas disponible.
  Future<bool> speak(String text, {bool slow = false});

  Future<void> stop();
}

/// Lecture à voix haute avec la voix française du système.
class Speaker implements SpeechEngine {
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
      return;
    }
    try {
      // Attendre la fin de chaque phrase : indispensable pour enchaîner la dictée.
      await _tts!.awaitSpeakCompletion(true);
    } catch (_) {
      // Non pris en charge : le lecteur de dictée estime alors la durée.
    }
  }

  /// Débit : l'échelle n'est pas la même sur le Web (1 = normal) et sur mobile (0,5 = normal).
  static double rate({required bool slow}) => kIsWeb ? (slow ? 0.65 : 0.95) : (slow ? 0.3 : 0.45);

  @override
  Future<bool> speak(String text, {bool slow = false}) async {
    await _init();
    if (!_ready) return false;
    try {
      await _tts!.stop();
      await _tts!.setSpeechRate(rate(slow: slow));
      await _tts!.speak(text);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
