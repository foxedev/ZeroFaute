import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/services/coach.dart';
import 'package:zero_faute/services/progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 6, 1, 10);

  test('un nouvel utilisateur commence par le diagnostic', () {
    final recs = recommend(ProgressStore(), now: now);
    expect(recs.first.kind, RecKind.diagnostic);
    expect(recs.map((r) => r.kind), contains(RecKind.challenge));
    expect(recs.map((r) => r.kind), contains(RecKind.nextLesson));
    expect(recs.firstWhere((r) => r.kind == RecKind.nextLesson).lesson!.id, allLessons.first.id);
  });

  test('les erreurs à réviser passent avant le reste', () {
    final s = ProgressStore()..diagnostic = {};
    s.recordAnswer('m2l1#0', false, now: now);
    final recs = recommend(s, now: now);
    expect(recs.first.kind, RecKind.review);
    expect(recs.first.subtitle, contains('1 exercice'));
  });

  test('le défi disparaît une fois fait aujourd\'hui', () {
    final s = ProgressStore()
      ..diagnostic = {}
      ..lastChallengeDay = dayKey(now);
    expect(recommend(s, now: now).map((r) => r.kind), isNot(contains(RecKind.challenge)));
    s.lastChallengeDay = dayKey(now.subtract(const Duration(days: 1)));
    expect(recommend(s, now: now).map((r) => r.kind), contains(RecKind.challenge));
  });

  test('un module faible au diagnostic devient prioritaire', () {
    final s = ProgressStore()..diagnostic = {'m3': 0, 'm2': 100};
    final recs = recommend(s, now: now);
    final prio = recs.firstWhere((r) => r.kind == RecKind.priorityLesson);
    expect(prio.lesson!.id, 'm3l1');
    expect(prio.title, contains('Priorité'));
  });

  test('une leçon sous 80 % est à refaire, une leçon validée non', () {
    final s = ProgressStore()
      ..diagnostic = {}
      ..lessonBest['m1l1'] = 60
      ..lessonBest['m1l2'] = 90;
    final recs = recommend(s, now: now);
    final weak = recs.where((r) => r.kind == RecKind.weakLesson).toList();
    expect(weak.single.lesson!.id, 'm1l1');
    expect(weak.single.subtitle, contains('60 %'));
    // La prochaine leçon proposée n'est ni la fragile ni une leçon validée.
    final next = recs.firstWhere((r) => r.kind == RecKind.nextLesson).lesson!.id;
    expect(next, isNot('m1l1'));
    expect(next, isNot('m1l2'));
  });

  test('l\'examen blanc est proposé après 12 leçons, puis chaque semaine', () {
    final s = ProgressStore()..diagnostic = {};
    for (final l in allLessons.take(11)) {
      s.lessonBest[l.id] = 90;
    }
    expect(recommend(s, now: now).map((r) => r.kind), isNot(contains(RecKind.exam)));
    s.lessonBest[allLessons[11].id] = 90;
    expect(recommend(s, now: now).map((r) => r.kind), contains(RecKind.exam));
    s.lastExamDay = dayKey(now.subtract(const Duration(days: 2)));
    expect(recommend(s, now: now).map((r) => r.kind), isNot(contains(RecKind.exam)));
    s.lastExamDay = dayKey(now.subtract(const Duration(days: 8)));
    expect(recommend(s, now: now).map((r) => r.kind), contains(RecKind.exam));
  });

  test('le plan du jour contient au plus 3 étapes et jamais l\'examen', () {
    final s = ProgressStore();
    for (final l in allLessons) {
      s.lessonBest[l.id] = 95;
    }
    final plan = dailyPlan(s, now: now);
    expect(plan.length, lessThanOrEqualTo(3));
    expect(plan.map((r) => r.kind), isNot(contains(RecKind.exam)));
  });

  test('persistance du diagnostic, de l\'examen et du défi', () async {
    SharedPreferences.setMockInitialValues({});
    final s = ProgressStore();
    await s.completeDiagnostic({'m1': 50, 'm2': 80});
    await s.completeExam(640, now: DateTime(2026, 6, 1));
    await s.completeExam(500, now: DateTime(2026, 6, 8));
    await s.completeChallenge(now: DateTime(2026, 6, 8));
    expect(s.examBest, 640, reason: 'on garde le meilleur score');

    final r = ProgressStore();
    await r.load();
    expect(r.diagnostic, {'m1': 50, 'm2': 80});
    expect(r.examBest, 640);
    expect(r.lastExamDay, '2026-06-08');
    expect(r.lastChallengeDay, '2026-06-08');

    await r.reset();
    expect(r.diagnostic, isNull);
    expect(r.examBest, isNull);
  });
}
