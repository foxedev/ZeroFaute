import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../main.dart';
import '../services/coach.dart';
import '../services/practice.dart';
import 'lesson_screen.dart';
import 'session_screen.dart';

void _go(BuildContext context, Widget page, bool replace) {
  final route = MaterialPageRoute<void>(builder: (_) => page);
  if (replace) {
    Navigator.of(context).pushReplacement(route);
  } else {
    Navigator.of(context).push(route);
  }
}

void startDiagnostic(BuildContext context, {bool replace = false}) => _go(
      context,
      SessionScreen(title: 'Test de diagnostic', items: buildDiagnostic(), mode: SessionMode.diagnostic),
      replace,
    );

void startExam(BuildContext context, {bool replace = false}) => _go(
      context,
      SessionScreen(title: 'Examen blanc', items: buildExam(), mode: SessionMode.exam),
      replace,
    );

void startChallenge(BuildContext context, {bool replace = false}) => _go(
      context,
      SessionScreen(title: 'Défi du jour', items: buildDailyChallenge(DateTime.now()), mode: SessionMode.challenge),
      replace,
    );

void startReview(BuildContext context, {bool replace = false}) {
  final store = ProgressScope.of(context);
  final items = [
    for (final k in store.dueKeys().take(15))
      if (exerciseIndex[k] != null) SessionItem(k, exerciseIndex[k]!.exercise),
  ];
  if (items.isEmpty) return;
  _go(context, SessionScreen(title: 'Révision', items: items, mode: SessionMode.review), replace);
}

/// Ouvre l'écran correspondant à une recommandation.
void openRecommendation(BuildContext context, Recommendation r, {bool replace = false}) {
  switch (r.kind) {
    case RecKind.diagnostic:
      startDiagnostic(context, replace: replace);
    case RecKind.review:
      startReview(context, replace: replace);
    case RecKind.challenge:
      startChallenge(context, replace: replace);
    case RecKind.exam:
      startExam(context, replace: replace);
    case RecKind.priorityLesson:
    case RecKind.weakLesson:
    case RecKind.nextLesson:
      _go(context, LessonScreen(lesson: r.lesson!), replace);
  }
}
