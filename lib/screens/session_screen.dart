import 'package:flutter/material.dart';

import '../main.dart';
import '../models/exercise.dart';
import '../widgets/exercise_view.dart';

class SessionItem {
  const SessionItem(this.key, this.exercise);
  final String key;
  final Exercise exercise;
}

/// Déroule une série d'exercices (leçon ou révision) puis affiche le bilan.
class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key, required this.title, required this.items, this.lessonId});
  final String title;
  final List<SessionItem> items;
  final String? lessonId;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  int _index = 0;
  int _good = 0;
  bool _finished = false;
  int _xpGained = 0;
  final List<String> _missed = [];

  void _onContinue(bool correct) {
    final store = ProgressScope.of(context);
    final item = widget.items[_index];
    store.recordAnswer(item.key, correct);
    if (correct) {
      _good++;
    } else {
      _missed.add(item.key);
    }
    if (_index + 1 >= widget.items.length) {
      store
          .finishSession(lessonId: widget.lessonId, total: widget.items.length, good: _good)
          .then((xp) {
        if (mounted) {
          setState(() {
            _xpGained = xp;
            _finished = true;
          });
        }
      });
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _Result(total: widget.items.length, good: _good, xp: _xpGained, missed: _missed.length);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(value: _index / widget.items.length),
        ),
      ),
      body: SafeArea(
        child: ExerciseView(
          key: ValueKey(_index),
          exercise: widget.items[_index].exercise,
          isLast: _index + 1 >= widget.items.length,
          onContinue: _onContinue,
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.total, required this.good, required this.xp, required this.missed});
  final int total;
  final int good;
  final int xp;
  final int missed;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0 : (good * 100 / total).round();
    final store = ProgressScope.of(context);
    final String verdict;
    if (percent == 100) {
      verdict = 'Sans faute ! Vous êtes en feu 🔥';
    } else if (percent >= 80) {
      verdict = 'Excellent travail 👏';
    } else if (percent >= 50) {
      verdict = 'Bien, mais refaites la leçon pour fixer les règles.';
    } else {
      verdict = 'Relisez la fiche de cours puis réessayez : c\'est comme ça qu\'on progresse.';
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Bilan'), automaticallyImplyLeading: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$percent %', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('$good bonnes réponses sur $total', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Text(verdict, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 24),
              Wrap(spacing: 12, runSpacing: 8, alignment: WrapAlignment.center, children: [
                Chip(avatar: const Icon(Icons.bolt), label: Text('+$xp XP')),
                Chip(avatar: const Icon(Icons.local_fire_department), label: Text('Série : ${store.streak} jour(s)')),
                Chip(avatar: const Icon(Icons.military_tech), label: Text(store.level.title)),
              ]),
              if (missed > 0) ...[
                const SizedBox(height: 16),
                Text('$missed erreur(s) ajoutée(s) à votre carnet de révision.', textAlign: TextAlign.center),
              ],
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Retour au parcours'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
