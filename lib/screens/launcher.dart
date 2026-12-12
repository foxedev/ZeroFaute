import 'package:flutter/material.dart';

import '../main.dart';
import '../services/coach.dart';
import '../services/dictation.dart';
import '../services/generators.dart';
import '../services/items.dart';
import '../services/practice.dart';
import '../services/traps.dart';
import 'dictation_hub_screen.dart';
import 'dictation_screen.dart';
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
      if (itemForKey(k) case final item?) item,
  ];
  if (items.isEmpty) return;
  _go(context, SessionScreen(title: 'Révision', items: items, mode: SessionMode.review), replace);
}

void startTraps(BuildContext context, {bool replace = false}) {
  final items = buildTrapsSession(ProgressScope.of(context));
  if (items.isEmpty) return;
  _go(context, SessionScreen(title: 'Mes pièges', items: items, mode: SessionMode.traps), replace);
}

/// Exercices générés : un seul générateur, ou tous mélangés si [only] est null.
void startGenerated(BuildContext context, {Generator? only, bool replace = false}) => _go(
      context,
      SessionScreen(
        title: only?.title ?? 'Exercices à volonté',
        items: buildGenerated(only: only),
        mode: SessionMode.practice,
      ),
      replace,
    );

void startLongTexts(BuildContext context, {bool replace = false}) => _go(
      context,
      SessionScreen(title: 'Textes à corriger', items: buildLongTexts(), mode: SessionMode.practice),
      replace,
    );

/// Accueil des dictées orales (niveau, réglages, historique).
void openDictations(BuildContext context, {bool replace = false}) => _go(context, const DictationHubScreen(), replace);

/// Dictée orale choisie selon le niveau de l'utilisateur.
void startAdaptedDictation(BuildContext context, {bool replace = false}) =>
    _go(context, DictationScreen(dictation: nextDictation(ProgressScope.of(context))), replace);

/// Ouvre l'écran correspondant à une recommandation.
void openRecommendation(BuildContext context, Recommendation r, {bool replace = false}) {
  switch (r.kind) {
    case RecKind.diagnostic:
      startDiagnostic(context, replace: replace);
    case RecKind.review:
      startReview(context, replace: replace);
    case RecKind.traps:
      startTraps(context, replace: replace);
    case RecKind.challenge:
      startChallenge(context, replace: replace);
    case RecKind.exam:
      startExam(context, replace: replace);
    case RecKind.dictation:
      startAdaptedDictation(context, replace: replace);
    case RecKind.priorityLesson:
    case RecKind.weakLesson:
    case RecKind.nextLesson:
      _go(context, LessonScreen(lesson: r.lesson!), replace);
  }
}
