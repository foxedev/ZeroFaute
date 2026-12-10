import '../models/exercise.dart';
import '../models/lesson.dart';
import 'm10_pieges.dart';
import 'm11_rediger.dart';
import 'm1_bases.dart';
import 'm2_homophones1.dart';
import 'm3_homophones2.dart';
import 'm4_groupe_nominal.dart';
import 'm5_sujet_verbe.dart';
import 'm6_conjugaison.dart';
import 'm7_participe.dart';
import 'm8_orthographe.dart';
import 'm9_ponctuation.dart';

/// Le parcours complet, dans l'ordre pédagogique.
final List<CourseModule> curriculum = [
  module1,
  module2,
  module3,
  module4,
  module5,
  module6,
  module7,
  module8,
  module9,
  module10,
  module11,
];

/// Identifiant stable d'un exercice : « idLeçon#index ».
String exerciseKey(String lessonId, int index) => '$lessonId#$index';

class ExerciseRef {
  const ExerciseRef(this.key, this.exercise, this.lesson, this.module);
  final String key;
  final Exercise exercise;
  final Lesson lesson;
  final CourseModule module;
}

/// Index de tous les exercices par clé (pour le carnet d'erreurs).
final Map<String, ExerciseRef> exerciseIndex = () {
  final map = <String, ExerciseRef>{};
  for (final m in curriculum) {
    for (final l in m.lessons) {
      for (var i = 0; i < l.exercises.length; i++) {
        final k = exerciseKey(l.id, i);
        map[k] = ExerciseRef(k, l.exercises[i], l, m);
      }
    }
  }
  return map;
}();

List<Lesson> get allLessons => [for (final m in curriculum) ...m.lessons];

int get totalExercises => exerciseIndex.length;
