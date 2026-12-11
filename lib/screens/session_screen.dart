import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../main.dart';
import '../models/session_item.dart';
import '../services/coach.dart';
import '../services/items.dart';
import '../services/practice.dart';
import '../widgets/exercise_view.dart';
import 'launcher.dart';

export '../models/session_item.dart';

enum SessionMode { lesson, review, diagnostic, exam, challenge, traps, practice }

/// Déroule une série d'exercices puis affiche le bilan et les prochaines étapes.
/// Les exercices ratés sont rejoués une fois en fin de séance (« rattrapage »),
/// sauf pour le diagnostic et l'examen blanc, qui mesurent le niveau.
class SessionScreen extends StatefulWidget {
  const SessionScreen({
    super.key,
    required this.title,
    required this.items,
    this.lessonId,
    this.mode = SessionMode.lesson,
  });
  final String title;
  final List<SessionItem> items;
  final String? lessonId;
  final SessionMode mode;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late final List<SessionItem> _queue = List.of(widget.items);
  final List<SessionItem> _retry = [];
  final Map<String, bool> _firstTry = {};
  int _index = 0;
  bool _inRetry = false;
  bool _finished = false;
  int _xpGained = 0;

  bool get _allowRetry => widget.mode != SessionMode.diagnostic && widget.mode != SessionMode.exam;

  Future<void> _finish() async {
    final store = ProgressScope.of(context);
    final good = _firstTry.values.where((v) => v).length;
    final total = _firstTry.length;
    final xp = await store.finishSession(lessonId: widget.lessonId, total: total, good: good);
    switch (widget.mode) {
      case SessionMode.diagnostic:
        await store.completeDiagnostic(diagnosticScores(_firstTry));
      case SessionMode.exam:
        await store.completeExam(examScore(good, total));
      case SessionMode.challenge:
        await store.completeChallenge();
      case SessionMode.traps:
        await store.completeTraps();
      case SessionMode.lesson:
      case SessionMode.review:
      case SessionMode.practice:
        break;
    }
    if (mounted) {
      setState(() {
        _xpGained = xp;
        _finished = true;
      });
    }
  }

  void _onContinue(bool correct) {
    final store = ProgressScope.of(context);
    final item = _queue[_index];
    if (!_inRetry) {
      _firstTry[item.key] = correct;
      store.recordAnswer(item.key, correct, topic: item.topic ?? topicForKey(item.key));
      if (!correct && _allowRetry) _retry.add(item);
    } else if (correct) {
      store.recordAnswer(item.key, true, countStats: false);
    }
    if (_index + 1 >= _queue.length) {
      if (!_inRetry && _retry.isNotEmpty) {
        setState(() {
          _inRetry = true;
          _queue.addAll(_retry);
          _index++;
        });
      } else {
        _finish();
      }
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return _Result(
        mode: widget.mode,
        results: _firstTry,
        xp: _xpGained,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(value: _index / _queue.length),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_inRetry)
              Container(
                width: double.infinity,
                color: scheme.tertiaryContainer,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text('Rattrapage : on revoit les exercices ratés pour bien les fixer.',
                    style: TextStyle(color: scheme.onTertiaryContainer)),
              ),
            Expanded(
              child: ExerciseView(
                key: ValueKey(_index),
                exercise: _queue[_index].exercise,
                isLast: _index + 1 >= _queue.length && (_inRetry || _retry.isEmpty),
                retryOnWrong: _allowRetry && !_inRetry,
                onContinue: _onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.mode, required this.results, required this.xp});
  final SessionMode mode;
  final Map<String, bool> results;
  final int xp;

  @override
  Widget build(BuildContext context) {
    final store = ProgressScope.of(context);
    final t = Theme.of(context).textTheme;
    final total = results.length;
    final good = results.values.where((v) => v).length;
    final missed = total - good;
    final percent = total == 0 ? 0 : (good * 100 / total).round();
    final recs = recommend(store).take(3).toList();

    final headline = <Widget>[];
    if (mode == SessionMode.exam) {
      final score = examScore(good, total);
      headline.addAll([
        Text('$score / 1000', style: t.displayMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text('Niveau indicatif : ${examLevel(score)}', style: t.titleLarge),
        const SizedBox(height: 4),
        Text('Barème inspiré des certifications d\'orthographe, à titre indicatif : ce n\'est pas un résultat officiel.',
            textAlign: TextAlign.center, style: t.bodySmall),
        const SizedBox(height: 4),
        Text('$good bonnes réponses sur $total', style: t.titleMedium),
      ]);
    } else if (mode == SessionMode.diagnostic) {
      final scores = diagnosticScores(results).entries.toList()..sort((a, b) => a.value.compareTo(b.value));
      headline.addAll([
        Text('Votre profil', style: t.headlineMedium),
        const SizedBox(height: 8),
        for (final e in scores)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              SizedBox(width: 190, child: Text(_moduleTitle(e.key), overflow: TextOverflow.ellipsis)),
              Expanded(child: LinearProgressIndicator(value: e.value / 100, minHeight: 8, borderRadius: BorderRadius.circular(6))),
              SizedBox(width: 48, child: Text('${e.value} %', textAlign: TextAlign.right)),
            ]),
          ),
      ]);
    } else {
      final verdict = percent == 100
          ? 'Sans faute ! Vous êtes en feu 🔥'
          : percent >= 80
              ? 'Excellent travail 👏'
              : percent >= 50
                  ? 'Bien, mais refaites la leçon pour fixer les règles.'
                  : 'Relisez la fiche de cours puis réessayez : c\'est comme ça qu\'on progresse.';
      headline.addAll([
        Text('$percent %', style: t.displayLarge?.copyWith(fontWeight: FontWeight.bold)),
        Text('$good bonnes réponses sur $total (du premier coup)', style: t.titleMedium),
        const SizedBox(height: 8),
        Text(verdict, textAlign: TextAlign.center, style: t.titleMedium),
      ]);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Bilan'), automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Column(children: headline),
            const SizedBox(height: 16),
            Wrap(spacing: 10, runSpacing: 8, alignment: WrapAlignment.center, children: [
              Chip(avatar: const Icon(Icons.bolt), label: Text('+$xp XP')),
              Chip(avatar: const Icon(Icons.local_fire_department), label: Text('Série : ${store.streak} jour(s)')),
              Chip(avatar: const Icon(Icons.military_tech), label: Text(store.level.title)),
            ]),
            if (missed > 0 && mode != SessionMode.exam && mode != SessionMode.diagnostic) ...[
              const SizedBox(height: 12),
              Text('$missed erreur(s) ajoutée(s) à votre carnet : elles reviendront en révision espacée.', textAlign: TextAlign.center),
            ],
            if (recs.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Prochaines étapes', style: t.titleLarge),
              const SizedBox(height: 8),
              for (final r in recs)
                Card(
                  child: ListTile(
                    title: Text(r.title),
                    subtitle: Text(r.subtitle),
                    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.play_arrow),
                      Text('≈ ${r.minutes} min', style: t.labelSmall),
                    ]),
                    onTap: () => openRecommendation(context, r, replace: true),
                  ),
                ),
            ],
            const SizedBox(height: 16),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    );
  }

  static String _moduleTitle(String id) {
    for (final m in curriculum) {
      if (m.id == id) return '${m.emoji} ${m.title}';
    }
    return id;
  }
}
