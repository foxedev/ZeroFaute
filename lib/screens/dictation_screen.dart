import 'package:flutter/material.dart';

import '../main.dart';
import '../models/dictation.dart';
import '../services/dictation.dart';
import '../services/dictation_player.dart';
import '../services/items.dart';
import '../services/progress.dart';
import '../services/speech.dart';
import 'lesson_screen.dart';

/// Dictée orale : l'application lit le texte groupe par groupe, l'utilisateur
/// écrit directement dans le champ, puis tout est corrigé et expliqué.
class DictationScreen extends StatefulWidget {
  const DictationScreen({super.key, required this.dictation, this.engine, this.wait, this.targetTraps = false});

  final Dictation dictation;

  /// Synthèse vocale (remplaçable dans les tests).
  final SpeechEngine? engine;
  final Future<void> Function(Duration)? wait;

  /// Vrai si la dictée a été choisie pour travailler les pièges.
  final bool targetTraps;

  @override
  State<DictationScreen> createState() => _DictationScreenState();
}

class _DictationScreenState extends State<DictationScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  DictationPlayer? _player;
  DictationCorrection? _result;
  DictationOutcome? _outcome;
  bool _countPunctuation = true;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_player != null) return;
    final settings = SettingsScope.of(context);
    _countPunctuation = settings.dictationPunctuation;
    _player = DictationPlayer(
      text: widget.dictation.text,
      engine: widget.engine ?? Speaker.instance,
      pace: settings.dictationPace,
      punctuation: settings.dictationPunctuation,
      repeat: settings.dictationRepeat,
      wait: widget.wait,
    );
  }

  @override
  void dispose() {
    _player?.dispose();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start({required bool intro}) {
    _player!.start(intro: intro);
    _focus.requestFocus();
  }

  Future<void> _correct() async {
    if (_saving) return;
    final player = _player!;
    player.finish();
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    final store = ProgressScope.of(context);
    final result = correctDictation(widget.dictation, _text.text, countPunctuation: _countPunctuation);
    final outcome = await recordDictationResult(store, result);
    if (!mounted) return;
    setState(() {
      _result = result;
      _outcome = outcome;
      _saving = false;
    });
  }

  void _openNext({bool same = false}) {
    final store = ProgressScope.of(context);
    final next = same ? widget.dictation : nextDictation(store, targetTraps: widget.targetTraps);
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => DictationScreen(dictation: next, engine: widget.engine, wait: widget.wait, targetTraps: widget.targetTraps),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dictation;
    return Scaffold(
      appBar: AppBar(title: Text(d.title)),
      body: SafeArea(
        child: _result == null ? _buildDictation(context) : _CorrectionView(
          correction: _result!,
          outcome: _outcome!,
          countPunctuation: _countPunctuation,
          onNext: () => _openNext(),
          onRetry: () => _openNext(same: true),
          onListen: () => _player!.listenAgain(),
        ),
      ),
    );
  }

  Widget _buildDictation(BuildContext context) {
    final d = widget.dictation;
    final player = _player!;
    final t = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final phase = player.phase;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Chip(label: Text('Niveau ${d.level} · ${dictationLevel(d.level).name}')),
              Chip(label: Text('${d.wordCount} mots · ${player.segments.length} groupes')),
            ]),
            const SizedBox(height: 8),
            if (phase == DictationPhase.ready) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Comment ça se passe', style: t.titleMedium),
                    const SizedBox(height: 8),
                    const Text('1. Le texte est lu une première fois en entier : écoutez sans écrire.\n'
                        '2. Il est ensuite dicté groupe par groupe, avec la ponctuation. Écrivez dans le champ ci-dessous : '
                        'la pause s\'allonge tant que vous tapez.\n'
                        '3. Le texte est relu en entier, puis vous vous relisez avant de demander la correction.'),
                    const SizedBox(height: 8),
                    Text('Montez le son. Vous pouvez à tout moment mettre en pause, faire répéter un groupe ou revenir en arrière.',
                        style: t.bodySmall),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: () => _start(intro: true),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Commencer la dictée'),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => _start(intro: false),
                child: const Text('Commencer sans la première lecture'),
              ),
            ] else
              _PlayerPanel(player: player),
            if (player.unavailable)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('La lecture à voix haute ne fonctionne pas sur cet appareil. '
                      'Vérifiez le volume et qu\'une voix française est installée (réglages de synthèse vocale), puis touchez ▶.'),
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('dictation-field'),
              controller: _text,
              focusNode: _focus,
              minLines: 8,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              enableSuggestions: false,
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              style: t.titleMedium?.copyWith(height: 1.5),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Écrivez ici ce que vous entendez…',
                helperText: 'Correcteur du clavier désactivé : c\'est vous qui écrivez !',
              ),
              onChanged: (_) {
                player.noteTyping();
                setState(() {});
              },
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('dictation-correct'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: _text.text.trim().isEmpty || _saving ? null : _correct,
              icon: const Icon(Icons.fact_check),
              label: Text(phase == DictationPhase.review ? 'Corriger ma dictée' : 'Terminer et corriger'),
            ),
          ],
        );
      },
    );
  }
}

