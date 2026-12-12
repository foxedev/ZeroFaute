import 'rectifications.dart';

/// Opération d'alignement entre un texte attendu et un texte saisi.
enum AlignOp { match, missing, extra }

class AlignStep {
  const AlignStep(this.op, this.expected, this.got);
  final AlignOp op;

  /// Index dans la liste attendue (null pour un mot en trop).
  final int? expected;

  /// Index dans la saisie (null pour un mot oublié).
  final int? got;
}

/// Aligne deux suites de mots par plus longue sous-suite commune : un mot
/// oublié ou ajouté ne décale pas la suite. Deux mots correspondent s'ils
/// sont identiques ou si la saisie est une graphie rectifiée de 1990.
List<AlignStep> alignWords(List<String> expected, List<String> got,
    {bool Function(String expected, String got) same = tokenMatches}) {
  final n = expected.length;
  final m = got.length;
  final dp = List.generate(n + 1, (_) => List.filled(m + 1, 0));
  final eq = List.generate(n, (i) => List.generate(m, (j) => same(expected[i], got[j])));
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      dp[i][j] = eq[i][j]
          ? dp[i + 1][j + 1] + 1
          : (dp[i + 1][j] >= dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1]);
    }
  }
  final steps = <AlignStep>[];
  var i = 0;
  var j = 0;
  while (i < n && j < m) {
    if (eq[i][j] && dp[i][j] == dp[i + 1][j + 1] + 1) {
      steps.add(AlignStep(AlignOp.match, i++, j++));
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      steps.add(AlignStep(AlignOp.missing, i++, null));
    } else {
      steps.add(AlignStep(AlignOp.extra, null, j++));
    }
  }
  while (i < n) {
    steps.add(AlignStep(AlignOp.missing, i++, null));
  }
  while (j < m) {
    steps.add(AlignStep(AlignOp.extra, null, j++));
  }
  return steps;
}

/// Pour chaque mot attendu, vrai s'il se retrouve, dans l'ordre, dans la
/// saisie (graphies rectifiées admises).
List<bool> alignedMatches(List<String> expected, List<String> got) {
  final ok = List.filled(expected.length, false);
  for (final s in alignWords(expected, got)) {
    if (s.op == AlignOp.match) ok[s.expected!] = true;
  }
  return ok;
}

/// Distance d'édition (Levenshtein) entre deux mots.
int editDistance(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (j) => j);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      final del = prev[j] + 1;
      final ins = cur[j - 1] + 1;
      final sub = prev[j - 1] + cost;
      cur[j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
    }
    prev = cur;
  }
  return prev[b.length];
}
