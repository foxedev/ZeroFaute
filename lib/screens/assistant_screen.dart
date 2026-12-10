import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/text_checker.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _controller = TextEditingController();
  List<TextIssue> _issues = [];
  TextStats? _stats;
  bool _analysed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _analyse() {
    final text = _controller.text;
    setState(() {
      _issues = checkText(text);
      _stats = computeStats(text);
      _analysed = true;
    });
  }

  void _apply(TextIssue issue) {
    _controller.text = applyIssue(_controller.text, issue);
    _analyse();
  }

  void _applyAll() {
    _controller.text = applyAllCertain(_controller.text, _issues);
    _analyse();
  }

  @override
  Widget build(BuildContext context) {
    final stats = _stats;
    final certainCount = _issues.where((i) => i.certain && i.original != i.suggestion).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Assistant de relecture')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _controller,
            minLines: 6,
            maxLines: 12,
            decoration: const InputDecoration(
              hintText: 'Collez ou écrivez votre texte ici…',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: FilledButton.icon(onPressed: _analyse, icon: const Icon(Icons.search), label: const Text('Analyser')),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Copier le texte',
              onPressed: () => Clipboard.setData(ClipboardData(text: _controller.text)),
              icon: const Icon(Icons.copy),
            ),
          ]),
          if (_analysed && stats != null) ...[
            const SizedBox(height: 12),
            Text(
              '${stats.words} mots · ${stats.sentences} phrases · plus longue : ${stats.longestSentence} mots · lecture ≈ ${stats.readingSeconds} s',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (_issues.isEmpty)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.check_circle, color: Color(0xFF2E9E5B)),
                  title: Text('Aucun problème détecté'),
                  subtitle: Text('Cet assistant repère les fautes fréquentes, pas toutes. Relisez avec la méthode en 6 passes (module « Rédiger sans faute »).'),
                ),
              )
            else ...[
              Row(children: [
                Expanded(child: Text('${_issues.length} point(s) à vérifier', style: Theme.of(context).textTheme.titleMedium)),
                if (certainCount > 0) TextButton(onPressed: _applyAll, child: const Text('Tout corriger (sûrs)')),
              ]),
              for (final i in _issues) _IssueTile(issue: i, onApply: i.original == i.suggestion ? null : () => _apply(i)),
            ],
          ],
        ],
      ),
    );
  }
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({required this.issue, required this.onApply});
  final TextIssue issue;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    String show(String s) => s.isEmpty ? '(supprimer)' : s.replaceAll(' ', '␣').replaceAll(' ', '␣');
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Chip(label: Text(issue.kind.label), visualDensity: VisualDensity.compact),
            const SizedBox(width: 8),
            if (!issue.certain) Text('à vérifier', style: TextStyle(color: scheme.tertiary, fontStyle: FontStyle.italic)),
          ]),
          if (issue.original != issue.suggestion)
            Text.rich(TextSpan(children: [
              TextSpan(text: show(issue.original), style: TextStyle(color: scheme.error, decoration: TextDecoration.lineThrough, fontSize: 16)),
              const TextSpan(text: '  →  '),
              TextSpan(text: show(issue.suggestion), style: const TextStyle(color: Color(0xFF2E9E5B), fontWeight: FontWeight.bold, fontSize: 16)),
            ])),
          const SizedBox(height: 4),
          Text(issue.message),
          if (onApply != null)
            Align(alignment: Alignment.centerRight, child: TextButton(onPressed: onApply, child: const Text('Corriger'))),
        ]),
      ),
    );
  }
}