class _PlayerPanel extends StatelessWidget {
  const _PlayerPanel({required this.player});
  final DictationPlayer player;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final phase = player.phase;
    final status = switch (phase) {
      DictationPhase.intro => 'Première lecture : écoutez sans écrire.',
      DictationPhase.dictating => 'Groupe ${player.index + 1} sur ${player.segments.length}',
      DictationPhase.reread => 'Relecture du texte : vérifiez votre copie.',
      DictationPhase.review => 'Relisez-vous : accords, accents, ponctuation, puis corrigez.',
      DictationPhase.ready => '',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(player.speaking ? Icons.record_voice_over : (player.paused ? Icons.pause_circle : Icons.edit), size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(player.paused ? 'En pause — $status' : status, style: t.titleSmall)),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: player.progress, minHeight: 6, borderRadius: BorderRadius.circular(6)),
          const SizedBox(height: 8),
          if (phase == DictationPhase.review)
            Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton.icon(
                onPressed: () => player.listenAgain(),
                icon: const Icon(Icons.volume_up),
                label: const Text('Réécouter le texte'),
              ),
              OutlinedButton.icon(
                onPressed: player.previous,
                icon: const Icon(Icons.replay),
                label: const Text('Reprendre la dictée'),
              ),
            ])
          else
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              IconButton(
                tooltip: 'Groupe précédent',
                onPressed: phase == DictationPhase.dictating || phase == DictationPhase.reread ? player.previous : null,
                icon: const Icon(Icons.skip_previous),
              ),
              IconButton(
                tooltip: 'Répéter',
                onPressed: player.repeatSegment,
                icon: const Icon(Icons.replay),
              ),
              IconButton.filled(
                key: const Key('dictation-play'),
                tooltip: player.paused ? 'Reprendre' : 'Pause',
                iconSize: 32,
                onPressed: player.paused ? player.resume : player.pause,
                icon: Icon(player.paused ? Icons.play_arrow : Icons.pause),
              ),
              IconButton(
                tooltip: phase == DictationPhase.intro ? 'Passer la première lecture' : 'Groupe suivant',
                onPressed: player.next,
                icon: const Icon(Icons.skip_next),
              ),
              IconButton(
                tooltip: 'Arrêter la lecture',
                onPressed: player.finish,
                icon: const Icon(Icons.stop),
              ),
            ]),
        ]),
      ),
    );
  }
}

IconData _iconFor(DictationErrorKind k) => switch (k) {
      DictationErrorKind.punctuation => Icons.more_horiz,
      DictationErrorKind.capital => Icons.text_fields,
      DictationErrorKind.homophone => Icons.hearing,
      DictationErrorKind.accent => Icons.format_italic,
      DictationErrorKind.agreement => Icons.link,
      DictationErrorKind.verbEnding => Icons.bolt,
      DictationErrorKind.hyphen => Icons.horizontal_rule,
      DictationErrorKind.spelling => Icons.menu_book,
      DictationErrorKind.missing => Icons.add_circle_outline,
      DictationErrorKind.extra => Icons.remove_circle_outline,
    };

class _CorrectionView extends StatelessWidget {
  const _CorrectionView({
    required this.correction,
    required this.outcome,
    required this.countPunctuation,
    required this.onNext,
    required this.onRetry,
    required this.onListen,
  });

