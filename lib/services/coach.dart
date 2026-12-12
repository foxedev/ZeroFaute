import '../data/curriculum.dart';
import '../models/dictation.dart';
import '../models/lesson.dart';
import 'dictation.dart' show suggestedDictationLevel;
import 'progress.dart';
import 'traps.dart';

enum RecKind { diagnostic, review, traps, challenge, dictation, priorityLesson, weakLesson, nextLesson, exam }

class Recommendation {
  const Recommendation({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.minutes,
    this.lesson,
  });
  final RecKind kind;
  final String title;
  final String subtitle;
  final int minutes;
  final Lesson? lesson;
}

/// Score de piège à partir duquel une séance ciblée est proposée.
const double trapAlertScore = 2;

/// Seuil sous lequel une leçon est à refaire.
const int masteryPercent = 80;

/// Propose les prochaines étapes, de la plus utile à la moins urgente.
List<Recommendation> recommend(ProgressStore s, {DateTime? now}) {
  final t = now ?? DateTime.now();
  final today = dayKey(t);
  final recs = <Recommendation>[];
  final used = <String>{};

  if (s.diagnostic == null) {
    recs.add(const Recommendation(
      kind: RecKind.diagnostic,
      title: 'Faire le test de diagnostic',
      subtitle: '20 questions pour savoir par où commencer et gagner du temps.',
      minutes: 8,
    ));
  }

  final due = s.dueKeys(now: t).length;
  if (due > 0) {
    recs.add(Recommendation(
      kind: RecKind.review,
      title: 'Réviser vos erreurs',
      subtitle: due == 1 ? '1 exercice à revoir maintenant.' : '$due exercices à revoir maintenant.',
      minutes: (due.clamp(1, 15) * 0.5).ceil() + 1,
    ));
  }

  // Pièges : une règle ratée au moins deux fois récemment.
  final traps = myTraps(s, max: 3);
  if (s.lastTrapsDay != today && traps.isNotEmpty && traps.first.score >= trapAlertScore) {
    recs.add(Recommendation(
      kind: RecKind.traps,
      title: 'Travailler mes pièges',
      subtitle: 'Vos points faibles : ${traps.map((t) => t.lesson.title).join(' · ')}.',
      minutes: 6,
    ));
  }

  if (s.lastChallengeDay != today) {
    recs.add(const Recommendation(
      kind: RecKind.challenge,
      title: 'Défi du jour',
      subtitle: 'Une dictée, trois phrases et un texte à corriger, une copie : 6 minutes.',
      minutes: 6,
    ));
  }

  // Dictée orale : tous les deux jours, au niveau de l'utilisateur. Elle est
  // placée juste après la première leçon prioritaire (voir plus bas).
  Recommendation? dictationRec;
  final lastDict = s.lastDictationDay == null ? null : DateTime.tryParse(s.lastDictationDay!);
  if (lastDict == null || DateTime.parse(today).difference(lastDict).inDays >= 2) {
    final lvl = s.dictationLevel ?? suggestedDictationLevel(s);
    dictationRec = Recommendation(
      kind: RecKind.dictation,
      title: 'Dictée orale',
      subtitle: 'Niveau $lvl — ${dictationLevel(lvl).name} : écoutez, écrivez, chaque faute est expliquée.',
      minutes: lvl >= 3 ? 10 : 7,
    );
  }

  Lesson? firstUndone(CourseModule m) {
    for (final l in m.lessons) {
      final best = s.lessonBest[l.id];
      if (best == null || best < masteryPercent) return l;
    }
    return null;
  }

  // Priorité : modules faibles révélés par le diagnostic.
  final diag = s.diagnostic;
  if (diag != null) {
    final weak = diag.entries.where((e) => e.value < 60).toList()..sort((a, b) => a.value.compareTo(b.value));
    for (final e in weak) {
      final m = curriculum.where((m) => m.id == e.key).firstOrNull;
      final l = m == null ? null : firstUndone(m);
      if (m != null && l != null && used.add(l.id)) {
        recs.add(Recommendation(
          kind: RecKind.priorityLesson,
          title: 'Priorité : ${l.title}',
          subtitle: '${m.title} — ${e.value} % au diagnostic.',
          minutes: 8,
          lesson: l,
        ));
        if (recs.where((r) => r.kind == RecKind.priorityLesson).length >= 2) break;
      }
    }
  }

  if (dictationRec != null) {
    final firstPriority = recs.indexWhere((r) => r.kind == RecKind.priorityLesson);
    recs.insert(firstPriority < 0 ? recs.length : firstPriority + 1, dictationRec);
  }

  // Leçons déjà faites mais fragiles.
  final fragile = allLessons.where((l) => s.lessonBest.containsKey(l.id) && s.lessonBest[l.id]! < masteryPercent).toList()
    ..sort((a, b) => s.lessonBest[a.id]!.compareTo(s.lessonBest[b.id]!));
  for (final l in fragile.take(1)) {
    if (used.add(l.id)) {
      recs.add(Recommendation(
        kind: RecKind.weakLesson,
        title: 'Refaire : ${l.title}',
        subtitle: 'Meilleur score ${s.lessonBest[l.id]} % : visez $masteryPercent % pour la valider.',
        minutes: 8,
        lesson: l,
      ));
    }
  }

  // Prochaine leçon non faite dans l'ordre du parcours.
  for (final l in allLessons) {
    if (!s.lessonBest.containsKey(l.id) && used.add(l.id)) {
      final m = moduleOf(l.id);
      recs.add(Recommendation(
        kind: RecKind.nextLesson,
        title: 'Continuer : ${l.title}',
        subtitle: m == null ? l.subtitle : '${m.emoji} ${m.title}',
        minutes: 8,
        lesson: l,
      ));
      break;
    }
  }

  // Examen blanc : à partir de 12 leçons faites, puis chaque semaine.
  final lastExam = s.lastExamDay == null ? null : DateTime.tryParse(s.lastExamDay!);
  final examDue = lastExam == null || t.difference(lastExam).inDays >= 7;
  if (s.lessonsDone >= 12 && examDue) {
    recs.add(Recommendation(
      kind: RecKind.exam,
      title: 'Passer l\'examen blanc',
      subtitle: s.examBest == null
          ? 'Mesurez votre niveau sur 1000.'
          : 'Votre meilleur score : ${s.examBest}/1000. Battez-le !',
      minutes: 20,
    ));
  }

  return recs;
}

CourseModule? moduleOf(String lessonId) {
  for (final m in curriculum) {
    if (m.lessons.any((l) => l.id == lessonId)) return m;
  }
  return null;
}

/// Plan du jour : les 3 étapes les plus utiles (hors examen blanc, trop long).
List<Recommendation> dailyPlan(ProgressStore s, {DateTime? now}) =>
    recommend(s, now: now).where((r) => r.kind != RecKind.exam).take(3).toList();
