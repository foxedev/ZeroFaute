// « Mes pièges » : les règles sur lesquelles l'utilisateur se trompe le plus,
// avec la question-réflexe à se poser, et une séance ciblée.

import 'dart:math';

import '../data/curriculum.dart';
import '../data/reflexes.dart';
import '../models/exercise.dart';
import '../models/lesson.dart';
import '../models/session_item.dart';
import 'generators.dart';
import 'items.dart';
import 'progress.dart';

class Trap {
  const Trap(this.lesson, this.score, this.reflex);
  final Lesson lesson;

  /// Erreurs récentes (pondérées : les bonnes réponses font baisser le score).
  final double score;
  final String reflex;
}

/// Pièges de l'utilisateur, du plus fréquent au moins fréquent.
List<Trap> myTraps(ProgressStore s, {int max = 6}) {
  final entries = s.trapScores.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final out = <Trap>[];
  for (final e in entries) {
    final lesson = lessonById(e.key);
    final reflex = reflexes[e.key];
    if (lesson == null || reflex == null) continue;
    out.add(Trap(lesson, e.value, reflex));
    if (out.length >= max) break;
  }
  return out;
}

/// Grille de relecture à copier : une ligne par piège.
String trapChecklist(List<Trap> traps) =>
    ['Ma grille de relecture (Zéro Faute)', for (final t in traps) '☐ ${t.lesson.title} : ${t.reflex}'].join('\n');

/// Types adaptés à une séance rapide et ciblée.
const _quickTypes = {
  ExerciseType.qcm,
  ExerciseType.gap,
  ExerciseType.typed,
  ExerciseType.findError,
  ExerciseType.trueFalse,
  ExerciseType.spot,
};

/// Séance ciblée (≈ 12 exercices) sur les 3 premiers pièges : erreurs déjà
/// commises, exercices de la leçon et, quand il existe, un exercice généré.
List<SessionItem> buildTrapsSession(ProgressStore s, {Random? rng, int perTrap = 4}) {
  final r = rng ?? Random();
  final items = <SessionItem>[];
  final used = <String>{};
  for (final trap in myTraps(s, max: 3)) {
    final lessonItems = <SessionItem>[];
    // 1. Les erreurs déjà commises sur cette leçon.
    for (final k in s.mistakes.keys) {
      if (topicForKey(k) != trap.lesson.id || used.contains(k)) continue;
      final item = itemForKey(k, rng: r);
      if (item != null) lessonItems.add(item);
      if (lessonItems.length >= perTrap ~/ 2) break;
    }
    // 2. Un exercice généré sur la même règle.
    for (final g in generators.where((g) => g.lessonId == trap.lesson.id).take(1)) {
      lessonItems.add(generateItem(g, r));
    }
    // 3. Des exercices de la leçon, pris au hasard.
    final pool = [
      for (var i = 0; i < trap.lesson.exercises.length; i++)
        if (_quickTypes.contains(trap.lesson.exercises[i].type)) exerciseKey(trap.lesson.id, i),
    ]..shuffle(r);
    for (final k in pool) {
      if (lessonItems.length >= perTrap) break;
      if (used.contains(k) || lessonItems.any((it) => it.key == k)) continue;
      lessonItems.add(SessionItem(k, exerciseIndex[k]!.exercise, topic: trap.lesson.id));
    }
    for (final it in lessonItems) {
      used.add(it.key);
    }
    items.addAll(lessonItems);
  }
  return items..shuffle(r);
}
