import 'package:flutter/material.dart';

import 'assistant_screen.dart';
import 'cheatsheet_screen.dart';
import 'conjugator_screen.dart';
import 'launcher.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Outils de rédaction', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Pour écrire sans faute au quotidien, hors ligne.'),
        const SizedBox(height: 16),
        _ToolCard(
          icon: Icons.local_fire_department,
          title: 'Défi du jour',
          text: 'Une dictée, trois phrases à corriger et une copie. 5 minutes, un nouveau défi chaque jour.',
          onTap: () => startChallenge(context),
        ),
        _ToolCard(
          icon: Icons.workspace_premium,
          title: 'Examen blanc',
          text: '15 phrases avec 0 à 3 fautes à repérer, puis 3 dictées. Score indicatif sur 1000.',
          onTap: () => startExam(context),
        ),
        _ToolCard(
          icon: Icons.insights,
          title: 'Test de diagnostic',
          text: '20 questions pour identifier vos points faibles et orienter votre parcours.',
          onTap: () => startDiagnostic(context),
        ),
        _ToolCard(
          icon: Icons.spellcheck,
          title: 'Assistant de relecture',
          text: 'Collez votre texte : l\'assistant repère les fautes fréquentes (accents, homophones, typographie, pléonasmes) et explique chaque règle.',
          onTap: () => open(const AssistantScreen()),
        ),
        _ToolCard(
          icon: Icons.menu_book,
          title: 'Aide-mémoire',
          text: 'Toutes les règles du parcours, consultables et recherchables : homophones, accords, ponctuation…',
          onTap: () => open(const CheatsheetScreen()),
        ),
        _ToolCard(
          icon: Icons.table_chart,
          title: 'Conjugueur',
          text: 'Présent, imparfait, passé composé, futur, conditionnel, subjonctif et impératif.',
          onTap: () => open(const ConjugatorScreen()),
        ),
      ],
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.icon, required this.title, required this.text, required this.onTap});
  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 32),
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(text)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
