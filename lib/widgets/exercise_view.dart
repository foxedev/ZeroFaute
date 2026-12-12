import 'dart:math';

import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../services/proofreading.dart' show sentencesOf;
import '../services/rectifications.dart';
import '../services/speech.dart';

const _okColor = Color(0xFF2E9E5B);
const _koColor = Color(0xFFD64545);

/// Affiche un exercice, gère la saisie, la vérification et le retour pédagogique.
/// Appelle [onContinue] avec le résultat quand l'utilisateur passe à la suite.
class ExerciseView extends StatefulWidget {
  const ExerciseView({
    super.key,
    required this.exercise,
    required this.onContinue,
    this.isLast = false,
    this.retryOnWrong = false,
  });

  final Exercise exercise;
  final ValueChanged<bool> onContinue;
  final bool isLast;

  /// Vrai si une erreur sur le dernier exercice déclenche un rattrapage (le bouton reste « Continuer »).
  final bool retryOnWrong;

  @override
  State<ExerciseView> createState() => _ExerciseViewState();
}

class _ExerciseViewState extends State<ExerciseView> {
  final _rng = Random();
  final _text = TextEditingController();
  final _focus = FocusNode();

  bool _checked = false;

  /// Réponse acceptée grâce à une graphie rectifiée de 1990.
  bool _rectified = false;
  bool _correct = false;

  // qcm / gap
  late List<int> _optionOrder;
  int? _selected;

  // vrai / faux
  bool? _tfChoice;

  // ordre
  late List<String> _pool;
  final List<int> _chosen = [];

  // repérer les fautes
  final Set<int> _spotSel = {};

  // copie de mémoire
  bool _copyHidden = false;

  // associer
  late List<String> _lefts;
  late List<String> _rights;
  late List<int> _rightOrder;
  final Map<int, int> _pairs = {}; // index gauche → index droite (dans _rights)
  int? _pendingLeft;

  Exercise get ex => widget.exercise;

