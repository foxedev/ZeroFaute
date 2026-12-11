import 'dart:math';

import '../data/curriculum.dart';
import '../models/lesson.dart';
import '../models/session_item.dart';
import 'generators.dart';

/// Retrouve l'exercice correspondant à une clé du carnet d'erreurs.
/// Pour un exercice généré, une nouvelle phrase est construite sur la même règle.
SessionItem? itemForKey(String key, {Random? rng}) {
  final ref = exerciseIndex[key];
  if (ref != null) return SessionItem(key, ref.exercise, topic: topicForKey(key));
  final g = generatorForKey(key);
  if (g != null) return SessionItem(key, g.make(rng ?? Random()), topic: g.lessonId);
  return null;
}

/// Leçon dont relève une clé (null pour la banque d'entraînement).
String? topicForKey(String key) {
  final g = generatorForKey(key);
  if (g != null) return g.lessonId;
  final id = exerciseIndex[key]?.lesson.id;
  return id == 'bank' ? null : id;
}

/// Libellé affiché dans le carnet d'erreurs.
String? labelForKey(String key) {
  final g = generatorForKey(key);
  if (g != null) return '${g.title} (exercice généré)';
  return exerciseIndex[key]?.lesson.title;
}

Lesson? lessonById(String id) {
  for (final l in allLessons) {
    if (l.id == id) return l;
  }
  return null;
}
