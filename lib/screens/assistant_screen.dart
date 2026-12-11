import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../services/online_checker.dart';
import '../services/text_checker.dart';
import '../services/traps.dart';
import 'proofread_screen.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key, this.initialText});
  final String? initialText;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  late final _controller = TextEditingController(text: widget.initialText);
  List<TextIssue> _issues = [];
  TextStats? _stats;
  bool _analysed = false;
  bool _loading = false;

  /// null = analyse en ligne réussie (ou désactivée) ; sinon, raison de l'échec.
  String? _onlineError;
  bool _usedOnline = false;
  int _request = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _analyse() async {
    final settings = SettingsScope.of(context);
    final text = _controller.text;
    final offline = checkText(text);
    final request = ++_request;
    setState(() {
      _issues = offline;
      _stats = computeStats(text);
      _analysed = true;
      _onlineError = null;
      _usedOnline = false;
      _loading = settings.onlineCheck && text.trim().isNotEmpty;
    });
    if (!_loading) return;
    try {
      final online = await settings.checker.check(text);
      if (!mounted || request != _request) return;
      setState(() {
        _issues = mergeIssues(online, offline);
        _usedOnline = true;
        _loading = false;
      });
    } on OnlineCheckException catch (e) {
      if (!mounted || request != _request) return;
      setState(() {
        _onlineError = e.message;
        _loading = false;
      });
    }
  }

  /// Applique une correction sans relancer l'analyse en ligne : les autres
  /// signalements sont décalés, ceux des règles intégrées recalculés.
  void _apply(TextIssue issue, String replacement) {
    final newText = _controller.text.replaceRange(issue.start, issue.end, replacement);
    final kept = shiftAfterApply(_issues.where((i) => i.online).toList(), issue, replacement);
    _controller.text = newText;
    setState(() {
      _issues = mergeIssues(kept, checkText(newText));
      _stats = computeStats(newText);
    });
  }

  void _applyAll() {
    _controller.text = applyAllCertain(_controller.text, _issues);
    _analyse();
  }

  Future<void> _proofread() async {
    final store = ProgressScope.of(context);
    final traps = [for (final t in myTraps(store)) t.lesson.id];
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ProofreadScreen(text: _controller.text, trapLessons: traps)),
    );
    if (result != null && mounted) {
      _controller.text = result;
      _analyse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    final stats = _stats;
    final scheme = Theme.of(context).colorScheme;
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
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Collez ou écrivez votre texte ici…',
              border: OutlineInputBorder(),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: settings.onlineCheck,
            onChanged: settings.setOnlineCheck,
            title: const Text('Analyse approfondie en ligne'),
            subtitle: const Text(
              'Grammaire, accords et conjugaison par LanguageTool. Votre texte est envoyé à ses serveurs : '
              'désactivez pour un texte confidentiel.',
            ),
          ),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _loading ? null : _analyse,
                icon: const Icon(Icons.search),
                label: const Text('Analyser'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Copier le texte',
              onPressed: () => Clipboard.setData(ClipboardData(text: _controller.text)),
              icon: const Icon(Icons.copy),
            ),
          ]),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _controller.text.trim().isEmpty ? null : _proofread,
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Relecture guidée, passe par passe'),
          ),
          if (_loading) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
            const SizedBox(height: 4),
            const Text('Analyse en ligne en cours…'),
          ],
          if (_analysed && stats != null) ...[
            const SizedBox(height: 12),
            Text(
              '${stats.words} mots · ${stats.sentences} phrases · plus longue : ${stats.longestSentence} mots · lecture ≈ ${stats.readingSeconds} s',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_onlineError != null)
              Card(
                color: scheme.tertiaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.cloud_off),
                  title: const Text('Analyse limitée aux règles intégrées'),
                  subtitle: Text(_onlineError!),
                  trailing: TextButton(onPressed: _analyse, child: const Text('Réessayer')),
                ),
              )
            else if (_usedOnline)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('✓ Analyse en ligne (LanguageTool) et règles intégrées',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.primary)),
              ),
            const SizedBox(height: 8),
            if (_issues.isEmpty && !_loading)
              const Card(
                child: ListTile(
                  leading: Icon(Icons.check_circle, color: Color(0xFF2E9E5B)),
                  title: Text('Aucun problème détecté'),
                  subtitle: Text('Aucun correcteur ne voit tout : faites aussi la relecture guidée pour viser le zéro faute.'),
                ),
              )
            else if (_issues.isNotEmpty) ...[
              Row(children: [
                Expanded(child: Text('${_issues.length} point(s) à vérifier', style: Theme.of(context).textTheme.titleMedium)),
                if (certainCount > 0 && !_loading)
                  TextButton(onPressed: _applyAll, child: const Text('Tout corriger (sûrs)')),
              ]),
              for (final i in _issues)
                _IssueTile(
                  key: ObjectKey(i),
                  issue: i,
                  onApply: _loading ? null : (replacement) => _apply(i, replacement),
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({super.key, required this.issue, required this.onApply});
  final TextIssue issue;
  final void Function(String replacement)? onApply;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Les espaces ne sont rendues visibles que pour les questions de typographie.
    final typo = issue.kind == IssueKind.typographie;
    String show(String s) =>
        s.isEmpty ? '(supprimer)' : (typo ? s.replaceAll(RegExp('[ \u00A0\u202F]'), '␣') : s);
    final changes = issue.original != issue.suggestion;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Chip(label: Text(issue.kind.label), visualDensity: VisualDensity.compact),
            Text(issue.online ? 'LanguageTool' : 'Règle intégrée', style: Theme.of(context).textTheme.labelSmall),
            if (!issue.certain) Text('à vérifier', style: TextStyle(color: scheme.tertiary, fontStyle: FontStyle.italic)),
          ]),
          if (changes)
            Text.rich(TextSpan(children: [
              TextSpan(text: show(issue.original), style: TextStyle(color: scheme.error, decoration: TextDecoration.lineThrough, fontSize: 16)),
              const TextSpan(text: '  →  '),
              TextSpan(text: show(issue.suggestion), style: const TextStyle(color: Color(0xFF2E9E5B), fontWeight: FontWeight.bold, fontSize: 16)),
            ]))
          else
            Text('« ${issue.original} »', style: TextStyle(color: scheme.error, fontSize: 16)),
          const SizedBox(height: 4),
          Text(issue.message),
          if (onApply != null && (changes || issue.alternatives.isNotEmpty))
            Wrap(spacing: 8, alignment: WrapAlignment.end, crossAxisAlignment: WrapCrossAlignment.center, children: [
              for (final alt in issue.alternatives)
                ActionChip(label: Text(show(alt)), tooltip: 'Remplacer par « $alt »', onPressed: () => onApply!(alt)),
              if (changes) TextButton(onPressed: () => onApply!(issue.suggestion), child: const Text('Corriger')),
            ]),
        ]),
      ),
    );
  }
}
