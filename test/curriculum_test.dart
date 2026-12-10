import 'package:flutter_test/flutter_test.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/models/exercise.dart';

void main() {
  test('le parcours est complet et les identifiants sont uniques', () {
    expect(curriculum.length, greaterThanOrEqualTo(11));
    final ids = allLessons.map((l) => l.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(totalExercises, greaterThan(280));
  });

  test('tous les types d\'exercices sont représentés', () {
    final types = exerciseIndex.values.map((r) => r.exercise.type).toSet();
    expect(types, ExerciseType.values.toSet());
  });

  group('cohérence de chaque exercice', () {
    for (final ref in exerciseIndex.values) {
      test(ref.key, () {
        final e = ref.exercise;
        expect(e.explanation.trim(), isNotEmpty, reason: 'explication manquante');
        expect(e.prompt.trim(), isNotEmpty);
        switch (e.type) {
          case ExerciseType.qcm:
          case ExerciseType.gap:
            expect(e.options.length, greaterThanOrEqualTo(2));
            expect(e.correctIndex, inInclusiveRange(0, e.options.length - 1));
            expect(e.options.toSet().length, e.options.length, reason: 'choix en double');
            if (e.type == ExerciseType.gap) expect(e.prompt, contains('___'));
          case ExerciseType.typed:
            expect(e.answers, isNotEmpty);
            expect(e.prompt, anyOf(contains('___'), contains('Ajoutez'), contains('Abrégez'), contains('Écrivez')));
          case ExerciseType.dictation:
            expect(e.answers.first.trim(), isNotEmpty);
          case ExerciseType.findError:
            expect(e.correctIndex, inInclusiveRange(0, e.options.length - 1));
            expect(e.answers.first, isNot(e.options[e.correctIndex]));
          case ExerciseType.order:
            expect(e.options.length, greaterThan(2));
          case ExerciseType.match:
            expect(e.answers.length, greaterThanOrEqualTo(3));
            final rights = e.answers.map((p) => p.split('|').last).toList();
            expect(rights.toSet().length, rights.length, reason: 'réponses de droite en double');
            expect(e.answers.every((p) => p.contains('|')), isTrue);
          case ExerciseType.trueFalse:
            expect(e.prompt, isNotEmpty);
          case ExerciseType.spot:
            expect(e.options.length, greaterThan(2));
            expect(e.wrongIndexes.length, lessThanOrEqualTo(3));
            expect(e.wrongIndexes.length, e.answers.length);
            for (final i in e.wrongIndexes) {
              expect(i, inInclusiveRange(0, e.options.length - 1));
            }
          case ExerciseType.copy:
            expect(e.answers.first.trim(), isNotEmpty);
        }
      });
    }
  });

  test('la saisie est comparée avec les accents mais tolère les espaces insécables', () {
    final e = Exercise.typed('Il ___ rendez-vous.', ['a'], 'x');
    expect(e.checkText(' a '), isTrue);
    final d = Exercise.dictation('Où est-il ?', 'x');
    expect(d.checkText('Où est-il ?'), isTrue);
    expect(d.checkText('Ou est-il ?'), isFalse);
    expect(Exercise.typed('x', ['été'], 'x').checkText('ete'), isFalse);
  });
}
