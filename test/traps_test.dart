import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/data/reflexes.dart';
import 'package:zero_faute/services/coach.dart';
import 'package:zero_faute/services/generators.dart';
import 'package:zero_faute/services/items.dart';
import 'package:zero_faute/services/progress.dart';
import 'package:zero_faute/services/traps.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 6, 1, 10);

  test('chaque leçon a sa question-réflexe, et aucune en trop', () {
    final ids = allLessons.map((l) => l.id).toSet();
    expect(reflexes.keys.toSet(), ids);
    for (final r in reflexes.values) {
      expect(r.trim(), isNotEmpty);
    }
  });

  group('score des pièges', () {
    test('une erreur ajoute 1, une bonne réponse fait fondre le score', () {
      final s = ProgressStore();
      s.recordAnswer('m2l1#0', false, now: now);
      s.recordAnswer('m2l1#1', false, now: now);
      expect(s.trapScores['m2l1'], 2);
      s.recordAnswer('m2l1#2', true, now: now);
      expect(s.trapScores['m2l1'], closeTo(2 * ProgressStore.trapDecay, 1e-9));
      for (var i = 0; i < 20; i++) {
        s.recordAnswer('m2l1#3', true, now: now);
      }
      expect(s.trapScores.containsKey('m2l1'), isFalse, reason: 'piège surmonté');
    });

    test('la banque n\'est rattachée à aucune leçon ; un exercice généré l\'est via son sujet', () {
      final s = ProgressStore();
      s.recordAnswer('bank#0', false, now: now);
      expect(s.trapScores, isEmpty);
      s.recordAnswer('gen:sv#12', false, now: now);
      expect(s.trapScores, isEmpty);
      s.recordAnswer('gen:sv#12', false, now: now, topic: 'm5l1');
      expect(s.trapScores['m5l1'], 1);
    });

    test('le rattrapage ne compte pas deux fois', () {
      final s = ProgressStore();
      s.recordAnswer('m2l1#0', false, now: now);
      s.recordAnswer('m2l1#0', true, now: now, countStats: false);
      expect(s.trapScores['m2l1'], 1);
    });

    test('les pièges sont enregistrés et rechargés', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = ProgressStore(prefs);
      s.recordAnswer('m7l2#0', false, now: now);
      await s.completeTraps(now: now);
      final t = ProgressStore(prefs);
      await t.load();
      expect(t.trapScores['m7l2'], 1);
      expect(t.lastTrapsDay, dayKey(now));
      await t.reset();
      expect(t.trapScores, isEmpty);
      expect(t.lastTrapsDay, isNull);
    });
  });

  test('myTraps : du plus fréquent au moins fréquent, avec leçon et réflexe', () {
    final s = ProgressStore();
    s.trapScores.addAll({'m2l1': 1.5, 'm7l2': 4, 'm5l1': 2, 'inconnue': 9});
    final traps = myTraps(s);
    expect(traps.map((t) => t.lesson.id), ['m7l2', 'm5l1', 'm2l1']);
    expect(traps.first.reflex, reflexes['m7l2']);
    expect(trapChecklist(traps), contains('☐ ${traps.first.lesson.title}'));
  });

  test('séance ciblée : uniquement les leçons pièges, erreurs comprises, sans doublon', () {
    final s = ProgressStore();
    s.recordAnswer('m7l2#0', false, now: now);
    s.recordAnswer('m7l2#1', false, now: now);
    s.recordAnswer('m2l1#0', false, now: now);
    final items = buildTrapsSession(s, rng: Random(1));
    expect(items, isNotEmpty);
    expect(items.length, lessThanOrEqualTo(12));
    expect(items.map((i) => i.key).toSet().length, items.length);
    for (final i in items) {
      expect({'m7l2', 'm2l1'}, contains(i.topic ?? topicForKey(i.key)), reason: i.key);
    }
    expect(items.map((i) => i.key), contains('m7l2#0'));
    expect(items.any((i) => generatorForKey(i.key)?.lessonId == 'm7l2'), isTrue, reason: 'exercice généré inclus');
  });

  test('sans piège, pas de séance', () {
    expect(buildTrapsSession(ProgressStore()), isEmpty);
  });

  group('recommandations', () {
    test('« Mes pièges » proposé dès deux erreurs sur une même règle', () {
      final s = ProgressStore()..diagnostic = {};
      s.recordAnswer('m7l2#0', false, now: now);
      expect(recommend(s, now: now).map((r) => r.kind), isNot(contains(RecKind.traps)));
      s.recordAnswer('m7l2#1', false, now: now);
      final recs = recommend(s, now: now);
      expect(recs.map((r) => r.kind), contains(RecKind.traps));
      expect(recs.firstWhere((r) => r.kind == RecKind.traps).subtitle, contains('participe'));
    });

    test('plus proposé une fois la séance faite aujourd\'hui', () {
      final s = ProgressStore()
        ..diagnostic = {}
        ..lastTrapsDay = dayKey(now);
      s.trapScores['m7l2'] = 3;
      expect(recommend(s, now: now).map((r) => r.kind), isNot(contains(RecKind.traps)));
    });
  });
}
