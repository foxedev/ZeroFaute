import 'dart:math';

import 'package:flutter/material.dart';

import '../data/dictation_templates.dart';
import '../data/dictations.dart';
import '../main.dart';
import '../models/dictation.dart';
import '../services/dictation.dart';
import '../services/progress.dart';
import '../services/settings.dart';
import '../services/speech.dart';
import 'dictation_screen.dart';
import 'dictation_stats_screen.dart';

/// Accueil des dictées orales : niveau, dictée adaptée, réglages et historique.
class DictationHubScreen extends StatelessWidget {
  const DictationHubScreen({super.key, this.engine, this.wait});

  /// Synthèse vocale (remplaçable dans les tests).
  final SpeechEngine? engine;
  final Future<void> Function(Duration)? wait;

  void _open(BuildContext context, Dictation d, {bool targetTraps = false}) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => DictationScreen(dictation: d, engine: engine, wait: wait, targetTraps: targetTraps)),
      );

  @override
  Widget build(BuildContext context) {
    final store = ProgressScope.of(context);
    final settings = SettingsScope.of(context);
    final t = Theme.of(context).textTheme;
    final lvl = currentDictationLevel(store);
    final info = dictationLevel(lvl);
    final recent = store.dictationHistory.reversed.take(5).toList();
    final average = recent.isEmpty ? null : recent.map((a) => a.fautes).reduce((a, b) => a + b) / recent.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Dictées')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Niveau $lvl — ${info.name}', key: const Key('dictation-level'), style: t.headlineSmall),
                const SizedBox(height: 4),
                Text(info.description),
                const SizedBox(height: 10),
                Row(children: [
                  for (var i = 1; i <= dictationLevels.length; i++)
                    Expanded(
                      child: Container(
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i <= lvl
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: 10),
                Text(levelProgressMessage(store), style: t.bodyMedium),
                if (average != null) ...[
                  const SizedBox(height: 6),
                  Text('Moyenne sur vos ${recent.length} dernières dictées : ${average.toStringAsFixed(1).replaceAll('.', ',')} faute${average >= 2 ? 's' : ''}.',
                      style: t.bodySmall),
                ],
              ]),
            ),
          ),
          if (store.dictationHistory.isNotEmpty)
            Card(
              child: ListTile(
                key: const Key('dictation-stats'),
                leading: const Icon(Icons.insights),
                title: const Text('Mes progrès'),
                subtitle: const Text('Évolution de vos fautes, types de fautes, règles à retravailler.'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DictationStatsScreen())),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('dictation-adapted'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: () => _open(context, nextDictation(store)),
            icon: const Icon(Icons.hearing),
            label: const Text('Dictée adaptée à mon niveau'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            onPressed: store.trapScores.isEmpty ? null : () => _open(context, nextDictation(store, targetTraps: true), targetTraps: true),
            icon: const Icon(Icons.track_changes),
            label: Text(store.trapScores.isEmpty ? 'Dictée ciblée sur mes pièges (après quelques erreurs)' : 'Dictée ciblée sur mes pièges'),
          ),
          const SizedBox(height: 16),
          Text('Réglages de la dictée', style: t.titleMedium),
          const SizedBox(height: 6),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Temps pour écrire', style: t.bodyMedium),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                  child: SegmentedButton<DictationPace>(
                    segments: [
                      for (final p in DictationPace.values) ButtonSegment(value: p, label: Text(p.label)),
                    ],
                    selected: {settings.dictationPace},
                    onSelectionChanged: (s) => settings.setDictation(pace: s.first),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Dicter la ponctuation'),
                  subtitle: const Text('« virgule », « point »… comme à l\'examen. Sinon, la ponctuation ne compte pas.'),
                  value: settings.dictationPunctuation,
                  onChanged: (v) => settings.setDictation(punctuation: v),
                ),
                SwitchListTile(
                  title: const Text('Lire chaque groupe deux fois'),
                  value: settings.dictationRepeat,
                  onChanged: (v) => settings.setDictation(repeat: v),
                ),
              ]),
            ),
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Dernières dictées', style: t.titleMedium),
            const SizedBox(height: 6),
            Card(
              child: Column(children: [
                for (final a in recent)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      a.fautes == 0 ? Icons.emoji_events : (a.fautes <= passMarkFor(dictationById(a.id)?.level ?? 1) ? Icons.check_circle : Icons.history),
                    ),
                    title: Text(dictationById(a.id)?.title ?? a.id),
                    subtitle: Text(_frenchDay(a.day)),
                    trailing: Text(a.fautes == 0 ? '0 faute' : '${a.fautes} faute${a.fautes > 1 ? 's' : ''}'),
                  ),
              ]),
            ),
          ],
          const SizedBox(height: 16),
          Text('Toutes les dictées', style: t.titleMedium),
          const SizedBox(height: 4),
          Text('${allDictations.length} textes rédigés et $generatedDictationCount variantes générées à partir de '
              '${dictationTemplates.length} modèles : le sujet change (« la voisine », « les voisins »…), et avec lui tous les accords.',
              style: t.bodySmall),
          const SizedBox(height: 6),
          for (final level in dictationLevels)
            Card(
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                initiallyExpanded: level.number == lvl,
                title: Text('Niveau ${level.number} — ${level.name}'),
                subtitle: Text(_levelSummary(store, level.number)),
                children: [
                  for (final tpl in templatesOfLevel(level.number))
                    ListTile(
                      leading: const Icon(Icons.auto_awesome),
                      title: Text(tpl.title),
                      subtitle: Text('${tpl.variantCount} variantes · ${templateUses(store, tpl)} faite${templateUses(store, tpl) > 1 ? 's' : ''}'),
                      trailing: const Icon(Icons.shuffle),
                      onTap: () => _open(context, freshVariant(store, tpl, Random())),
                    ),
                  for (final d in dictationsOfLevel(level.number))
                    ListTile(
                      title: Text(d.title),
                      subtitle: Text('${d.wordCount} mots'),
                      trailing: _BestBadge(record: store.dictationRecords[d.id], passMark: passMarkFor(d.level)),
                      onTap: () => _open(context, d),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _levelSummary(ProgressStore s, int level) {
    final list = dictationsOfLevel(level);
    final done = list.where((d) => s.dictationRecords.containsKey(d.id)).length;
    final perfect = list.where((d) => s.dictationRecords[d.id]?.best == 0).length;
    final variants = templatesOfLevel(level).fold<int>(0, (a, t) => a + t.variantCount);
    return '${list.length} textes + $variants variantes · $done textes faits · $perfect sans faute';
  }

  static String _frenchDay(String day) {
    final d = DateTime.tryParse(day);
    if (d == null) return day;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}

class _BestBadge extends StatelessWidget {
  const _BestBadge({required this.record, required this.passMark});
  final DictationRecord? record;
  final int passMark;

  @override
  Widget build(BuildContext context) {
    final r = record;
    if (r == null) return const Icon(Icons.chevron_right);
    final scheme = Theme.of(context).colorScheme;
    final label = r.best == 0 ? '0 faute' : 'record : ${r.best}';
    return Chip(
      visualDensity: VisualDensity.compact,
      backgroundColor: r.best == 0 ? scheme.primaryContainer : (r.best <= passMark ? scheme.secondaryContainer : null),
      label: Text(label),
    );
  }
}
