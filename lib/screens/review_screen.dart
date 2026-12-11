import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../main.dart';
import '../services/items.dart';
import 'launcher.dart';

/// Carnet d'erreurs : révision espacée (méthode de Leitner).
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ProgressScope.of(context);
    final due = store.dueKeys();
    final total = store.mistakes.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Carnet d\'erreurs', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text(
          'Chaque erreur revient à intervalles croissants (aujourd\'hui, 1 jour, 3 jours, 1 semaine, 2 semaines, 1 mois) '
          'jusqu\'à être maîtrisée. C\'est la méthode la plus efficace pour ne plus refaire la même faute.',
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Text('${due.length}', style: Theme.of(context).textTheme.displayMedium),
              Text(due.length > 1 ? 'exercices à réviser maintenant' : 'exercice à réviser maintenant'),
              const SizedBox(height: 4),
              Text('$total dans le carnet · ${store.mastered} maîtrisés', style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.replay),
                label: const Text('Lancer la révision'),
                onPressed: due.isEmpty ? null : () => startReview(context),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        if (total == 0)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Aucune erreur pour l\'instant. Faites une leçon : les exercices ratés apparaîtront ici.', textAlign: TextAlign.center),
          )
        else
          for (final e in store.mistakes.entries)
            if (labelForKey(e.key) != null)
              ListTile(
                title: Text(labelForKey(e.key)!),
                subtitle: Text('Boîte ${e.value.box + 1}/6'
                    '${exerciseIndex[e.key] == null ? '' : ' · ${exerciseIndex[e.key]!.exercise.type.label}'}'),
                trailing: Text(e.value.due.isAfter(DateTime.now()) ? 'plus tard' : 'à réviser'),
              ),
      ],
    );
  }
}
