import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import 'lesson_screen.dart';

/// Toutes les fiches de règles du parcours, avec recherche.
class CheatsheetScreen extends StatefulWidget {
  const CheatsheetScreen({super.key});

  @override
  State<CheatsheetScreen> createState() => _CheatsheetScreenState();
}

class _CheatsheetScreenState extends State<CheatsheetScreen> {
  String _query = '';

  bool _matches(String text) => _fold(text).contains(_fold(_query));

  /// Recherche insensible à la casse et aux accents.
  static String _fold(String s) {
    const from = 'àâäéèêëîïôöùûüçœ';
    const to = 'aaaeeeeiioouuuco';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[];
    for (final m in curriculum) {
      for (final l in m.lessons) {
        for (final r in l.rules) {
          if (_query.isEmpty || _matches('${r.title} ${r.body} ${r.examples.join(' ')} ${r.tip ?? ''}')) {
            cards.add(Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('${m.emoji} ${m.title} › ${l.title}', style: Theme.of(context).textTheme.labelMedium),
            ));
            cards.add(RuleCardView(rule: r));
          }
        }
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Aide-mémoire')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Rechercher : « leur », « participe », « virgule »…', border: OutlineInputBorder()),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
        ),
        Expanded(
          child: cards.isEmpty
              ? const Center(child: Text('Aucune règle trouvée.'))
              : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: cards),
        ),
      ]),
    );
  }
}