  @override
  void initState() {
    super.initState();
    _optionOrder = List.generate(ex.options.length, (i) => i)..shuffle(_rng);
    _pool = List.of(ex.options);
    if (ex.type == ExerciseType.order && _pool.length > 1) {
      var tries = 0;
      do {
        _pool.shuffle(_rng);
        tries++;
      } while (_pool.join(' ') == ex.options.join(' ') && tries < 10);
    }
    if (ex.type == ExerciseType.match) {
      _lefts = [for (final p in ex.answers) p.split('|').first];
      _rights = [for (final p in ex.answers) p.split('|').last];
      _rightOrder = List.generate(_rights.length, (i) => i)..shuffle(_rng);
    } else {
      _lefts = [];
      _rights = [];
      _rightOrder = [];
    }
    if (ex.type == ExerciseType.dictation) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _speak(false));
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    Speaker.instance.stop();
    super.dispose();
  }

  /// Phrases d'une dictée longue (une seule pour une dictée courte).
  late final List<String> _sentences =
      ex.type == ExerciseType.dictation ? sentencesOf(ex.answers.first) : const [];

  bool get _longDictation => _sentences.length > 1;

  /// Dictée longue : lecture lente activée.
  bool _slow = false;

  Future<void> _speak(bool slow, {String? text}) async {
    final ok = await Speaker.instance.speak(text ?? ex.answers.first, slow: slow);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Synthèse vocale indisponible sur cet appareil. Voici la phrase : touchez « Afficher le texte ».'),
      ));
    }
  }

  bool get _ready {
    switch (ex.type) {
      case ExerciseType.qcm:
      case ExerciseType.gap:
        return _selected != null;
      case ExerciseType.typed:
      case ExerciseType.dictation:
        return _text.text.trim().isNotEmpty;
      case ExerciseType.copy:
        return _copyHidden && _text.text.trim().isNotEmpty;
      case ExerciseType.spot:
        return true; // aucune sélection = « la phrase est correcte »
      case ExerciseType.findError:
        return _selected != null;
      case ExerciseType.order:
        return _chosen.length == _pool.length;
      case ExerciseType.trueFalse:
        return _tfChoice != null;
      case ExerciseType.match:
        return _pairs.length == _lefts.length;
    }
  }

  void _check() {
    bool ok;
    switch (ex.type) {
      case ExerciseType.qcm:
      case ExerciseType.gap:
        ok = _selected == ex.correctIndex;
      case ExerciseType.typed:
      case ExerciseType.dictation:
      case ExerciseType.copy:
        final match = ex.matchText(_text.text);
        ok = match != AnswerMatch.wrong;
        _rectified = match == AnswerMatch.rectified;
      case ExerciseType.spot:
        ok = _spotSel.length == ex.wrongIndexes.length && _spotSel.containsAll(ex.wrongIndexes);
      case ExerciseType.findError:
        ok = _selected == ex.correctIndex;
      case ExerciseType.order:
        ok = _chosen.map((i) => _pool[i]).join(' ') == ex.options.join(' ');
      case ExerciseType.trueFalse:
        ok = _tfChoice == ex.truth;
      case ExerciseType.match:
        ok = _pairs.entries.every((e) => e.key == e.value);
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _checked = true;
      _correct = ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TypeChip(ex.type),
                const SizedBox(height: 12),
                _body(context),
              ],
            ),
          ),
        ),
        _bottom(context),
      ],
    );
  }

  Widget _body(BuildContext context) {
    final t = Theme.of(context).textTheme;
    switch (ex.type) {
      case ExerciseType.qcm:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ex.prompt, style: t.titleLarge),
          const SizedBox(height: 16),
          ..._optionTiles(),
        ]);
      case ExerciseType.gap:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(_filledSentence(), style: t.headlineSmall),
          const SizedBox(height: 16),
          ..._optionTiles(),
        ]);
      case ExerciseType.typed:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ex.prompt, style: t.titleLarge),
          const SizedBox(height: 16),
          _answerField('Votre réponse'),
          const SizedBox(height: 4),
          Text('Pensez aux accents, à la majuscule et à la ponctuation demandées.', style: t.bodySmall),
        ]);
      case ExerciseType.dictation:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ex.prompt, style: t.titleLarge),
          const SizedBox(height: 12),
          if (_longDictation) ...[
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton.tonalIcon(
                onPressed: () => _speak(_slow),
                icon: const Icon(Icons.volume_up),
                label: const Text('Tout écouter'),
              ),
              for (var i = 0; i < _sentences.length; i++)
                ActionChip(
                  avatar: const Icon(Icons.play_arrow, size: 18),
                  label: Text('Phrase ${i + 1}'),
                  onPressed: () => _speak(_slow, text: _sentences[i]),
                ),
              FilterChip(
                label: const Text('Lentement'),
                selected: _slow,
                onSelected: (v) => setState(() => _slow = v),
              ),
            ]),
            const SizedBox(height: 4),
            Text('Écoutez une phrase, écrivez-la, puis passez à la suivante. Relisez tout avant de vérifier.', style: t.bodySmall),
          ] else
            Row(children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _speak(false),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Écouter'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _speak(true),
                  icon: const Icon(Icons.slow_motion_video),
                  label: const Text('Lentement'),
                ),
              ),
            ]),
          const SizedBox(height: 16),
          _answerField(_longDictation ? 'Écrivez le texte' : 'Écrivez la phrase', lines: _longDictation ? 7 : 3),
          if (!_checked)
            TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Texte de la dictée'),
                  content: Text(ex.answers.first),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
                ),
              ),
              child: const Text('Afficher le texte'),
            ),
        ]);
      case ExerciseType.spot:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ex.prompt, style: t.titleLarge),
          const SizedBox(height: 4),
          Text('Si la phrase est correcte, ne touchez rien et vérifiez.', style: t.bodySmall),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < ex.options.length; i++)
                FilterChip(
                  label: Text(ex.options[i], style: const TextStyle(fontSize: 18)),
                  selected: _spotSel.contains(i),
                  onSelected: _checked
                      ? null
                      : (v) => setState(() => v ? _spotSel.add(i) : _spotSel.remove(i)),
                  side: _checked && ex.wrongIndexes.contains(i)
                      ? const BorderSide(color: _okColor, width: 2)
                      : _checked && _spotSel.contains(i)
                          ? const BorderSide(color: _koColor, width: 2)
                          : null,
                ),
            ],
          ),
        ]);
      case ExerciseType.copy:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ex.prompt, style: t.titleLarge),
          const SizedBox(height: 16),
          if (!_copyHidden && !_checked) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(ex.answers.first, style: t.headlineSmall),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () => setState(() => _copyHidden = true),
              child: const Text('Je l\'ai mémorisée : masquer'),
            ),
          ] else
            _answerField('Réécrivez la phrase', lines: 3),
        ]);
      case ExerciseType.findError:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Touchez le mot qui contient une faute.', style: t.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < ex.options.length; i++)
                ChoiceChip(
                  label: Text(ex.options[i], style: const TextStyle(fontSize: 18)),
                  selected: _selected == i,
                  onSelected: _checked ? null : (_) => setState(() => _selected = i),
                  side: _checked && i == ex.correctIndex ? const BorderSide(color: _okColor, width: 2) : null,
                ),
            ],
          ),
        ]);
      case ExerciseType.order:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ex.prompt, style: t.titleLarge),
          const SizedBox(height: 16),
          Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final idx in _chosen)
                InputChip(
                  label: Text(_pool[idx], style: const TextStyle(fontSize: 17)),
                  onPressed: _checked ? null : () => setState(() => _chosen.remove(idx)),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < _pool.length; i++)
              ActionChip(
                label: Text(_pool[i], style: const TextStyle(fontSize: 17)),
                onPressed: _checked || _chosen.contains(i) ? null : () => setState(() => _chosen.add(i)),
              ),
          ]),
        ]);
      case ExerciseType.trueFalse:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(ex.prompt, style: t.titleLarge),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _tfButton(true, 'Vrai', Icons.check)),
            const SizedBox(width: 12),
            Expanded(child: _tfButton(false, 'Faux', Icons.close)),
          ]),
        ]);
      case ExerciseType.match:
        return _matchBody(context);
    }
  }

  String _filledSentence() {
    final s = ex.prompt;
    if (_selected == null) return s;
    return s.replaceFirst('___', '[ ${ex.options[_selected!]} ]');
  }

  List<Widget> _optionTiles() {
    return [
      for (final i in _optionOrder)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _OptionTile(
            label: ex.options[i],
            selected: _selected == i,
            state: !_checked
                ? _TileState.idle
                : i == ex.correctIndex
                    ? _TileState.correct
                    : _selected == i
                        ? _TileState.wrong
                        : _TileState.idle,
            onTap: _checked ? null : () => setState(() => _selected = i),
          ),
        ),
    ];
  }

  Widget _answerField(String label, {int lines = 1}) {
    return TextField(
      controller: _text,
      focusNode: _focus,
      enabled: !_checked,
      minLines: lines,
      maxLines: lines,
      autocorrect: false,
      enableSuggestions: false,
      textCapitalization: TextCapitalization.none,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      style: const TextStyle(fontSize: 18),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) {
        if (_ready && !_checked) _check();
      },
    );
  }

  Widget _tfButton(bool value, String label, IconData icon) {
    final selected = _tfChoice == value;
    var state = _TileState.idle;
    if (_checked) {
      if (value == ex.truth) {
        state = _TileState.correct;
      } else if (selected) {
        state = _TileState.wrong;
      }
    }
    return _OptionTile(
      label: label,
      icon: icon,
      selected: selected,
      state: state,
      center: true,
      onTap: _checked ? null : () => setState(() => _tfChoice = value),
    );
  }

  Widget _matchBody(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Color? tint(int leftIdx) {
      if (!_checked || !_pairs.containsKey(leftIdx)) return null;
      return _pairs[leftIdx] == leftIdx ? _okColor.withValues(alpha: 0.2) : _koColor.withValues(alpha: 0.2);
    }

    final usedRights = _pairs.values.toSet();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(ex.prompt, style: t.titleLarge),
      const SizedBox(height: 4),
      Text('Touchez un élément à gauche, puis son équivalent à droite. Touchez à nouveau pour défaire.', style: t.bodySmall),
      const SizedBox(height: 16),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(children: [
            for (var i = 0; i < _lefts.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _OptionTile(
                  label: _pairs.containsKey(i) ? '${_lefts[i]}\n→ ${_rights[_pairs[i]!]}' : _lefts[i],
                  selected: _pendingLeft == i || _pairs.containsKey(i),
                  state: _TileState.idle,
                  tint: tint(i),
                  onTap: _checked
                      ? null
                      : () => setState(() {
                            if (_pairs.containsKey(i)) {
                              _pairs.remove(i);
                              _pendingLeft = null;
                            } else {
                              _pendingLeft = _pendingLeft == i ? null : i;
                            }
                          }),
                ),
              ),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(children: [
            for (final r in _rightOrder)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _OptionTile(
                  label: _rights[r],
                  selected: false,
                  state: _TileState.idle,
                  tint: usedRights.contains(r) ? scheme.surfaceContainerHighest : null,
                  onTap: _checked || usedRights.contains(r) || _pendingLeft == null
                      ? null
                      : () => setState(() {
                            _pairs[_pendingLeft!] = r;
                            _pendingLeft = null;
                          }),
                ),
              ),
          ]),
        ),
      ]),
    ]);
  }

  Widget _bottom(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (!_checked) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(onPressed: _ready ? _check : null, child: const Text('Vérifier')),
          ),
        ),
      );
    }
    final color = _correct ? _okColor : _koColor;
    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.12),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Icon(_correct ? Icons.check_circle : Icons.cancel, color: color),
                const SizedBox(width: 8),
                Text(_correct ? 'Bravo !' : 'Pas tout à fait', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
              ]),
              if (_correct && _rectified) ...[
                const SizedBox(height: 6),
                Text('Graphie rectifiée (1990) acceptée. Orthographe traditionnelle :',
                    style: TextStyle(color: scheme.onSurfaceVariant)),
                Text(ex.correctAnswerText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              ],
              if (!_correct) ...[
                const SizedBox(height: 6),
                Text('Bonne réponse :', style: TextStyle(color: scheme.onSurfaceVariant)),
                if (ex.type == ExerciseType.dictation || ex.type == ExerciseType.copy) _dictationDiff() else Text(ex.correctAnswerText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              ],
              const SizedBox(height: 6),
              Text(ex.explanation),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: color),
                  onPressed: () => widget.onContinue(_correct),
                  child: Text(widget.isLast && (_correct || !widget.retryOnWrong) ? 'Terminer' : 'Continuer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Compare mot à mot la saisie et le texte attendu : un mot oublié ou
  /// ajouté ne décale pas la suite (alignement par plus longue sous-suite
  /// commune).
  Widget _dictationDiff() {
    final expected = normalizeAnswer(ex.answers.first).split(' ');
    final got = normalizeAnswer(_text.text).split(' ');
    final ok = alignedMatches(expected, got);
    final wrong = ok.where((x) => !x).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 4, children: [
        for (var i = 0; i < expected.length; i++)
          Text(
            expected[i],
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: ok[i] ? _okColor : _koColor),
          ),
      ]),
      if (wrong > 0 && expected.length > 12)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(wrong == 1 ? '1 mot à revoir (en rouge).' : '$wrong mots à revoir (en rouge).'),
        ),
    ]);
  }
}

