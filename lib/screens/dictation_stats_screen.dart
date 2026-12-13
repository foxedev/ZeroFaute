import 'package:flutter/material.dart';

import '../data/dictations.dart';
import '../main.dart';
import '../services/dictation_stats.dart';
import '../services/items.dart';
import '../services/progress.dart';
import 'lesson_screen.dart';

String _fr(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

/// Mes progrès en dictée : évolution des fautes, types de fautes, règles à revoir.
class DictationStatsScreen extends StatelessWidget {
  const DictationStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = DictationStats(ProgressScope.of(context));
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Mes progrès en dictée')),
      body: stats.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Faites une première dictée : vos progrès apparaîtront ici.', textAlign: TextAlign.center),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(children: [
                  Expanded(child: _Tile(value: '${stats.total}', label: 'dictées faites')),
                  Expanded(child: _Tile(value: '${stats.perfectCount}', label: 'sans faute', key: const Key('stats-perfect'))),
                  Expanded(
                    child: _Tile(
                      value: _fr(stats.recentRate()!),
                      label: 'fautes / 100 mots, récemment',
                      key: const Key('stats-rate'),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                _TrendCard(stats: stats),
                const SizedBox(height: 16),
                Text('Fautes par dictée', style: t.titleMedium),
                const SizedBox(height: 4),
                Text('Vos ${stats.history.length > _BarChart.maxBars ? _BarChart.maxBars : stats.history.length} dernières dictées, '
                    'de la plus ancienne à la plus récente. Touchez une barre pour le détail.', style: t.bodySmall),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                    child: _BarChart(history: stats.history),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Par type de faute', style: t.titleMedium),
                const SizedBox(height: 4),
                _KindTable(stats: stats),
                const SizedBox(height: 16),
                if (stats.topLessons().isNotEmpty) ...[
                  Text('Règles à retravailler', style: t.titleMedium),
                  const SizedBox(height: 4),
                  Text('Les règles les plus ratées sur vos 20 dernières dictées.', style: t.bodySmall),
                  const SizedBox(height: 6),
                  Card(
                    child: Column(children: [
                      for (final e in stats.topLessons())
                        if (lessonById(e.key) case final lesson?)
                          ListTile(
                            title: Text(lesson.title),
                            subtitle: Text('${e.value} faute${e.value > 1 ? 's' : ''}'),
                            trailing: const Icon(Icons.school),
                            onTap: () => Navigator.of(context)
                                .push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: lesson))),
                          ),
                    ]),
                  ),
                ],
              ],
            ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(children: [
          Text(value, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: t.bodySmall),
        ]),
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.stats});
  final DictationStats stats;

  @override
  Widget build(BuildContext context) {
    final p = stats.trendPercent();
    final String text;
    IconData icon = Icons.insights;
    Color? color;
    if (p == null) {
      final left = 10 - stats.history.length;
      text = left > 0
          ? 'Encore $left dictée${left > 1 ? 's' : ''} pour mesurer votre évolution (5 dernières comparées aux 5 précédentes).'
          : 'Pas encore assez de fautes pour mesurer une évolution : continuez !';
    } else if (p <= -5) {
      text = 'En progrès : ${-p} % de fautes en moins sur vos 5 dernières dictées que sur les 5 précédentes.';
      icon = Icons.trending_down;
      color = Colors.green.shade700;
    } else if (p >= 5) {
      text = '$p % de fautes en plus sur vos 5 dernières dictées. Normal après un changement de niveau ; '
          'sinon, revoyez les règles ci-dessous.';
      icon = Icons.trending_up;
      color = Theme.of(context).colorScheme.error;
    } else {
      text = 'Stable sur vos 10 dernières dictées.';
      icon = Icons.trending_flat;
    }
    return Card(
      child: ListTile(
        key: const Key('stats-trend'),
        leading: Icon(icon, color: color),
        title: Text(text),
      ),
    );
  }
}

