import 'package:flutter_test/flutter_test.dart';
import 'package:zero_faute/data/bank.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/models/exercise.dart';
import 'package:zero_faute/services/practice.dart';

void main() {
  group('Exercise.spotMarked', () {
    test('lit les fautes et leurs corrections', () {
      final e = Exercise.spotMarked('Les enfants {son|sont} partis {a|à} midi.', 'x');
      expect(e.options, ['Les', 'enfants', 'son', 'partis', 'a', 'midi.']);
      expect(e.wrongIndexes, [2, 4]);
      expect(e.answers, ['son → sont', 'a → à']);
    });

    test('gère la ponctuation collée et une phrase correcte', () {
      final e = Exercise.spotMarked('Il pense {a|à} {sa|ça}.', 'x');
      expect(e.options.last, 'sa.');
      final ok = Exercise.spotMarked('Tout est correct.', 'x');
      expect(ok.wrongIndexes, isEmpty);
      expect(ok.correctAnswerText, contains('Aucune faute'));
    });
  });

  group('banque', () {
    test('chaque faute diffère de sa correction', () {
      for (final e in bankSpots) {
        for (final a in e.answers) {
          final parts = a.split(' → ');
          expect(parts[0], isNot(parts[1]), reason: e.prompt);
        }
      }
    });

    test('contient des phrases sans faute (pour ne pas sur-signaler) et des phrases à plusieurs fautes', () {
      expect(bankSpots.where((e) => e.wrongIndexes.isEmpty).length, greaterThanOrEqualTo(3));
      expect(bankSpots.where((e) => e.wrongIndexes.length >= 2).length, greaterThanOrEqualTo(5));
    });

    test('les clés de la banque sont indexées', () {
      expect(exerciseIndex.containsKey('bank#0'), isTrue);
      expect(exerciseIndex['bank#${bankAll.length - 1}'], isNotNull);
    });
  });

  group('diagnostic', () {
    test('2 questions par module de 1 à 10, déterministe', () {
      final a = buildDiagnostic();
      final b = buildDiagnostic();
      expect(a.map((i) => i.key), b.map((i) => i.key));
      expect(a.length, 20);
      final modules = a.map((i) => exerciseIndex[i.key]!.module.id).toSet();
      expect(modules.length, 10);
      expect(modules.contains('m11'), isFalse);
      expect(a.map((i) => i.key).toSet().length, a.length);
    });

    test('scores par module', () {
      final s = diagnosticScores({'m2l1#0': true, 'm2l1#1': false, 'm3l1#0': true});
      expect(s['m2'], 50);
      expect(s['m3'], 100);
    });
  });

  group('examen blanc', () {
    test('15 repérages, 2 textes longs et 3 dictées, sans doublon', () {
      final items = buildExam();
      expect(items.length, examSpotCount + examLongTextCount + examDictationCount);
      expect(items.take(examSpotCount + examLongTextCount).every((i) => i.exercise.type == ExerciseType.spot), isTrue);
      final longKeys = {for (var i = 0; i < bankLongTexts.length; i++) 'bank#${bankLongTextStart + i}'};
      expect(items.skip(examSpotCount).take(examLongTextCount).every((i) => longKeys.contains(i.key)), isTrue);
      expect(items.skip(examSpotCount + examLongTextCount).every((i) => i.exercise.type == ExerciseType.dictation),
          isTrue);
      expect(items.map((i) => i.key).toSet().length, items.length);
    });

    test('score et niveau', () {
      expect(examScore(18, 18), 1000);
      expect(examScore(9, 18), 500);
      expect(examScore(0, 0), 0);
      expect(examLevel(1000), 'Expert');
      expect(examLevel(750), 'Affaires');
      expect(examLevel(500), 'Professionnel');
      expect(examLevel(300), 'Technique');
      expect(examLevel(299), 'À consolider');
    });
  });

  group('défi du jour', () {
    test('6 exercices, stable dans la journée, différent le lendemain', () {
      final d = DateTime(2026, 5, 10);
      final a = buildDailyChallenge(d);
      expect(a.length, 6);
      expect(a.first.exercise.type, ExerciseType.dictation);
      expect(a[4].key, startsWith('bank#'));
      expect(int.parse(a[4].key.split('#').last), greaterThanOrEqualTo(bankLongTextStart));
      expect(a.last.exercise.type, ExerciseType.copy);
      expect(a.map((i) => i.key).toSet().length, 6);
      expect(buildDailyChallenge(DateTime(2026, 5, 10, 22)).map((i) => i.key), a.map((i) => i.key));
      expect(buildDailyChallenge(DateTime(2026, 5, 11)).map((i) => i.key), isNot(a.map((i) => i.key)));
    });
  });

  group('dictées longues', () {
    test('plusieurs phrases, réponse exacte, ajoutées en fin de banque', () {
      expect(bankLongDictations.length, greaterThanOrEqualTo(8));
      expect(bankLongDictationStart + bankLongDictations.length, bankAll.length);
      for (final e in bankLongDictations) {
        expect(e.type, ExerciseType.dictation);
        expect(RegExp(r'[.!?…]( |$)').allMatches(e.answers.first).length, greaterThanOrEqualTo(3), reason: e.answers.first);
        expect(e.checkText(e.answers.first), isTrue);
        expect(e.prompt, contains('phrase par phrase'));
      }
    });

    test('séance de trois dictées longues, sans doublon', () {
      final items = buildLongDictations();
      expect(items.length, 3);
      expect(items.map((i) => i.key).toSet().length, 3);
      for (final i in items) {
        expect(int.parse(i.key.split('#').last), greaterThanOrEqualTo(bankLongDictationStart));
        expect(exerciseIndex[i.key]?.exercise, same(i.exercise));
      }
    });
  });
}
