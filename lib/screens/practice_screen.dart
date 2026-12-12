import 'package:flutter/material.dart';

import '../services/generators.dart';
import 'launcher.dart';

/// Exercices à volonté : des phrases générées qui changent à chaque séance,
/// des textes longs à corriger et l'accès aux dictées orales.
class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Exercices à volonté')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Les phrases sont construites à chaque séance : impossible de retenir les réponses, '
            'il faut appliquer la règle. Idéal pour ancrer un automatisme.',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            onPressed: () => startGenerated(context),
            icon: const Icon(Icons.shuffle),
            label: const Text('Tout mélanger (10 exercices)'),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.article_outlined),
              title: const Text('Textes à corriger'),
              subtitle: const Text('Courriels, comptes rendus, récits : 0 à 3 fautes cachées dans un paragraphe.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => startLongTexts(context),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.hearing),
              title: const Text('Dictées orales'),
              subtitle: const Text('Écoutez, écrivez, puis chaque faute est expliquée. 26 textes sur 4 niveaux, adaptés à votre progression.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openDictations(context),
            ),
          ),
          const SizedBox(height: 8),
          Text('Par règle', style: t.titleMedium),
          const SizedBox(height: 8),
          for (final g in generators)
            Card(
              child: ListTile(
                title: Text(g.title),
                subtitle: Text(g.description),
                trailing: const Icon(Icons.play_arrow),
                onTap: () => startGenerated(context, only: g),
              ),
            ),
        ],
      ),
    );
  }
}
