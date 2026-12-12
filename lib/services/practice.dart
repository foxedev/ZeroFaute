import 'dart:math';

import '../data/bank.dart';
import '../data/curriculum.dart';
import '../models/exercise.dart';
import '../models/session_item.dart';

/// Types retenus pour le diagnostic (rapides à corriger, sans audio ni saisie longue).
const _diagnosticTypes = {
  ExerciseType.qcm,
  ExerciseType.gap,
  ExerciseType.typed,
  ExerciseType.findError,
  ExerciseType.trueFalse,
  ExerciseType.spot,
};

String _bankKey(int i) => exerciseKey(bankLesson.id, i);

/// Diagnostic : 2 questions par module (modules 1 à 10), choisies de façon déterministe
/// et réparties dans le module. Les modules sont identifiables via [exerciseIndex].
List<SessionItem> buildDiagnostic() {
  final items = <SessionItem>[];
  for (final m in curriculum.where((m) => m.id != 'm11')) {
    final pool = <SessionItem>[];
    for (final l in m.lessons) {
      for (var i = 0; i < l.exercises.length; i++) {
        if (_diagnosticTypes.contains(l.exercises[i].type)) {
          pool.add(SessionItem(exerciseKey(l.id, i), l.exercises[i]));
        }
      }
    }
    if (pool.isEmpty) continue;
    final a = pool.length ~/ 4;
    final b = (pool.length * 3) ~/ 4;
    items.add(pool[a]);
    if (b != a) items.add(pool[b]);
  }
  return items;
}

/// Pourcentage de réussite par module à partir des résultats d'un diagnostic.
Map<String, int> diagnosticScores(Map<String, bool> results) {
  final total = <String, int>{};
  final good = <String, int>{};
  results.forEach((key, ok) {
    final m = exerciseIndex[key]?.module.id;
    if (m == null) return;
    total[m] = (total[m] ?? 0) + 1;
    if (ok) good[m] = (good[m] ?? 0) + 1;
  });
  return {for (final m in total.keys) m: ((good[m] ?? 0) * 100 / total[m]!).round()};
}

const int examSpotCount = 15;
const int examLongTextCount = 2;
const int examDictationCount = 3;

/// Examen blanc : 15 phrases « 0 à 3 fautes », 2 textes longs, puis 3 dictées courtes.
List<SessionItem> buildExam({Random? rng}) {
  final r = rng ?? Random();
  final spots = List.generate(bankSpots.length, (i) => i)..shuffle(r);
  final longs = List.generate(bankLongTexts.length, (i) => bankLongTextStart + i)..shuffle(r);
  final dicts = List.generate(bankDictations.length, (i) => bankDictationStart + i)..shuffle(r);
  return [
    for (final i in spots.take(examSpotCount)) SessionItem(_bankKey(i), bankAll[i]),
    for (final i in longs.take(examLongTextCount)) SessionItem(_bankKey(i), bankAll[i]),
    for (final i in dicts.take(examDictationCount)) SessionItem(_bankKey(i), bankAll[i]),
  ];
}

/// Série de textes longs à corriger (format courriel, compte rendu, récit).
List<SessionItem> buildLongTexts({int count = 4, Random? rng}) {
  final r = rng ?? Random();
  final longs = List.generate(bankLongTexts.length, (i) => bankLongTextStart + i)..shuffle(r);
  return [for (final i in longs.take(count)) SessionItem(_bankKey(i), bankAll[i])];
}

/// Dictées longues : trois textes au hasard.
List<SessionItem> buildLongDictations({int count = 3, Random? rng}) {
  final r = rng ?? Random();
  final all = List.generate(bankLongDictations.length, (i) => bankLongDictationStart + i)..shuffle(r);
  return [for (final i in all.take(count)) SessionItem(_bankKey(i), bankAll[i])];
}

/// Score indicatif sur 1000.
int examScore(int good, int total) => total == 0 ? 0 : (good * 1000 / total).round();

/// Niveau indicatif selon le score (barème inspiré des certifications d'orthographe, non officiel).
String examLevel(int score) {
  if (score >= 900) return 'Expert';
  if (score >= 700) return 'Affaires';
  if (score >= 500) return 'Professionnel';
  if (score >= 300) return 'Technique';
  return 'À consolider';
}

/// Défi du jour (≈ 6 min) : 1 dictée, 3 repérages de fautes, 1 texte long, 1 copie. Change chaque jour.
List<SessionItem> buildDailyChallenge(DateTime day) {
  final n = DateTime(day.year, day.month, day.day).difference(DateTime(2024)).inDays;
  final dict = bankDictationStart + n % bankDictations.length;
  final copy = bankCopyStart + n % bankCopies.length;
  final long = bankLongTextStart + n % bankLongTexts.length;
  final spots = <int>{};
  var step = 0;
  while (spots.length < 3) {
    spots.add((n * 3 + step * 7) % bankSpots.length);
    step++;
  }
  return [
    SessionItem(_bankKey(dict), bankAll[dict]),
    for (final i in spots) SessionItem(_bankKey(i), bankAll[i]),
    SessionItem(_bankKey(long), bankAll[long]),
    SessionItem(_bankKey(copy), bankAll[copy]),
  ];
}