/// Pour chaque mot attendu, vrai s'il se retrouve, dans l'ordre, dans la
/// saisie (graphies rectifiées admises). Plus longue sous-suite commune.
List<bool> alignedMatches(List<String> expected, List<String> got) {
  final n = expected.length;
  final m = got.length;
  final dp = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      dp[i][j] = tokenMatches(expected[i], got[j])
          ? dp[i + 1][j + 1] + 1
          : (dp[i + 1][j] >= dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1]);
    }
  }
  final ok = List.filled(n, false);
  var i = 0;
  var j = 0;
  while (i < n && j < m) {
    if (tokenMatches(expected[i], got[j]) && dp[i][j] == dp[i + 1][j + 1] + 1) {
      ok[i] = true;
      i++;
      j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return ok;
}

enum _TileState { idle, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.state,
    required this.onTap,
    this.icon,
    this.center = false,
    this.tint,
  });

  final String label;
  final bool selected;
  final _TileState state;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool center;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color border = selected ? scheme.primary : scheme.outlineVariant;
    Color? fill = tint ?? (selected ? scheme.primaryContainer.withValues(alpha: 0.5) : null);
    if (state == _TileState.correct) {
      border = _okColor;
      fill = _okColor.withValues(alpha: 0.15);
    } else if (state == _TileState.wrong) {
      border = _koColor;
      fill = _koColor.withValues(alpha: 0.15);
    }
    return Material(
      color: fill ?? Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border, width: selected || state != _TileState.idle ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
              Flexible(child: Text(label, style: const TextStyle(fontSize: 18))),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip(this.type);
  final ExerciseType type;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        label: Text(type.label),
        avatar: Icon(_iconFor(type), size: 18),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  static IconData _iconFor(ExerciseType t) => switch (t) {
        ExerciseType.qcm => Icons.checklist,
        ExerciseType.gap => Icons.edit_note,
        ExerciseType.typed => Icons.keyboard,
        ExerciseType.findError => Icons.search,
        ExerciseType.order => Icons.swap_horiz,
        ExerciseType.trueFalse => Icons.rule,
        ExerciseType.match => Icons.link,
        ExerciseType.dictation => Icons.hearing,
        ExerciseType.spot => Icons.zoom_in,
        ExerciseType.copy => Icons.draw,
      };
}
