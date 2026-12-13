import 'dictation.dart' show DictationErrorKind;
import 'progress.dart';

/// Évolution d'une catégorie de fautes : moyenne par dictée, avant et maintenant.
class KindTrend {
  const KindTrend(this.kind, this.before, this.now);
  final DictationErrorKind kind;
  final double before;
  final double now;

  /// Négatif = en baisse (progrès).
  double get change => now - before;
}

/// Statistiques des dictées, calculées à partir de l'historique.
class DictationStats {
  DictationStats(ProgressStore s)
      : history = List.unmodifiable(s.dictationHistory),
        total = s.dictationRecords.values.fold<int>(0, (a, r) => a + r.attempts);

  final List<DictationAttempt> history;

  /// Nombre total de dictées faites (y compris celles sorties de l'historique).
  final int total;

  bool get isEmpty => history.isEmpty;

  int get perfectCount => history.where((a) => a.fautes == 0).length;

  static double perHundred(DictationAttempt a) => a.words == 0 ? 0 : a.fautes * 100 / a.words;

  static double? _average(Iterable<DictationAttempt> list) =>
      list.isEmpty ? null : list.map(perHundred).reduce((a, b) => a + b) / list.length;

  /// Fautes pour 100 mots sur les [window] dernières dictées.
  double? recentRate({int window = 5}) => _average(history.reversed.take(window));

  /// Fautes pour 100 mots sur les [window] dictées précédentes.
  double? previousRate({int window = 5}) => _average(history.reversed.skip(window).take(window));

  /// Évolution en % entre les deux fenêtres (négatif = moins de fautes).
  /// Null s'il n'y a pas encore assez de dictées pour comparer.
  int? trendPercent({int window = 5}) {
    final now = recentRate(window: window);
    final before = previousRate(window: window);
    if (now == null || before == null || history.length < window * 2) return null;
    if (before == 0) return now == 0 ? 0 : null;
    return ((now - before) * 100 / before).round();
  }

  /// Dictées dont le détail des fautes est connu (les plus anciennes versions
  /// de l'application ne l'enregistraient pas).
  List<DictationAttempt> get _detailed =>
      [for (final a in history) if (a.fautes == 0 || a.kinds.isNotEmpty) a];

  /// Par catégorie : fautes par dictée dans la première et la seconde moitié
  /// des [window] dernières dictées détaillées. Vide s'il y en a moins de 4.
  List<KindTrend> kindTrends({int window = 20}) {
    final list = _detailed;
    final recent = list.sublist(list.length > window ? list.length - window : 0);
    if (recent.length < 4) return const [];
    final half = recent.length ~/ 2;
    final older = recent.sublist(0, half);
    final newer = recent.sublist(half);
    double avg(List<DictationAttempt> l, DictationErrorKind k) =>
        l.map((a) => a.kinds[k.name] ?? 0).reduce((a, b) => a + b) / l.length;
    final trends = [
      for (final k in DictationErrorKind.values)
        if (avg(older, k) > 0 || avg(newer, k) > 0) KindTrend(k, avg(older, k), avg(newer, k)),
    ];
    trends.sort((a, b) => (b.before + b.now).compareTo(a.before + a.now));
    return trends;
  }

  /// Totaux par catégorie sur les [window] dernières dictées détaillées.
  Map<DictationErrorKind, int> kindTotals({int window = 20}) {
    final list = _detailed;
    final out = <DictationErrorKind, int>{};
    for (final a in list.reversed.take(window)) {
      for (final k in DictationErrorKind.values) {
        final n = a.kinds[k.name] ?? 0;
        if (n > 0) out[k] = (out[k] ?? 0) + n;
      }
    }
    return out;
  }

  /// Leçons les plus ratées sur les [window] dernières dictées.
  List<MapEntry<String, int>> topLessons({int window = 20, int max = 5}) {
    final counts = <String, int>{};
    for (final a in history.reversed.take(window)) {
      a.lessons.forEach((l, n) => counts[l] = (counts[l] ?? 0) + n);
    }
    final list = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return list.take(max).toList();
  }
}
