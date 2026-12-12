import 'dart:async';

import 'package:flutter/foundation.dart';

import 'dictation.dart';
import 'settings.dart' show DictationPace;
import 'speech.dart';

/// Étapes d'une dictée, comme en classe.
enum DictationPhase {
  ready('Prêt'),
  intro('Première lecture'),
  dictating('Dictée'),
  reread('Relecture'),
  review('Vérification');

  const DictationPhase(this.label);
  final String label;
}

/// Lit une dictée groupe par groupe et laisse le temps d'écrire.
///
/// 1. Première lecture du texte entier, pour en saisir le sens.
/// 2. Dictée : chaque groupe est lu lentement (deux fois si [repeat]), avec sa
///    ponctuation si [punctuation], puis une pause pour écrire, prolongée tant
///    que l'utilisateur tape.
/// 3. Relecture du texte entier.
/// 4. Vérification : l'utilisateur se relit puis demande la correction.
class DictationPlayer extends ChangeNotifier {
  DictationPlayer({
    required this.text,
    required SpeechEngine engine,
    this.pace = DictationPace.normal,
    this.punctuation = true,
    this.repeat = true,
    int maxWords = 6,
    Future<void> Function(Duration)? wait,
    DateTime Function()? now,
  })  : _engine = engine,
        _wait = wait,
        _now = now ?? DateTime.now,
        segments = dictationSegments(text, maxWords: maxWords);

  final String text;
  final List<DictationSegment> segments;
  final SpeechEngine _engine;
  final Future<void> Function(Duration)? _wait;
  final DateTime Function() _now;

  DictationPace pace;
  bool punctuation;
  bool repeat;

  DictationPhase phase = DictationPhase.ready;

  /// Groupe en cours (pendant la dictée).
  int index = 0;
  bool paused = false;
  bool speaking = false;

  /// Vrai si la synthèse vocale ne fonctionne pas sur cet appareil.
  bool unavailable = false;

  int _run = 0;
  bool _disposed = false;
  DateTime? _lastTyping;
  final Set<Timer> _timers = {};

  /// Avancement de 0 à 1.
  double get progress => switch (phase) {
        DictationPhase.ready || DictationPhase.intro => 0,
        DictationPhase.dictating => segments.isEmpty ? 1 : index / segments.length,
        DictationPhase.reread || DictationPhase.review => 1,
      };

  bool get running => phase != DictationPhase.ready && phase != DictationPhase.review && !paused;

  /// Temps laissé pour écrire un groupe (avant prolongation si l'on tape encore).
  Duration writingTime(DictationSegment s) {
    final chars = s.text.length;
    return Duration(milliseconds: (1500 + chars * 170 * pace.factor).round());
  }

  /// Prolongation maximale de la pause tant que l'utilisateur tape.
  static const Duration maxExtension = Duration(seconds: 10);

  /// Délai sans frappe au bout duquel on considère que l'utilisateur a fini.
  static const Duration typingIdle = Duration(milliseconds: 1500);

  String spokenSegment(int i) => spokenForm(segments[i].text, punctuation: punctuation);

  /// Démarre la dictée (avec ou sans première lecture).
  void start({bool intro = true}) {
    paused = false;
    unavailable = false;
    _go(intro ? DictationPhase.intro : DictationPhase.dictating, 0);
  }

  void pause() {
    if (!running) return;
    paused = true;
    _cancel();
    _notify();
  }

  void resume() {
    if (!paused) return;
    paused = false;
    _go(phase, index);
  }

  /// Relit le groupe en cours, puis continue.
  void repeatSegment() {
    if (phase == DictationPhase.ready || segments.isEmpty) return;
    paused = false;
    if (phase == DictationPhase.dictating) {
      _go(DictationPhase.dictating, index);
    } else {
      _go(phase, index);
    }
  }

  void next() {
    paused = false;
    switch (phase) {
      case DictationPhase.ready:
      case DictationPhase.intro:
        _go(DictationPhase.dictating, 0);
      case DictationPhase.dictating:
        if (index + 1 < segments.length) {
          _go(DictationPhase.dictating, index + 1);
        } else {
          _go(DictationPhase.reread, 0);
        }
      case DictationPhase.reread:
        finish();
      case DictationPhase.review:
        break;
    }
  }

