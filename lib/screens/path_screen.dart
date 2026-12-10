import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../main.dart';
import '../models/lesson.dart';
import '../services/coach.dart';
import 'launcher.dart';
import 'lesson_screen.dart';

class PathScreen extends StatelessWidget {
  const PathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ProgressScope.of(context);
    final done = store.lessonBest.length;
    final total = allLessons.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('De zéro à héros', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('$done / $total leçons terminées · $totalExercises exercices', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: total == 0 ? 0 : done / total, minHeight: 8, borderRadius: BorderRadius.circular(8)),
        const SizedBox(height: 16),
        const _PlanCard(),
        for (final m in curriculum) _ModuleCard(module: m),
      ],
    );
  }
}

class _ModuleCard extends StatelessWidget {
  const _ModuleCard({required this.module});
  final CourseModule module;

  @override
  Widget build(BuildContext context) {
    final store = ProgressScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(module.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(child: Text(module.title, style: Theme.of(context).textTheme.titleLarge)),
            ]),
            const SizedBox(height: 4),
            Text(module.goal, style: TextStyle(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            for (final l in module.lessons)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.title),
                subtitle: Text('${l.subtitle} · ${l.exercises.length} exercices'),
                leading: CircleAvatar(
                  backgroundColor: store.lessonBest.containsKey(l.id) ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                  child: Icon(store.lessonBest.containsKey(l.id) ? Icons.check : Icons.play_arrow),
                ),
                trailing: _Stars(store.starsFor(l.id)),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: l))),
              ),
          ],
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars(this.count);
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < 3; i++)
        Icon(i < count ? Icons.star : Icons.star_border, size: 18, color: i < count ? Colors.amber : Theme.of(context).disabledColor),
    ]);
  }
}

/// Plan du jour : les 3 prochaines étapes les plus utiles.
class _PlanCard extends StatelessWidget {
  const _PlanCard();

  @override
  Widget build(BuildContext context) {
    final store = ProgressScope.of(context);
    final plan = dailyPlan(store);
    final scheme = Theme.of(context).colorScheme;
    if (plan.isEmpty) return const SizedBox.shrink();
    final minutes = plan.fold<int>(0, (n, r) => n + r.minutes);
    return Card(
      color: scheme.primaryContainer,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.flag),
            const SizedBox(width: 8),
            Expanded(child: Text('Mon plan du jour', style: Theme.of(context).textTheme.titleLarge)),
            Text('≈ $minutes min'),
          ]),
          const SizedBox(height: 4),
          for (final r in plan)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(r.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openRecommendation(context, r),
            ),
        ]),
      ),
    );
  }
}
