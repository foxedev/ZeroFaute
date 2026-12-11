import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../services/traps.dart';
import 'assistant_screen.dart';
import 'launcher.dart';
import 'lesson_screen.dart';

/// « Mes pièges » : les règles ratées le plus souvent, avec la question à se poser.
class TrapsScreen extends StatelessWidget {
  const TrapsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ProgressScope.of(context);
    final traps = myTraps(store);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes pièges'),
        actions: [
          if (traps.isNotEmpty)
            IconButton(
              tooltip: 'Copier ma grille de relecture',
              icon: const Icon(Icons.copy_all),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: trapChecklist(traps)));
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Grille de relecture copiée.')));
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Les règles sur lesquelles vous vous trompez le plus souvent, avec la question à vous poser. '
            'Gardez cette liste sous les yeux quand vous relisez un texte : c\'est votre grille de relecture personnelle.',
          ),
          const SizedBox(height: 16),
          if (traps.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Pas encore de piège identifié. Faites le diagnostic ou quelques leçons : '
                  'les règles que vous ratez apparaîtront ici.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () => startTraps(context),
              icon: const Icon(Icons.fitness_center),
              label: const Text('S\'entraîner sur mes pièges (≈ 6 min)'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AssistantScreen())),
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Relire un texte avec ma grille'),
            ),
            const SizedBox(height: 16),
            for (final (i, trap) in traps.indexed)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: scheme.errorContainer,
                        child: Text('${i + 1}', style: TextStyle(color: scheme.onErrorContainer)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(trap.lesson.title, style: t.titleMedium)),
                    ]),
                    const SizedBox(height: 4),
                    Text(_level(trap.score), style: t.bodySmall),
                    const SizedBox(height: 8),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.lightbulb_outline, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(trap.reflex)),
                    ]),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.of(context)
                            .push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: trap.lesson))),
                        child: const Text('Revoir la leçon'),
                      ),
                    ),
                  ]),
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String _level(double score) {
    if (score >= 4) return 'Piège fréquent : erreurs répétées récemment.';
    if (score >= 2) return 'À surveiller : plusieurs erreurs récentes.';
    return 'Erreur récente : quelques bonnes réponses de plus et il disparaîtra.';
  }
}