  final DictationCorrection correction;
  final DictationOutcome outcome;
  final bool countPunctuation;
  final VoidCallback onNext;
  final VoidCallback onRetry;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final c = correction;
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final fautes = c.fautes;
    final passMark = passMarkFor(c.dictation.level);
    final headline = fautes == 0
        ? 'Zéro faute !'
        : '$fautes faute${fautes > 1 ? 's' : ''} sur ${c.wordCount} mots';
    final verdict = fautes == 0
        ? 'Parfait : chaque mot, chaque accord, chaque signe est juste.'
        : outcome.passed
            ? 'Dictée réussie (au plus $passMark faute${passMark > 1 ? 's' : ''} à ce niveau). Visez maintenant le zéro faute.'
            : fautes >= struggleFautes
                ? 'Texte difficile pour l\'instant : revoyez les règles ci-dessous, elles reviendront dans vos révisions.'
                : 'Presque ! Lisez les explications, puis retentez la dictée.';
    final level = outcome.levelUp
        ? 'Bravo, vous passez au niveau ${outcome.levelAfter} — ${dictationLevel(outcome.levelAfter).name} !'
        : outcome.levelDown
            ? 'Retour au niveau ${outcome.levelAfter} — ${dictationLevel(outcome.levelAfter).name} pour consolider les bases.'
            : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: fautes == 0 ? scheme.primaryContainer : (outcome.passed ? scheme.secondaryContainer : scheme.surfaceContainerHighest),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(headline, key: const Key('dictation-score'), style: t.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(verdict),
              if (level != null) ...[
                const SizedBox(height: 8),
                Text(level, style: t.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ],
              const SizedBox(height: 8),
              Text(
                '+${outcome.xpGained} XP'
                '${outcome.newBest ? ' · nouveau record sur ce texte' : ''}'
                '${outcome.reviewAdded > 0 ? ' · ${outcome.reviewAdded} mot${outcome.reviewAdded > 1 ? 's' : ''} ajouté${outcome.reviewAdded > 1 ? 's' : ''} à vos révisions' : ''}',
                style: t.bodySmall,
              ),
              if (c.rectified > 0) ...[
                const SizedBox(height: 4),
                Text('${c.rectified} graphie${c.rectified > 1 ? 's' : ''} rectifiée${c.rectified > 1 ? 's' : ''} (1990) acceptée${c.rectified > 1 ? 's' : ''}.',
                    style: t.bodySmall),
              ],
            ]),
          ),
        ),
        if (c.byKind.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final e in c.byKind) Chip(avatar: Icon(_iconFor(e.key), size: 18), label: Text('${e.key.label} × ${e.value}')),
          ]),
        ],
        const SizedBox(height: 12),
        Text('Texte corrigé', style: t.titleMedium),
        const SizedBox(height: 6),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text.rich(
              key: const Key('dictation-corrected'),
              TextSpan(children: [
                for (final p in c.pieces) ...[
                  TextSpan(text: p.space),
                  if (p.extra)
                    TextSpan(
                      text: p.text,
                      style: TextStyle(color: scheme.error, decoration: TextDecoration.lineThrough),
                    )
                  else if (p.error != null && p.error!.counted)
                    TextSpan(
                      text: p.text,
                      style: TextStyle(
                        color: scheme.error,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                        decorationColor: scheme.error,
                      ),
                    )
                  else if (p.error != null)
                    TextSpan(text: p.text, style: TextStyle(color: scheme.tertiary, fontWeight: FontWeight.bold))
                  else
                    TextSpan(text: p.text),
                ],
              ]),
              style: t.titleMedium?.copyWith(height: 1.6),
            ),
          ),
        ),
        if (!countPunctuation)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Ponctuation non dictée : les erreurs de ponctuation sont signalées sans compter.', style: t.bodySmall),
          ),
        if (c.errors.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Vos fautes expliquées', style: t.titleMedium),
          const SizedBox(height: 6),
          for (final e in c.errors) _ErrorCard(error: e),
        ],
        const SizedBox(height: 8),
        ExpansionTile(
          title: const Text('Votre texte'),
          tilePadding: EdgeInsets.zero,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SelectableText(c.typed.trim().isEmpty ? '(vide)' : c.typed, style: t.bodyLarge),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('dictation-next'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: onNext,
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Dictée suivante'),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Refaire ce texte')),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(onPressed: onListen, icon: const Icon(Icons.volume_up), label: const Text('Réécouter')),
          ),
        ]),
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.error});
  final DictationError error;

  @override
  Widget build(BuildContext context) {
    final e = error;
    final scheme = Theme.of(context).colorScheme;
    final title = switch (e.kind) {
      DictationErrorKind.missing => 'Oublié : « ${e.expected} »',
      DictationErrorKind.extra => 'En trop : « ${e.got} »',
      _ when e.got.isEmpty => 'Il manque « ${e.expected} »',
      _ when e.expected.isEmpty => 'En trop : « ${e.got} »',
      _ => '« ${e.got} » → « ${e.expected} »',
    };
    final lesson = e.lesson == null ? null : lessonById(e.lesson!);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(_iconFor(e.kind), size: 20, color: e.counted ? scheme.error : scheme.tertiary),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
          ]),
          const SizedBox(height: 4),
          Text('${e.kind.label}${e.counted ? '' : ' (non comptée)'} — ${e.explanation}'),
          if (lesson != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lesson: lesson))),
                icon: const Icon(Icons.school, size: 18),
                label: Text('Revoir : ${lesson.title}', overflow: TextOverflow.ellipsis),
              ),
            ),
        ]),
      ),
    );
  }
}
