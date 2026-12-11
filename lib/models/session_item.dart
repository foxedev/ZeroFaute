import 'exercise.dart';

/// Un exercice dans une séance, avec sa clé stable (carnet d'erreurs).
class SessionItem {
  const SessionItem(this.key, this.exercise, {this.topic});
  final String key;
  final Exercise exercise;

  /// Leçon dont relève l'exercice (pour « Mes pièges ») ; déduite de la clé si null.
  final String? topic;
}