/// Barres verticales : une par dictée, hauteur = nombre de fautes.
class _BarChart extends StatelessWidget {
  const _BarChart({required this.history});
  final List<DictationAttempt> history;

  static const int maxBars = 30;
  static const double height = 140;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final bars = history.length > maxBars ? history.sublist(history.length - maxBars) : history;
    final top = bars.map((a) => a.fautes).fold<int>(1, (a, b) => a > b ? a : b);
    final axis = scheme.outlineVariant;
    return SizedBox(
      height: height + 24,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 24,
          height: height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [Text('$top', style: t.labelSmall), Text('0', style: t.labelSmall)],
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(children: [
            Container(
              height: height,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: axis),
                  top: BorderSide(color: axis.withValues(alpha: 0.4)),
                ),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (final a in bars)
                  Expanded(
                    child: Tooltip(
                      triggerMode: TooltipTriggerMode.tap,
                      message: '${dictationById(a.id)?.title ?? a.id} — ${_day(a.day)}\n'
                          '${a.fautes == 0 ? 'Zéro faute' : '${a.fautes} faute${a.fautes > 1 ? 's' : ''}'} '
                          'sur ${a.words} mots (niveau ${a.level})',
                      child: Container(
                        // Zone de toucher sur toute la hauteur, plus large que la barre.
                        color: Colors.transparent,
                        alignment: Alignment.bottomCenter,
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: a.fautes == 0
                            ? Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Icon(Icons.star, size: 12, color: scheme.primary),
                              )
                            : Container(
                                height: height * a.fautes / top,
                                constraints: const BoxConstraints(maxWidth: 14),
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                ),
                              ),
                      ),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 4),
            Row(children: [
              Text('plus ancienne', style: t.labelSmall),
              const Spacer(),
              Text('★ = zéro faute', style: t.labelSmall),
              const Spacer(),
              Text('plus récente', style: t.labelSmall),
            ]),
          ]),
        ),
      ]),
    );
  }

  static String _day(String day) {
    final d = DateTime.tryParse(day);
    return d == null ? day : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  }
}

class _KindTable extends StatelessWidget {
  const _KindTable({required this.stats});
  final DictationStats stats;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final trends = stats.kindTrends();
    if (trends.isEmpty) {
      final totals = stats.kindTotals().entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: totals.isEmpty
              ? const Text('Aucune faute à classer pour l\'instant.')
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final e in totals)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(children: [Expanded(child: Text(e.key.label)), Text('${e.value}')]),
                    ),
                  const SizedBox(height: 6),
                  Text('L\'évolution par type s\'affichera après 4 dictées.', style: t.bodySmall),
                ]),
        ),
      );
    }
    final good = Colors.green.shade700;
    final bad = Theme.of(context).colorScheme.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Row(children: [
            Expanded(child: Text('Fautes par dictée', style: t.labelMedium)),
            SizedBox(width: 64, child: Text('avant', textAlign: TextAlign.end, style: t.labelMedium)),
            SizedBox(width: 72, child: Text('maintenant', textAlign: TextAlign.end, style: t.labelMedium)),
            const SizedBox(width: 30),
          ]),
          const Divider(),
          for (final k in trends)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(child: Text(k.kind.label)),
                SizedBox(width: 64, child: Text(_fr(k.before), textAlign: TextAlign.end)),
                SizedBox(width: 72, child: Text(_fr(k.now), textAlign: TextAlign.end)),
                SizedBox(
                  width: 30,
                  child: k.change.abs() < 0.05
                      ? const Icon(Icons.remove, size: 18, semanticLabel: 'stable')
                      : k.change < 0
                          ? Icon(Icons.arrow_downward, size: 18, color: good, semanticLabel: 'en baisse')
                          : Icon(Icons.arrow_upward, size: 18, color: bad, semanticLabel: 'en hausse'),
                ),
              ]),
            ),
          const SizedBox(height: 4),
          Text('« Avant » : première moitié de vos 20 dernières dictées ; « maintenant » : seconde moitié.', style: t.bodySmall),
        ]),
      ),
    );
  }
}