  void previous() {
    paused = false;
    if (phase == DictationPhase.dictating && index > 0) {
      _go(DictationPhase.dictating, index - 1);
    } else if (phase == DictationPhase.dictating) {
      _go(DictationPhase.dictating, 0);
    } else if (phase == DictationPhase.reread || phase == DictationPhase.review) {
      _go(DictationPhase.dictating, segments.length - 1);
    }
  }

  /// Arrête la lecture et passe à la vérification.
  void finish() {
    _cancel();
    paused = false;
    phase = DictationPhase.review;
    _notify();
  }

  /// En vérification : réécouter tout le texte ou un groupe.
  Future<void> listenAgain([int? segment]) async {
    _cancel();
    final run = _run;
    final t = segment == null ? text : spokenSegment(segment);
    await _say(t, slow: segment != null, run: run);
  }

  /// À appeler à chaque frappe : la pause d'écriture se prolonge.
  void noteTyping() => _lastTyping = _now();

  bool _alive(int run) => run == _run && !_disposed;

  void _cancel() {
    _run++;
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    speaking = false;
    _engine.stop();
  }

  Future<void> _sleep(Duration d) {
    final w = _wait;
    if (w != null) return w(d);
    final c = Completer<void>();
    late final Timer timer;
    timer = Timer(d, () {
      _timers.remove(timer);
      c.complete();
    });
    _timers.add(timer);
    return c.future;
  }

  Future<void> _go(DictationPhase from, int i) async {
    _cancel();
    final run = _run;
    var p = from;
    phase = p;
    index = i.clamp(0, segments.isEmpty ? 0 : segments.length - 1);
    _notify();

    if (p == DictationPhase.intro) {
      if (!await _say(text, slow: false, run: run)) return;
      await _sleep(const Duration(milliseconds: 1200));
      if (!_alive(run)) return;
      p = DictationPhase.dictating;
      index = 0;
    }
    if (p == DictationPhase.dictating) {
      for (var k = index; k < segments.length; k++) {
        phase = DictationPhase.dictating;
        index = k;
        _notify();
        final spoken = spokenSegment(k);
        if (!await _say(spoken, slow: true, run: run)) return;
        if (repeat) {
          await _sleep(const Duration(milliseconds: 700));
          if (!_alive(run)) return;
          if (!await _say(spoken, slow: true, run: run)) return;
        }
        if (!await _writingPause(segments[k], run)) return;
      }
      p = DictationPhase.reread;
    }
    if (p == DictationPhase.reread) {
      phase = DictationPhase.reread;
      _notify();
      await _sleep(const Duration(milliseconds: 800));
      if (!_alive(run)) return;
      if (!await _say(text, slow: false, run: run)) return;
    }
    if (_alive(run)) {
      phase = DictationPhase.review;
      _notify();
    }
  }

  Future<bool> _writingPause(DictationSegment s, int run) async {
    await _sleep(writingTime(s));
    if (!_alive(run)) return false;
    final start = _now();
    while (_lastTyping != null &&
        _now().difference(_lastTyping!) < typingIdle &&
        _now().difference(start) < maxExtension) {
      await _sleep(const Duration(milliseconds: 300));
      if (!_alive(run)) return false;
    }
    return true;
  }

  /// Lit [t] ; renvoie faux si la lecture a été interrompue ou est impossible.
  Future<bool> _say(String t, {required bool slow, required int run}) async {
    if (!_alive(run)) return false;
    speaking = true;
    _notify();
    final estimate = Duration(milliseconds: 1000 + t.length * (slow ? 95 : 65));
    final started = _now();
    final c = Completer<bool>();
    // Garde-fou : si la fin de lecture n'est jamais signalée, on continue.
    final guard = Timer(estimate * 2 + const Duration(seconds: 3), () {
      if (!c.isCompleted) c.complete(true);
    });
    _engine.speak(t, slow: slow).then((ok) {
      if (!c.isCompleted) c.complete(ok);
    }, onError: (Object _) {
      if (!c.isCompleted) c.complete(false);
    });
    final ok = await c.future;
    guard.cancel();
    if (!_alive(run)) return false;
    if (!ok) {
      unavailable = true;
      speaking = false;
      paused = true;
      _notify();
      return false;
    }
    // Plateformes qui n'attendent pas la fin de la lecture : on estime sa durée.
    final elapsed = _now().difference(started);
    if (_wait == null && elapsed < estimate * 0.3) {
      await _sleep(estimate * 0.8 - elapsed);
      if (!_alive(run)) return false;
    }
    speaking = false;
    _notify();
    return true;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _cancel();
    _disposed = true;
    super.dispose();
  }
}
