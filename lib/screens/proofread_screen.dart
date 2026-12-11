import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/proofreading.dart';

/// Relecture guidée : une passe par type de faute. À chaque passe, les mots
/// à vérifier sont surlignés et le texte reste modifiable.
class ProofreadScreen extends StatefulWidget {
  const ProofreadScreen({super.key, required this.text, this.trapLessons = const []});
  final String text;

  /// Leçons de « Mes pièges », de la plus fréquente à la moins fréquente.
  final List<String> trapLessons;

  @override
  State<ProofreadScreen> createState() => _ProofreadScreenState();
}

class _ProofreadScreenState extends State<ProofreadScreen> {
  late final List<ProofPass> _passes = orderedPasses(widget.trapLessons);
  late final _HighlightController _controller = _HighlightController(text: widget.text);
  int _step = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _controller.pass = _passes.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() {
      if (step >= _passes.length) {
        _done = true;
        return;
      }
      _step = step;
      _controller.pass = _passes[step];
    });
  }

  bool _isTrap(ProofPass p) => p.lessons.any(widget.trapLessons.contains);

  @override
  Widget build(BuildContext context) {
    // Retour arrière : on rend toujours le texte, corrigé ou non, à l'assistant.
    return PopScope<String>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_controller.text);
      },
      child: _done ? _buildDone(context) : _buildPass(context),
    );
  }

  Widget _buildDone(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Relecture terminée')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Icon(Icons.verified, size: 64, color: Color(0xFF2E9E5B)),
        const SizedBox(height: 12),
        Text('${_passes.length} passes de relecture effectuées.', textAlign: TextAlign.center, style: t.titleLarge),
        const SizedBox(height: 8),
        const Text(
          'Relancez l\'analyse pour vérifier vos corrections. Un texte important ? Laissez-le reposer quelques minutes, puis relisez-le une dernière fois.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          icon: const Icon(Icons.search),
          label: const Text('Revenir à l\'analyse'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: () => Clipboard.setData(ClipboardData(text: _controller.text)),
          icon: const Icon(Icons.copy),
          label: const Text('Copier le texte'),
        ),
      ]),
    );
  }

  Widget _buildPass(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final pass = _passes[_step];
    final count = pass.highlights(_controller.text).length;
    final last = _step + 1 >= _passes.length;
    return Scaffold(
      appBar: AppBar(
        title: Text('Passe ${_step + 1} / ${_passes.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(value: (_step + 1) / _passes.length),
        ),
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Row(children: [
                Expanded(child: Text(pass.title, style: t.titleLarge)),
                if (_isTrap(pass))
                  Chip(
                    avatar: const Icon(Icons.priority_high, size: 18),
                    label: const Text('Votre piège'),
                    backgroundColor: scheme.errorContainer,
                    visualDensity: VisualDensity.compact,
                  ),
              ]),
              const SizedBox(height: 8),
              Card(
                color: scheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.lightbulb_outline),
                    const SizedBox(width: 8),
                    Expanded(child: Text(pass.reflex)),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              if (pass.pattern != null)
                Text(
                  count == 0
                      ? 'Rien à surligner pour cette passe.'
                      : '$count passage(s) surligné(s) : vérifiez-les un par un.',
                  style: t.bodySmall,
                ),
              const SizedBox(height: 8),
              if (pass.id == 'rebours')
                for (final (i, s) in sentencesOf(_controller.text).reversed.indexed)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(radius: 12, child: Text('${i + 1}', style: t.labelSmall)),
                    title: Text(s),
                  ),
              if (pass.id == 'rebours') const SizedBox(height: 8),
              TextField(
                controller: _controller,
                minLines: 6,
                maxLines: null,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 17, height: 1.5),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  helperText: 'Corrigez directement dans le texte.',
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(children: [
              if (_step > 0)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                    onPressed: () => _go(_step - 1),
                    child: const Text('Précédente'),
                  ),
                ),
              if (_step > 0) const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  onPressed: () => _go(_step + 1),
                  child: Text(last ? 'Terminer' : 'Passe suivante'),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Champ de texte qui surligne les passages visés par la passe en cours.
class _HighlightController extends TextEditingController {
  _HighlightController({super.text});

  ProofPass? _pass;
  set pass(ProofPass p) {
    _pass = p;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final pass = _pass;
    final composing = withComposing && value.isComposingRangeValid;
    if (pass == null || composing) {
      return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
    }
    final ranges = pass.highlights(text);
    if (ranges.isEmpty) return TextSpan(style: style, text: text);
    final scheme = Theme.of(context).colorScheme;
    final mark = (style ?? const TextStyle()).copyWith(
      backgroundColor: scheme.tertiaryContainer,
      color: scheme.onTertiaryContainer,
      fontWeight: FontWeight.w600,
    );
    final children = <TextSpan>[];
    var pos = 0;
    for (final (start, end) in ranges) {
      if (start < pos) continue;
      if (start > pos) children.add(TextSpan(text: text.substring(pos, start)));
      children.add(TextSpan(text: text.substring(start, end), style: mark));
      pos = end;
    }
    if (pos < text.length) children.add(TextSpan(text: text.substring(pos)));
    return TextSpan(style: style, children: children);
  }
}
