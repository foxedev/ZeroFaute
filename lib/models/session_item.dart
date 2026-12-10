import 'exercise.dart';

/// Un exercice dans une séance, avec sa clé stable (carnet d'erreurs).
class SessionItem {
  const SessionItem(this.key, this.exercise);
  final String key;
  final Exercise exercise;
}
