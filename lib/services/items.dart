import 'dart:math';

import '../data/curriculum.dart';
import '../data/dictations.dart';
import '../models/dictation.dart';
import '../models/exercise.dart';
import '../models/lesson.dart';
import '../models/session_item.dart';
import 'dictation.dart';
import 'generators.dart';

/// Mot d'une dictée mal écrit, retrouvé à partir de sa clé « dict:id#position ».
({Dictation dictation, int index, String word})? _dictationWord(String key) {
  if (!key.startsWith('dict:')) return null;
  final hash = key.indexOf('#');
  if (hash < 0) return null;
  final d = dictationById(key.substring(5, hash));
  final i = int.tryParse(key.substring(hash + 1));
  if (d == null || i == null) return null;
  final tokens = tokenizeDictation(d.text);
  if (i < 0 || i >= tokens.length || tokens[i].isPunctuation) return null;
  return (dictation: d, index: i, word: tokens[i].text);
}

/// Révision d'un mot de dictée : on réécoute le groupe de mots qui le contient.
Exercise dictationReviewExercise(Dictation d, int index) {
  final segments = dictationSegments(d.text, maxWords: 8);
  final seg = segments.firstWhere((s) => s.firstToken <= index && index <= s.lastToken, orElse: () => segments.first);
  // On retire la ponctuation finale d'un groupe coupé (virgule, deux-points…).
  final fragment = seg.text.replaceFirst(RegExp(r'\s*[,;:«(]\s*$'), '');
  final word = tokenizeDictation(d.text)[index].text;
  final why = d.noteFor(word)?.why ?? 'Mot mal écrit dans la dictée « ${d.title} » : « $word ».';
  return Exercise.dictation(fragment, why);
}

/// Retrouve l'exercice correspondant à une clé du carnet d'erreurs.
/// Pour un exercice généré, une nouvelle phrase est construite sur la même règle.
SessionItem? itemForKey(String key, {Random? rng}) {
  final dw = _dictationWord(key);
  if (dw != null) return SessionItem(key, dictationReviewExercise(dw.dictation, dw.index), topic: topicForKey(key));
  final ref = exerciseIndex[key];
  if (ref != null) return SessionItem(key, ref.exercise, topic: topicForKey(key));
  final g = generatorForKey(key);
  if (g != null) return SessionItem(key, g.make(rng ?? Random()), topic: g.lessonId);
  return null;
}

/// Leçon dont relève une clé (null pour la banque d'entraînement).
String? topicForKey(String key) {
  final dw = _dictationWord(key);
  if (dw != null) return dw.dictation.noteFor(dw.word)?.lesson;
  final g = generatorForKey(key);
  if (g != null) return g.lessonId;
  final id = exerciseIndex[key]?.lesson.id;
  return id == 'bank' ? null : id;
}

/// Libellé affiché dans le carnet d'erreurs.
String? labelForKey(String key) {
  final dw = _dictationWord(key);
  if (dw != null) return 'Dictée « ${dw.dictation.title} » : ${dw.word}';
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
