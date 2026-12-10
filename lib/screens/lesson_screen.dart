import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../models/lesson.dart';
import 'session_screen.dart';

/// Fiche de cours d'une leçon, avant les exercices.
class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(lesson.title, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(lesson.subtitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final r in lesson.rules) RuleCardView(rule: r),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: scheme.primary),
            icon: const Icon(Icons.play_arrow),
            label: Text('S\'entraîner (${lesson.exercises.length} exercices)'),
            onPressed: () {
              final items = [
                for (var i = 0; i < lesson.exercises.length; i++) SessionItem(exerciseKey(lesson.id, i), lesson.exercises[i]),
              ];
              Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                builder: (_) => SessionScreen(title: lesson.title, items: items, lessonId: lesson.id),
              ));
            },
          ),
        ),
      ),
    );
  }
}

class RuleCardView extends StatelessWidget {
  const RuleCardView({super.key, required this.rule});
  final RuleCard rule;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rule.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(rule.body, style: const TextStyle(fontSize: 16, height: 1.4)),
            if (rule.examples.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final e in rule.examples)
                  Chip(label: Text(e), visualDensity: VisualDensity.compact, backgroundColor: scheme.secondaryContainer),
              ]),
            ],
            if (rule.tip != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(10)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('💡 '),
                  Expanded(child: Text(rule.tip!, style: TextStyle(color: scheme.onTertiaryContainer))),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
