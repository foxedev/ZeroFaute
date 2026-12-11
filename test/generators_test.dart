import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/models/exercise.dart';
import 'package:zero_faute/services/generators.dart';
import 'package:zero_faute/services/items.dart';

void main() {
  group('nombres en lettres', () {
    const cases = {
      21: 'vingt et un',
      71: 'soixante et onze',
      77: 'soixante-dix-sept',
      80: 'quatre-vingts',
      81: 'quatre-vingt-un',
      91: 'quatre-vingt-onze',
      100: 'cent',
      200: 'deux cents',
      203: 'deux cent trois',
      280: 'deux cent quatre-vingts',
      1000: 'mille',
      1100: 'mille cent',
      2000: 'deux mille',
      2300: 'deux mille trois cents',
      80000: 'quatre-vingt mille',
      200000: 'deux cent mille',
      999999: 'neuf cent quatre-vingt-dix-neuf mille neuf cent quatre-vingt-dix-neuf',
    };
    cases.forEach((n, words) => test('$n', () => expect(numberToFrench(n), words)));
  });

  test('accord des participes', () {
    expect(agree('pris', fem: false, plural: true), 'pris');
    expect(agree('pris', fem: true, plural: true), 'prises');
    expect(agree('écrit', fem: true, plural: false), 'écrite');
    expect(agree('né', fem: true, plural: true), 'nées');
    expect(agree('reçu', fem: false, plural: true), 'reçus');
  });

  test('chaque générateur est rattaché à une leçon existante', () {
    final ids = allLessons.map((l) => l.id).toSet();
    for (final g in generators) {
      expect(ids, contains(g.lessonId), reason: g.id);
    }
    expect(generators.map((g) => g.id).toSet().length, generators.length);
  });

  group('cohérence des exercices générés', () {
    for (final g in generators) {
      test(g.id, () {
        final r = Random(42);
        final seen = <String>{};
        for (var n = 0; n < 400; n++) {
          final e = g.make(r);
          seen.add('${e.prompt}|${e.options.join(' ')}');
          expect(e.explanation.trim(), isNotEmpty);
          expect('${e.prompt} ${e.options.join(' ')} ${e.answers.join(' ')}', isNot(contains('{o}')));
          expect(e.prompt, isNot(contains('[')));
          expect(e.prompt, isNot(contains('  ')));
          switch (e.type) {
            case ExerciseType.typed:
              expect(e.prompt, contains('___'));
              expect(e.answers, isNotEmpty);
              expect(e.answers.every((a) => a.trim().isNotEmpty), isTrue);
              expect(e.explanation, contains(e.answers.first));
            case ExerciseType.gap:
            case ExerciseType.qcm:
              expect(e.options.toSet().length, e.options.length, reason: e.prompt);
              expect(e.correctIndex, inInclusiveRange(0, e.options.length - 1));
              if (e.type == ExerciseType.gap) expect(e.prompt, contains('___'));
            case ExerciseType.spot:
              expect(e.wrongIndexes.length, lessThanOrEqualTo(3));
              expect(e.wrongIndexes.length, e.answers.length);
              expect(e.options.any((w) => w.contains('{') || w.contains('[')), isFalse);
            default:
              fail('type inattendu : ${e.type}');
          }
        }
        expect(seen.length, greaterThan(20), reason: 'les exercices doivent varier');
      });
    }
  });

  test('homophones : une fois corrigée, la phrase est le modèle d\'origine', () {
    final frames = homophoneFrames.map((f) => f.replaceAll(RegExp(r'[\[\]]'), '')).toSet();
    final g = generatorById('homophones')!;
    final r = Random(7);
    var withErrors = 0;
    for (var n = 0; n < 300; n++) {
      final e = g.make(r);
      final words = List.of(e.options);
      for (var k = 0; k < e.wrongIndexes.length; k++) {
        final parts = e.answers[k].split(' → ');
        final i = e.wrongIndexes[k];
        expect(words[i], contains(parts[0]));
        words[i] = words[i].replaceFirst(parts[0], parts[1]);
      }
      if (e.wrongIndexes.isNotEmpty) withErrors++;
      expect(frames, contains(words.join(' ')));
    }
    expect(withErrors, greaterThan(150));
  });

  test('nombres : la bonne réponse est bien celle du calcul', () {
    final g = generatorById('nombres')!;
    final r = Random(3);
    for (var n = 0; n < 200; n++) {
      final e = g.make(r);
      final digits = RegExp(r'« ([\d ]+) »').firstMatch(e.prompt)![1]!.replaceAll(' ', '');
      expect(e.options[e.correctIndex], numberToFrench(int.parse(digits)));
    }
  });

  test('clés des exercices générés', () {
    final r = Random(1);
    final key = generatedKey('sv', r);
    expect(key, startsWith('gen:sv#'));
    expect(generatorForKey(key)?.id, 'sv');
    expect(generatorForKey('m2l1#0'), isNull);
    final item = itemForKey(key)!;
    expect(item.topic, 'm5l1');
    expect(item.exercise.type, ExerciseType.typed);
    expect(labelForKey(key), contains('Accord sujet-verbe'));
    expect(topicForKey('m2l1#0'), 'm2l1');
    expect(topicForKey('bank#0'), isNull);
    expect(itemForKey('inconnu#3'), isNull);
  });

  test('série mélangée : 10 exercices, clés uniques, tous les générateurs', () {
    final items = buildGenerated(rng: Random(5));
    expect(items, hasLength(10));
    expect(items.map((i) => i.key).toSet().length, 10);
    expect(items.map((i) => generatorForKey(i.key)!.id).toSet().length, generators.length);
  });
}
