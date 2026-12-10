import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_faute/services/progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('série de jours consécutifs', () {
    expect(nextStreak(lastDay: null, today: '2026-01-10', streak: 0), 1);
    expect(nextStreak(lastDay: '2026-01-10', today: '2026-01-10', streak: 4), 4);
    expect(nextStreak(lastDay: '2026-01-09', today: '2026-01-10', streak: 4), 5);
    expect(nextStreak(lastDay: '2026-01-05', today: '2026-01-10', streak: 4), 1);
    expect(nextStreak(lastDay: '2025-12-31', today: '2026-01-01', streak: 2), 3);
  });

  test('niveaux', () {
    expect(levelFor(0).title, 'Curieux');
    expect(levelFor(150).title, 'Apprenti');
    expect(levelFor(5000).title, 'Héros de la plume');
    expect(nextLevel(5000), isNull);
    expect(nextLevel(0)!.title, 'Apprenti');
  });

  test('révision espacée de Leitner', () {
    final s = ProgressStore();
    final t0 = DateTime(2026, 1, 1);
    s.recordAnswer('a#0', false, now: t0);
    expect(s.dueKeys(now: t0), ['a#0']);

    s.recordAnswer('a#0', true, now: t0); // boîte 1 → demain
    expect(s.dueKeys(now: t0), isEmpty);
    expect(s.dueKeys(now: t0.add(const Duration(days: 1))), ['a#0']);

    // Une erreur remet l'exercice à zéro.
    s.recordAnswer('a#0', false, now: t0.add(const Duration(days: 1)));
    expect(s.mistakes['a#0']!.box, 0);

    // Six réussites d'affilée (une par boîte) → maîtrisé.
    var t = t0.add(const Duration(days: 1));
    for (var i = 0; i < 6; i++) {
      s.recordAnswer('a#0', true, now: t);
      t = t.add(const Duration(days: 40));
    }
    expect(s.mistakes.containsKey('a#0'), isFalse);
    expect(s.mastered, 1);
  });

  test('une bonne réponse sans erreur préalable ne crée pas d\'entrée', () {
    final s = ProgressStore();
    s.recordAnswer('b#1', true);
    expect(s.mistakes, isEmpty);
    expect(s.correct, 1);
  });

  test('fin de session : XP, bonus sans faute, étoiles, persistance', () async {
    SharedPreferences.setMockInitialValues({});
    final s = ProgressStore();
    final gained = await s.finishSession(lessonId: 'l1', total: 10, good: 10, now: DateTime(2026, 3, 1));
    expect(gained, 120);
    expect(s.xp, 120);
    expect(s.starsFor('l1'), 3);
    expect(s.streak, 1);

    final again = await s.finishSession(lessonId: 'l1', total: 10, good: 5, now: DateTime(2026, 3, 2));
    expect(again, 50);
    expect(s.lessonBest['l1'], 100, reason: 'on garde le meilleur score');
    expect(s.streak, 2);

    final reloaded = ProgressStore();
    await reloaded.load();
    expect(reloaded.xp, 170);
    expect(reloaded.streak, 2);
  });
}
