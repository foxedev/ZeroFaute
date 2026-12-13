import 'dart:math';

import '../data/dictation_templates.dart';
import '../data/dictations.dart';
import '../models/dictation.dart';
import '../models/dictation_template.dart';
import 'alignment.dart';
import 'progress.dart';
import 'rectifications.dart';

// ───────────────────────── Découpage du texte ─────────────────────────

/// Un mot ou un signe de ponctuation, avec sa position dans le texte.
class DictationToken {
  const DictationToken(this.text, this.start, this.end);
  final String text;
  final int start;
  final int end;

  bool get isPunctuation => isPunctuationToken(text);
}

final RegExp _tokenRe = RegExp(r"[\p{L}\p{N}'\-]+|[.,;:!?…«»()]", unicode: true);
const String _punctuation = '.,;:!?…«»()';

bool isPunctuationToken(String t) => t.length == 1 && _punctuation.contains(t);

/// Uniformise une saisie : apostrophe droite, points de suspension, guillemets.
/// La longueur peut changer : à n'utiliser que pour comparer.
String normalizeTyped(String s) => s
    .replaceAll('’', "'")
    .replaceAll('‘', "'")
    .replaceAll('...', '…')
    .replaceAll('<<', '«')
    .replaceAll('>>', '»')
    .replaceAll('–', '-')
    .replaceAll('‑', '-');

/// Découpe un texte en mots et signes de ponctuation (les espaces sont ignorés :
/// « fin . » et « fin. » donnent la même chose).
List<DictationToken> tokenizeDictation(String text) {
  // Le remplacement de l'apostrophe courbe garde la longueur : les positions
  // restent valables dans le texte d'origine.
  final s = text.replaceAll('’', "'");
  return [for (final m in _tokenRe.allMatches(s)) DictationToken(m.group(0)!, m.start, m.end)];
}

List<String> dictationWords(String text) => [for (final t in tokenizeDictation(text)) t.text];

/// Un groupe de mots dicté d'un seul souffle.
class DictationSegment {
  const DictationSegment(this.text, this.firstToken, this.lastToken);

  /// Texte du groupe, ponctuation comprise.
  final String text;
  final int firstToken;
  final int lastToken;
}

/// Mots qui ne terminent pas un groupe : on ne coupe pas « le | chat »,
/// « avions | invités » ni « une mauvaise | image ».
const Set<String> _clinging = {
  // Déterminants, prépositions, conjonctions, pronoms.
  'le', 'la', 'les', 'un', 'une', 'des', 'du', 'de', 'au', 'aux', 'à', 'en', 'et', 'ou', 'ni', 'que', 'qui', 'dont', 'ne',
  'se', 'ce', 'cet', 'cette', 'ces', 'mon', 'ma', 'mes', 'ton', 'ta', 'tes', 'son', 'sa', 'ses', 'notre', 'votre', 'nos', 'vos',
  'leur', 'leurs', 'je', 'tu', 'il', 'elle', 'on', 'nous', 'vous', 'ils', 'elles', 'me', 'te', 'lui', 'y', 'dans', 'sur', 'sous',
  'par', 'pour', 'avec', 'sans', 'chez', 'vers', 'contre', 'entre', 'avant', 'après', 'dès', 'pendant', 'depuis', 'comme', 'si',
  'quand', 'lorsque', 'puisque', 'quoique', 'mais', 'car', 'donc', 'puis', 'tout', 'toute', 'tous', 'toutes', 'quelque',
  'quelques', 'chaque', 'plusieurs', 'certains', 'certaines', 'aucun', 'aucune', 'quel', 'quelle', 'quels', 'quelles',
  // Adverbes qui portent sur le mot suivant.
  'très', 'plus', 'moins', 'trop', 'assez', 'bien', 'aussi', 'peu', 'près', 'loin', 'jamais', 'pas', 'déjà', 'tellement',
  // Adjectifs qui se placent devant le nom.
  'nouveau', 'nouvel', 'nouvelle', 'nouveaux', 'nouvelles', 'petit', 'petite', 'petits', 'petites', 'grand', 'grande', 'grands',
  'grandes', 'gros', 'grosse', 'grosses', 'vieux', 'vieil', 'vieille', 'vieilles', 'beau', 'bel', 'belle', 'beaux', 'belles',
  'bon', 'bonne', 'bons', 'bonnes', 'mauvais', 'mauvaise', 'mauvaises', 'seul', 'seule', 'seuls', 'seules', 'premier',
  'première', 'premiers', 'premières', 'dernier', 'dernière', 'derniers', 'dernières', 'même', 'mêmes', 'autre', 'autres',
  'tel', 'telle', 'tels', 'telles', 'long', 'longue', 'jeune', 'jeunes', 'demi', 'ancien', 'ancienne', 'prochain', 'prochaine',
  // Nombres.
  'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', 'neuf', 'dix', 'onze', 'douze', 'vingt', 'trente', 'quarante',
  'cinquante', 'soixante', 'cent', 'cents', 'mille',
  // Auxiliaires.
  'ai', 'as', 'a', 'avons', 'avez', 'ont', 'avais', 'avait', 'avions', 'aviez', 'avaient', 'aurait', 'auraient', 'aura',
  'auront', 'ait', 'aient', 'suis', 'es', 'est', 'sommes', 'êtes', 'sont', 'étais', 'était', 'étions', 'étiez', 'étaient',
  'sera', 'seront', 'serait', 'seraient', 'soit', 'soient', 'été', 'faut', 'fallait',
};

/// Un mot élidé (« qu'il », « s'était ») s'accroche comme sa dernière partie.
bool _clings(String word) {
  final w = word.toLowerCase();
  if (_clinging.contains(w)) return true;
  final i = w.lastIndexOf('\'');
  return i >= 0 && (i == w.length - 1 || _clinging.contains(w.substring(i + 1)));
}

/// Coupe une suite de mots en groupes équilibrés (programmation dynamique) :
/// renvoie l'indice (exclu) de fin de chaque groupe.
List<int> _bestCuts(List<String> words, int maxWords) {
  final n = words.length;
  final parts = (n / maxWords).ceil();
  final target = n / parts;
  final maxLen = maxWords + 2;
  const inf = 1e12;
  final best = List<double>.filled(n + 1, inf);
  final from = List<int>.filled(n + 1, 0);
  best[0] = 0;
  for (var end = 1; end <= n; end++) {
    for (var len = 1; len <= maxLen && len <= end; len++) {
      final start = end - len;
      if (best[start] >= inf) continue;
      var c = (len - target) * (len - target);
      if (end < n && _clings(words[end - 1])) c += 50;
      if (len > maxWords) c += 8.0 * (len - maxWords);
      if (len == 1 && n > 1) c += 20;
      if (best[start] + c < best[end]) {
        best[end] = best[start] + c;
        from[end] = start;
      }
    }
  }
  final cuts = <int>[];
  for (var end = n; end > 0; end = from[end]) {
    cuts.add(end);
  }
  return cuts.reversed.toList();
}

/// Découpe une dictée en groupes d'environ [maxWords] mots, comme en classe :
/// on coupe d'abord à la ponctuation, puis en groupes équilibrés, sans
/// terminer un groupe sur un petit mot (le, de, que, avait…).
List<DictationSegment> dictationSegments(String text, {int maxWords = 6}) {
  final tokens = tokenizeDictation(text);
  final segments = <DictationSegment>[];
  bool opening(DictationToken t) => t.text == '«' || t.text == '(';

  var start = 0;
  for (var i = 0; i < tokens.length; i++) {
    final t = tokens[i];
    final groupEnd = i == tokens.length - 1 || (t.isPunctuation && !opening(t));
    if (!groupEnd) continue;
    // Les signes qui suivent immédiatement (« ?» ou « …) ») restent dans le groupe.
    var end = i;
    while (end + 1 < tokens.length && tokens[end + 1].isPunctuation && !opening(tokens[end + 1])) {
      end++;
    }
    final words = [for (var k = start; k <= end; k++) if (!tokens[k].isPunctuation) k];
    if (words.isNotEmpty) {
      var from = start;
      final cuts = words.length <= maxWords ? [words.length] : _bestCuts([for (final k in words) tokens[k].text], maxWords);
      for (final cut in cuts) {
        var last = cut == words.length ? end : words[cut - 1];
        while (last + 1 <= end && tokens[last + 1].isPunctuation && cut < words.length) {
          last++;
        }
        segments.add(DictationSegment(text.substring(tokens[from].start, tokens[last].end), from, last));
        from = last + 1;
      }
    }
    i = end;
    start = end + 1;
  }
  return segments;
}

const Map<String, String> _spoken = {
  ',': 'virgule',
  '.': 'point',
  '?': 'point d\'interrogation',
  '!': 'point d\'exclamation',
  ';': 'point-virgule',
  ':': 'deux-points',
  '…': 'points de suspension',
  '«': 'ouvrez les guillemets',
  '»': 'fermez les guillemets',
  '(': 'ouvrez la parenthèse',
  ')': 'fermez la parenthèse',
};

/// Texte à lire pour un groupe : la ponctuation est dite à voix haute
/// (« virgule », « point »…) si [punctuation] est vrai.
String spokenForm(String segment, {bool punctuation = true}) {
  if (!punctuation) return segment;
  final out = StringBuffer();
  for (final t in tokenizeDictation(segment)) {
    final word = _spoken[t.text];
    if (out.isNotEmpty) out.write(' ');
    // La virgule finale garde une petite pause dans la voix.
    out.write(word == null ? t.text : '$word,');
  }
  return out.toString();
}

// ───────────────────────── Correction ─────────────────────────

enum DictationErrorKind {
  punctuation('Ponctuation'),
  capital('Majuscule'),
  homophone('Homophone'),
  accent('Accent'),
  agreement('Accord'),
  verbEnding('Terminaison verbale'),
  hyphen('Trait d\'union / mots soudés'),
  spelling('Orthographe d\'usage'),
  missing('Mot oublié'),
  extra('Mot en trop');

  const DictationErrorKind(this.label);
  final String label;
}

class DictationError {
  const DictationError({
    required this.kind,
    required this.expected,
    required this.got,
    required this.explanation,
    this.tokenIndex,
    this.lesson,
    this.counted = true,
  });

  final DictationErrorKind kind;

  /// Ce qu'il fallait écrire ('' pour un mot en trop).
  final String expected;

  /// Ce qui a été écrit ('' pour un oubli).
  final String got;
  final String explanation;

  /// Position du mot dans le texte (null pour un mot en trop).
  final int? tokenIndex;

  /// Leçon à revoir.
  final String? lesson;

  /// Faux pour une remarque qui ne compte pas comme faute (ponctuation non dictée).
  final bool counted;
}

/// Un morceau du texte corrigé, pour l'affichage.
class CorrectionPiece {
  const CorrectionPiece(this.text, {this.space = ' ', this.error, this.extra = false});

  /// Texte attendu (ou mot en trop si [extra]).
  final String text;

  /// Espace à placer devant (tel que dans le texte d'origine).
  final String space;
  final DictationError? error;
  final bool extra;
}

class DictationCorrection {
  DictationCorrection({
    required this.dictation,
    required this.tokens,
    required this.errors,
    required this.pieces,
    required this.typed,
    required this.rectified,
  });

  final Dictation dictation;
  final List<DictationToken> tokens;

  /// Dans l'ordre du texte.
  final List<DictationError> errors;
  final List<CorrectionPiece> pieces;
  final String typed;

  /// Nombre de mots écrits en graphie rectifiée (acceptés).
  final int rectified;

  int get fautes => errors.where((e) => e.counted).length;
  int get wordCount => tokens.where((t) => !t.isPunctuation).length;
  bool get perfect => fautes == 0;

  /// Mots annotés écrits correctement (la règle est acquise).
  Set<int> get mastered {
    final wrong = {for (final e in errors) if (e.tokenIndex != null) e.tokenIndex!};
    return {
      for (var i = 0; i < tokens.length; i++)
        if (!wrong.contains(i) && dictation.noteFor(tokens[i].text) != null) i,
    };
  }

  /// Leçons des fautes comptées (une entrée par faute).
  List<String> get errorLessons => [for (final e in errors) if (e.counted && e.lesson != null) e.lesson!];

  /// Leçons des mots pièges réussis.
  List<String> get masteredLessons => [for (final i in mastered) dictation.noteFor(tokens[i].text)!.lesson];

  /// Fautes par catégorie, de la plus fréquente à la moins fréquente.
  List<MapEntry<DictationErrorKind, int>> get byKind {
    final m = <DictationErrorKind, int>{};
    for (final e in errors.where((e) => e.counted)) {
      m[e.kind] = (m[e.kind] ?? 0) + 1;
    }
    return m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Clés de révision (carnet d'erreurs) pour les mots mal écrits.
  List<String> get reviewKeys {
    final keys = <String>[];
    for (final e in errors) {
      final i = e.tokenIndex;
      if (i == null || !e.counted || e.kind == DictationErrorKind.punctuation) continue;
      final k = dictationReviewKey(dictation.id, i);
      if (!keys.contains(k)) keys.add(k);
    }
    // Les mots annotés d'abord (règle identifiée), puis les autres.
    keys.sort((a, b) {
      final na = dictation.noteFor(tokens[_indexOfKey(a)].text) == null ? 1 : 0;
      final nb = dictation.noteFor(tokens[_indexOfKey(b)].text) == null ? 1 : 0;
      return na.compareTo(nb);
    });
    return keys.take(maxReviewPerDictation).toList();
  }
}

/// Nombre maximal de mots ajoutés au carnet d'erreurs par dictée.
const int maxReviewPerDictation = 8;

String dictationReviewKey(String id, int tokenIndex) => 'dict:$id#$tokenIndex';
int _indexOfKey(String key) => int.parse(key.substring(key.indexOf('#') + 1));

/// Homophones grammaticaux : groupe → leçon et explication.
class _Homophones {
  const _Homophones(this.words, this.lesson, this.why);
  final Set<String> words;
  final String lesson;
  final String why;
}

const List<_Homophones> _homophones = [
  _Homophones({'a', 'à', 'as'}, 'm2l1', 'a (verbe avoir) se remplace par « avait » ; à est une préposition.'),
  _Homophones({'et', 'est', 'es', 'ai'}, 'm2l1', 'est (être) se remplace par « était » ; et par « et puis ».'),
  _Homophones({'on', 'ont', 'on\'', 'n\'ont'}, 'm2l2', 'ont se remplace par « avaient » ; on par « il ».'),
  _Homophones({'son', 'sont'}, 'm2l2', 'sont se remplace par « étaient » ; son par « le sien ».'),
  _Homophones({'ou', 'où'}, 'm2l2', 'ou = ou bien ; où indique le lieu ou le moment.'),
  _Homophones({'des', 'dès', 'dés'}, 'm2l3', 'dès = à partir de ; des = article (pluriel de un, une).'),
  _Homophones({'ce', 'se', 'ceux'}, 'm3l1', 'ce montre quelque chose (ce matin) ; se accompagne un verbe pronominal (il se lève).'),
  _Homophones({'ces', 'ses', 'c\'est', 's\'est', 'sais', 'sait', 'sait-il'}, 'm3l1',
      'ces = ceux-là ; ses = les siens ; c\'est = cela est ; s\'est = verbe pronominal.'),
  _Homophones({'ça', 'sa', 'çà'}, 'm3l1', 'ça = cela ; sa = la sienne.'),
  _Homophones({'la', 'là', 'l\'a', 'l\'as', 'las'}, 'm3l2', 'l\'a = l\'avait ; là = lieu ; la = article ou pronom.'),
  _Homophones({'ma', 'm\'a', 'm\'as'}, 'm3l2', 'm\'a = m\'avait ; ma = la mienne.'),
  _Homophones({'ta', 't\'a', 't\'as'}, 'm3l2', 't\'a = t\'avait ; ta = la tienne.'),
  _Homophones({'leur', 'leurs'}, 'm3l2', 'leur devant un verbe ne prend jamais de s ; devant un nom pluriel : leurs.'),
  _Homophones({'quel', 'quelle', 'quels', 'quelles', 'qu\'elle', 'qu\'elles'}, 'm3l2',
      'qu\'elle = que + elle (se remplace par « qu\'il ») ; quel s\'accorde avec le nom.'),
  _Homophones({'quand', 'quant', 'qu\'en', 'camp'}, 'm3l2', 'quand = lorsque ; quant à = en ce qui concerne ; qu\'en = que + en.'),
  _Homophones({'tout', 'tous', 'toute', 'toutes'}, 'm3l2', 'tout s\'accorde avec le nom qu\'il accompagne.'),
  _Homophones({'sans', 's\'en', 'sens', 'sent', 'cent', 'sang'}, 'm3l3', 'sans = préposition ; s\'en = se + en, devant un verbe.'),
  _Homophones({'si', 's\'y', 'ci', 'scie'}, 'm3l3', 's\'y = se + y, devant un verbe ; si = condition ou intensité.'),
  _Homophones({'ni', 'n\'y', 'nid'}, 'm3l3', 'n\'y = ne + y, devant un verbe ; ni relie deux négations.'),
  _Homophones({'dans', 'd\'en', 'dent', 'dents'}, 'm3l3', 'dans = à l\'intérieur ; d\'en = de + en.'),
  _Homophones({'mais', 'mes', 'met', 'mets', 'mai'}, 'm3l3', 'mais = opposition ; mes = les miens ; met = verbe mettre.'),
  _Homophones({'peu', 'peut', 'peux'}, 'm3l4', 'peut (pouvoir) se remplace par « pouvait » ; peu = pas beaucoup.'),
  _Homophones({'près', 'prêt', 'prêts', 'prête', 'prêtes', 'pré', 'prés'}, 'm10l1', 'près de = presque, à côté ; prêt à = préparé.'),
  _Homophones({'plutôt', 'plus tôt'}, 'm10l1', 'plutôt = de préférence ; plus tôt = le contraire de plus tard.'),
  _Homophones({'quoique', 'quoi que'}, 'm10l1', 'quoique = bien que ; quoi que = quelle que soit la chose que.'),
  _Homophones({'du', 'dû', 'dus', 'due', 'dues'}, 'm8l3', 'dû (participe de devoir) prend un accent circonflexe ; du = de le.'),
  _Homophones({'sur', 'sûr', 'sûre', 'sûrs', 'sûres'}, 'm8l3', 'sûr = certain ; sur = dessus.'),
  _Homophones({'mur', 'mûr', 'murs', 'mûrs', 'mûre', 'mûres', 'mure', 'mures'}, 'm8l3', 'mûr = prêt à être cueilli ; un mur = une paroi.'),
  _Homophones({'vers', 'vert', 'verts', 'verre', 'verres', 'ver', 'vair'}, 'm3l4', 'vers (direction), vert (couleur), verre (matière).'),
  _Homophones({'cour', 'cours', 'court', 'courts', 'courre'}, 'm3l4', 'cour (d\'école), cours (leçon), court (pas long).'),
  _Homophones({'compte', 'conte', 'comte', 'comptes', 'contes'}, 'm3l4', 'compter (les nombres), un conte (une histoire), un comte (titre).'),
  _Homophones({'fois', 'foi', 'foie'}, 'm3l4', 'une fois (occasion), la foi (croyance), le foie (organe).'),
  _Homophones({'faim', 'fin', 'feint'}, 'm3l4', 'la faim (envie de manger), la fin (le terme).'),
  _Homophones({'voix', 'voie', 'voit', 'vois'}, 'm3l4', 'la voix (qui parle), la voie (le chemin), il voit (voir).'),
];

_Homophones? _homophoneOf(String a, String b) {
  final x = a.toLowerCase();
  final y = b.toLowerCase();
  for (final h in _homophones) {
    if (h.words.contains(x) && h.words.contains(y)) return h;
  }
  return null;
}

String _stripAccents(String s) {
  const from = 'àâäáãåçéèêëíìîïñóòôöõúùûüýÿœæÀÂÄÁÇÉÈÊËÎÏÔÖÙÛÜŸŒÆ';
  const to = 'aaaaaaceeeeiiiinooooouuuuyyœæAAAACEEEEIIOOUUUYŒÆ';
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    final i = from.indexOf(c);
    b.write(i < 0 ? c : to[i]);
  }
  return b.toString();
}

String _letters(String s) => _stripAccents(s.toLowerCase()).replaceAll(RegExp(r"[\s'\-]"), '');
String _lettersKeepAccents(String s) => s.toLowerCase().replaceAll(RegExp(r"[\s'\-]"), '');

const Set<String> _avoir = {
  'ai', 'as', 'a', 'avons', 'avez', 'ont', 'avais', 'avait', 'avions', 'aviez', 'avaient', 'aurai', 'auras', 'aura', 'aurons',
  'aurez', 'auront', 'aurais', 'aurait', 'aurions', 'auriez', 'auraient', 'aie', 'aies', 'ait', 'ayons', 'ayez', 'aient', 'eu',
  'avoir', 'ayant', 'eus', 'eut', 'eurent', 'j\'ai', 'j\'avais', 'l\'a', 'l\'ai', 'l\'avait', 'l\'avais', 'm\'a', 't\'a', 'n\'a',
  'qu\'il', 'qu\'elle',
};
const Set<String> _etre = {
  'suis', 'es', 'est', 'sommes', 'êtes', 'sont', 'étais', 'était', 'étions', 'étiez', 'étaient', 'serai', 'seras', 'sera',
  'serons', 'serez', 'seront', 'serais', 'serait', 'serions', 'seriez', 'seraient', 'sois', 'soit', 'soyons', 'soyez', 'soient',
  'été', 'être', 'étant', 'fut', 'furent', 'fus', 's\'est', 's\'était', 'c\'est', 'n\'est', 'm\'étais', 't\'es',
};
const Set<String> _reflexive = {'se', 's\'', 'me', 'te', 'nous', 'vous', 'm\'', 't\'', 's\'est', 's\'était', 's\'étaient'};

/// Le mot ressemble-t-il à un participe passé (accordé ou non) ?
bool _looksParticiple(String w) => RegExp(r'(é|ée|és|ées|i|ie|is|ies|u|ue|us|ues|it|ite|its|ites|int|inte|ints|intes|ert|erte|erts|ertes)$')
    .hasMatch(w.toLowerCase());

/// Auxiliaire trouvé juste avant la position [i] (au plus 3 mots avant).
String? _auxiliaryBefore(List<DictationToken> tokens, int i) {
  var sawReflexive = false;
  for (var k = i - 1; k >= 0 && k >= i - 4; k--) {
    final w = tokens[k].text.toLowerCase();
    if (tokens[k].isPunctuation) break;
    if (w.startsWith('s\'') || _reflexive.contains(w)) sawReflexive = true;
    if (_etre.contains(w)) return sawReflexive || w.startsWith('s\'') ? 'pronominal' : 'être';
    if (_avoir.contains(w)) return 'avoir';
    final last = w.contains('\'') ? w.substring(w.lastIndexOf('\'') + 1) : w;
    if (_etre.contains(last)) return sawReflexive ? 'pronominal' : 'être';
    if (_avoir.contains(last)) return 'avoir';
  }
  return null;
}

bool _sentenceStart(List<DictationToken> tokens, int i) {
  for (var k = i - 1; k >= 0; k--) {
    final t = tokens[k].text;
    if (t == '«' || t == '(') continue;
    return t == '.' || t == '!' || t == '?' || t == '…';
  }
  return true;
}

const Set<String> _agreementLessons = {'m4l1', 'm4l2', 'm5l1', 'm5l2', 'm7l2', 'm7l3'};
const Set<String> _spellingLessons = {'m1l1', 'm1l2', 'm8l1', 'm8l2'};
const Set<DictationErrorKind> _spellingKinds = {DictationErrorKind.spelling, DictationErrorKind.accent, DictationErrorKind.hyphen};

DictationError _classify(Dictation d, List<DictationToken> tokens, int i, String got, {bool countPunctuation = true}) {
  final exp = tokens[i].text;
  final note = d.noteFor(exp);
  DictationError make(DictationErrorKind kind, String? lesson, String why) {
    // La note du mot l'emporte, sauf si elle porte sur une autre difficulté que
    // la faute commise (ex. : note sur l'accord, faute d'orthographe d'usage).
    final offTopic = note != null &&
        ((kind == DictationErrorKind.agreement && _spellingLessons.contains(note.lesson)) ||
            (_spellingKinds.contains(kind) && _agreementLessons.contains(note.lesson)));
    return DictationError(
      kind: kind,
      expected: exp,
      got: got,
      tokenIndex: i,
      lesson: offTopic ? lesson : (note?.lesson ?? lesson),
      explanation: offTopic ? '$why ${note.why}' : (note?.why ?? why),
      counted: kind != DictationErrorKind.punctuation || countPunctuation,
    );
  }

  if (isPunctuationToken(exp) || isPunctuationToken(got)) {
    return make(DictationErrorKind.punctuation, 'm9l1', 'Il fallait « $exp » à cet endroit.');
  }
  final e = exp.toLowerCase();
  final g = got.toLowerCase();
  if (e == g) {
    if (exp[0] != exp[0].toLowerCase()) {
      return make(
        DictationErrorKind.capital,
        'm9l4',
        _sentenceStart(tokens, i) ? 'Majuscule en début de phrase.' : 'Majuscule : c\'est un nom propre.',
      );
    }
    return make(DictationErrorKind.capital, 'm9l2',
        'Pas de majuscule ici : jours, mois et noms communs s\'écrivent en minuscules au milieu d\'une phrase.');
  }
  if (RegExp(r'^\d').hasMatch(got)) {
    return make(DictationErrorKind.spelling, 'm4l2', 'En dictée, les nombres s\'écrivent en lettres : « $exp ».');
  }
  final h = _homophoneOf(exp, got);
  if (h != null) {
    // tout / tous, leur / leurs, quel / quelle : c'est un accord.
    final agreementGroup = h.words.contains('tout') || h.words.contains('leur') || h.words.contains('quel');
    final sameWord = !e.contains('\'') && !g.contains('\'') && e.substring(0, min(3, e.length)) == g.substring(0, min(3, g.length));
    return make(agreementGroup && sameWord ? DictationErrorKind.agreement : DictationErrorKind.homophone, h.lesson, h.why);
  }
  if (_stripAccents(e) == _stripAccents(g)) {
    final lesson = RegExp(r'[ûâ]').hasMatch(e + g) && (e.contains('û') || g.contains('û')) ? 'm8l3' : 'm1l1';
    final accented = [for (final r in exp.runes) String.fromCharCode(r)].where((c) => 'àâäçéèêëîïôöùûüœ'.contains(c.toLowerCase()));
    final why = accented.isEmpty
        ? 'Ce mot ne prend pas d\'accent : « $exp ».'
        : 'Attention aux accents : « $exp » (${accented.join(', ')}).';
    return make(DictationErrorKind.accent, lesson, why);
  }
  // Terminaisons verbales é / er / ez / ai / ais / ait / aient.
  final ending = RegExp(r'^(.*?)(ées|és|ée|é|er|ez|aient|ais|ait|ai|a)$');
  final me = ending.firstMatch(e);
  final mg = ending.firstMatch(g);
  if (me != null && mg != null && me.group(1) == mg.group(1) && me.group(1)!.length >= 2) {
    final ee = me.group(2)!;
    final ge = mg.group(2)!;
    const pp = {'é', 'ée', 'és', 'ées', 'er', 'ez'};
    if (pp.contains(ee) && pp.contains(ge)) {
      if ({'é', 'er', 'ez'}.contains(ee) && {'é', 'er', 'ez'}.contains(ge)) {
        return make(DictationErrorKind.verbEnding, 'm7l1',
            'Remplacez par « vendre / vendu » : vendre → -er (infinitif), vendu → -é (participe), vous → -ez.');
      }
      final aux = _auxiliaryBefore(tokens, i);
      return make(
        DictationErrorKind.agreement,
        aux == 'avoir' ? 'm7l3' : (aux == null ? 'm4l2' : 'm7l2'),
        aux == 'avoir'
            ? 'Avec avoir, le participe s\'accorde seulement avec un COD placé avant : « $exp ».'
            : aux == 'pronominal'
                ? 'Verbe pronominal : cherchez avec quoi s\'accorde le participe : « $exp ».'
                : aux == 'être'
                    ? 'Avec être, le participe s\'accorde avec le sujet : « $exp ».'
                    : 'Accord avec le nom auquel le mot se rapporte : « $exp ».',
      );
    }
    final stem = me.group(1)!;
    if (stem.endsWith('r') && {'ai', 'ais', 'ait', 'a'}.contains(ee) && {'ai', 'ais', 'ait', 'a'}.contains(ge)) {
      return make(DictationErrorKind.verbEnding, 'm6l3',
          'Futur (-rai) ou conditionnel (-rais) ? Remplacez par « nous » : nous ferons (futur) / nous ferions (conditionnel).');
    }
    if ({'ai', 'ais', 'ait', 'aient', 'a'}.contains(ee) && {'ai', 'ais', 'ait', 'aient', 'a'}.contains(ge)) {
      final personal = {ee, ge}.difference({'ai', 'a'}).length == 2;
      return make(
        DictationErrorKind.verbEnding,
        personal ? 'm5l1' : 'm6l5',
        personal
            ? 'La terminaison dépend du sujet : je/tu -ais, il -ait, ils -aient.'
            : 'Passé simple (-ai, il -a) ou imparfait (-ais, -ait) ? Remplacez par « nous » : nous chantâmes / nous chantions.',
      );
    }
  }
  // Accords : même début, terminaison s / x / e / es / nt / ent.
  final agreement = RegExp(r'^(.*?)(es|ent|nt|e|s|x)?$');
  String core(String w) => agreement.firstMatch(w)!.group(1)!;
  if (core(e) == core(g) && core(e).length >= 2 && e != g) {
    final suffixE = e.substring(core(e).length);
    final suffixG = g.substring(core(g).length);
    final verbal = suffixE.endsWith('nt') || suffixG.endsWith('nt');
    if (verbal) {
      return make(DictationErrorKind.agreement, 'm5l1',
          'Le verbe s\'accorde avec son sujet : cherchez « qui est-ce qui… ? » : « $exp ».');
    }
    if (_looksParticiple(e) || _looksParticiple(g)) {
      final aux = _auxiliaryBefore(tokens, i);
      if (aux != null) {
        return make(
          DictationErrorKind.agreement,
          aux == 'avoir' ? 'm7l3' : 'm7l2',
          aux == 'avoir'
              ? 'Avec avoir, le participe s\'accorde seulement avec un COD placé avant : « $exp ».'
              : 'Participe passé : vérifiez avec quoi il s\'accorde : « $exp ».',
        );
      }
    }
    final nounPlural = (suffixE == 's' || suffixE == 'x' || suffixG == 's' || suffixG == 'x') &&
        !(suffixE.contains('e') || suffixG.contains('e'));
    return make(
      DictationErrorKind.agreement,
      nounPlural ? 'm4l1' : 'm4l2',
      nounPlural ? 'Pluriel : regardez le déterminant (les, des, ces, quelques…) : « $exp ».' : 'Accord en genre et en nombre : « $exp ».',
    );
  }
  if (_lettersKeepAccents(exp) == _lettersKeepAccents(got) || _letters(exp) == _letters(got)) {
    return make(DictationErrorKind.hyphen, 'm9l3', 'Trait d\'union ou apostrophe : on écrit « $exp ».');
  }
  return make(DictationErrorKind.spelling, 'm8l1', 'Orthographe d\'usage : retenez la graphie « $exp ».');
}

/// Deux mots se ressemblent-ils assez pour être considérés comme le même mot mal écrit ?
bool _similar(String a, String b) {
  if (_homophoneOf(a, b) != null) return true;
  final x = _stripAccents(a.toLowerCase());
  final y = _stripAccents(b.toLowerCase());
  if (x == y) return true;
  final limit = max(1, (max(x.length, y.length) * 0.5).ceil());
  return editDistance(x, y) <= limit;
}

/// Une étape de l'appariement d'une zone non alignée.
class _Pair {
  _Pair(this.e, this.g, {this.rectified = false});
  final List<int> e; // indices attendus
  final List<int> g; // indices saisis
  final bool rectified;
}

/// Apparie les mots attendus [E] et saisis [G] d'une zone sans ancre commune.
List<_Pair> _pairRegion(List<DictationToken> exp, List<String> got, List<int> E, List<int> G) {
  final n = E.length;
  final m = G.length;
  const inf = 1e9;
  final cost = List.generate(n + 1, (_) => List.filled(m + 1, inf));
  final choice = List.generate(n + 1, (_) => List<(int, int, double, bool)?>.filled(m + 1, null));
  cost[n][m] = 0;
  bool punct(int i) => exp[E[i]].isPunctuation;
  bool punctG(int j) => isPunctuationToken(got[G[j]]);
  for (var i = n; i >= 0; i--) {
    for (var j = m; j >= 0; j--) {
      if (i == n && j == m) continue;
      var best = inf;
      (int, int, double, bool)? pick;
      void consider(int di, int dj, double c, {bool rect = false}) {
        if (i + di > n || j + dj > m) return;
        final total = c + cost[i + di][j + dj];
        if (total < best) {
          best = total;
          pick = (di, dj, c, rect);
        }
      }

      if (i < n) consider(1, 0, 1);
      if (j < m) consider(0, 1, 1);
      if (i < n && j < m) {
        final pe = punct(i);
        final pg = punctG(j);
        if (pe && pg) {
          consider(1, 1, 0.5);
        } else if (!pe && !pg) {
          consider(1, 1, _similar(exp[E[i]].text, got[G[j]]) ? 0.5 : 1.9);
        }
      }
      // Plusieurs mots attendus écrits en un seul (ou l'inverse).
      if (j < m && !punctG(j)) {
        for (var k = 2; k <= 4 && i + k <= n; k++) {
          final words = [for (var x = i; x < i + k; x++) exp[E[x]].text];
          if (words.any(isPunctuationToken)) break;
          final joined = words.join(' ');
          if (hyphenateNumerals(joined) == got[G[j]] && k > 1) {
            consider(k, 1, 0, rect: true);
          } else if (_letters(joined) == _letters(got[G[j]])) {
            consider(k, 1, 0.5);
          }
        }
      }
      if (i < n && !punct(i)) {
        for (var k = 2; k <= 3 && j + k <= m; k++) {
          final words = [for (var x = j; x < j + k; x++) got[G[x]]];
          if (words.any(isPunctuationToken)) break;
          if (_letters(words.join(' ')) == _letters(exp[E[i]].text)) consider(1, k, 0.5);
        }
      }
      cost[i][j] = best;
      choice[i][j] = pick;
    }
  }
  final out = <_Pair>[];
  var i = 0;
  var j = 0;
  while (i < n || j < m) {
    final (di, dj, _, rect) = choice[i][j]!;
    out.add(_Pair([for (var x = i; x < i + di; x++) E[x]], [for (var x = j; x < j + dj; x++) G[x]], rectified: rect));
    i += di;
    j += dj;
  }
  return out;
}

/// Corrige une dictée : chaque faute est repérée, classée et expliquée.
///
/// [countPunctuation] = faux si la ponctuation n'a pas été dictée : les erreurs
/// de ponctuation sont alors signalées sans compter comme fautes.
DictationCorrection correctDictation(Dictation d, String typed, {bool countPunctuation = true}) {
  final exp = tokenizeDictation(d.text);
  final got = dictationWords(normalizeTyped(typed));
  final steps = alignWords([for (final t in exp) t.text], got);

  final errors = <DictationError>[];
  final errorAt = <int, DictationError>{};
  final extrasBefore = <int, List<String>>{}; // index attendu → mots en trop placés avant
  var rectified = 0;

  void addExtra(String word, int beforeIndex) {
    final e = DictationError(
      kind: isPunctuationToken(word) ? DictationErrorKind.punctuation : DictationErrorKind.extra,
      expected: '',
      got: word,
      lesson: isPunctuationToken(word) ? 'm9l1' : null,
      explanation: isPunctuationToken(word) ? 'Pas de « $word » à cet endroit.' : 'Ce mot n\'est pas dans le texte.',
      counted: !isPunctuationToken(word) || countPunctuation,
    );
    errors.add(e);
    (extrasBefore[beforeIndex] ??= []).add(word);
  }

  var s = 0;
  while (s < steps.length) {
    final step = steps[s];
    if (step.op == AlignOp.match) {
      if (exp[step.expected!].text != got[step.got!]) rectified++;
      s++;
      continue;
    }
    // Zone sans correspondance : on la regroupe puis on apparie.
    final E = <int>[];
    final G = <int>[];
    while (s < steps.length && steps[s].op != AlignOp.match) {
      if (steps[s].op == AlignOp.missing) E.add(steps[s].expected!);
      if (steps[s].op == AlignOp.extra) G.add(steps[s].got!);
      s++;
    }
    final nextExpected = s < steps.length ? steps[s].expected! : exp.length;
    var cursor = E.isEmpty ? nextExpected : E.first;
    for (final p in _pairRegion(exp, got, E, G)) {
      if (p.e.isNotEmpty) cursor = p.e.first;
      if (p.rectified) {
        rectified++;
        continue;
      }
      if (p.e.isEmpty) {
        for (final j in p.g) {
          addExtra(got[j], cursor);
        }
        continue;
      }
      if (p.g.isEmpty) {
        final i = p.e.single;
        final note = d.noteFor(exp[i].text);
        final punct = exp[i].isPunctuation;
        final e = DictationError(
          kind: punct ? DictationErrorKind.punctuation : DictationErrorKind.missing,
          expected: exp[i].text,
          got: '',
          tokenIndex: i,
          lesson: punct ? 'm9l1' : note?.lesson,
          explanation: punct ? 'Il manque « ${exp[i].text} ».' : (note?.why ?? 'Mot oublié : relisez en suivant le texte entendu.'),
          counted: !punct || countPunctuation,
        );
        errors.add(e);
        errorAt[i] = e;
        cursor = i + 1;
        continue;
      }
      final gotText = p.g.map((j) => got[j]).join(' ');
      if (p.e.length == 1) {
        final i = p.e.single;
        final e = _classify(d, exp, i, gotText, countPunctuation: countPunctuation);
        errors.add(e);
        errorAt[i] = e;
      } else {
        // Plusieurs mots attendus écrits en un seul : une faute, sur le premier.
        final i = p.e.first;
        final expText = p.e.map((x) => exp[x].text).join(' ');
        final note = d.noteFor(exp[i].text);
        final e = DictationError(
          kind: DictationErrorKind.hyphen,
          expected: expText,
          got: gotText,
          tokenIndex: i,
          lesson: note?.lesson ?? 'm9l3',
          explanation: note?.why ?? 'Ces mots s\'écrivent séparément : « $expText ».',
        );
        errors.add(e);
        for (final x in p.e) {
          errorAt[x] = e;
        }
      }
      cursor = p.e.last + 1;
    }
  }

  // Texte corrigé, morceau par morceau, avec les espaces d'origine.
  final pieces = <CorrectionPiece>[];
  for (var i = 0; i <= exp.length; i++) {
    for (final w in extrasBefore[i] ?? const <String>[]) {
      final err = errors.firstWhere((e) => e.tokenIndex == null && e.got == w);
      pieces.add(CorrectionPiece(w, error: err, extra: true));
    }
    if (i == exp.length) break;
    final space = i == 0 ? '' : d.text.substring(exp[i - 1].end, exp[i].start);
    pieces.add(CorrectionPiece(exp[i].text, space: space, error: errorAt[i]));
  }

  errors.sort((a, b) => (a.tokenIndex ?? _pieceIndex(pieces, a)).compareTo(b.tokenIndex ?? _pieceIndex(pieces, b)));
  return DictationCorrection(
    dictation: d,
    tokens: exp,
    errors: errors,
    pieces: pieces,
    typed: typed,
    rectified: rectified,
  );
}

/// Position approximative (en mots attendus) d'un mot en trop, pour le tri.
int _pieceIndex(List<CorrectionPiece> pieces, DictationError e) {
  var expectedSeen = 0;
  for (final p in pieces) {
    if (identical(p.error, e)) return expectedSeen;
    if (!p.extra) expectedSeen++;
  }
  return expectedSeen;
}

// ───────────────────────── Niveau adaptatif ─────────────────────────

/// Nombre de fautes maximal pour réussir une dictée de ce niveau.
int passMarkFor(int level) => level >= 4 ? 2 : 1;

/// Fautes à partir desquelles la dictée est jugée trop difficile.
const int struggleFautes = 6;

/// Dictées réussies d'affilée pour passer au niveau suivant.
const int passesToLevelUp = 2;

/// Dictées très difficiles d'affilée pour redescendre d'un niveau.
const int strugglesToLevelDown = 2;

/// Niveau de départ conseillé, d'après l'examen blanc ou le diagnostic.
int suggestedDictationLevel(ProgressStore s) {
  final exam = s.examBest;
  if (exam != null) {
    if (exam >= 850) return 3;
    if (exam >= 650) return 2;
    return 1;
  }
  final diag = s.diagnostic;
  if (diag != null && diag.isNotEmpty) {
    final avg = diag.values.reduce((a, b) => a + b) / diag.length;
    if (avg >= 85) return 3;
    if (avg >= 60) return 2;
  }
  return 1;
}

/// Niveau actuel de l'utilisateur en dictée.
int currentDictationLevel(ProgressStore s) => s.dictationLevel ?? suggestedDictationLevel(s);

/// Variante jamais faite d'un modèle (au hasard), ou une variante au hasard.
Dictation freshVariant(ProgressStore s, DictationTemplate t, Random r) {
  for (var tries = 0; tries < 30; tries++) {
    final v = r.nextInt(t.variantCount);
    if (!s.dictationRecords.containsKey(t.variantId(v))) return t.build(v);
  }
  return t.build(r.nextInt(t.variantCount));
}

/// Nombre de dictées faites à partir d'un modèle.
int templateUses(ProgressStore s, DictationTemplate t) {
  final prefix = '$generatedPrefix${t.id}:';
  return s.dictationRecords.keys.where((k) => k.startsWith(prefix)).length;
}

/// Choisit la prochaine dictée : au niveau actuel, d'abord les textes rédigés
/// jamais faits, puis des variantes générées (modèle le moins pratiqué) ; avec
/// [targetTraps], le texte ou le modèle qui travaille le plus les règles que
/// l'utilisateur rate (niveaux voisins compris).
Dictation nextDictation(ProgressStore s, {bool targetTraps = false, Random? rng, int? level}) {
  final r = rng ?? Random();
  final lvl = level ?? currentDictationLevel(s);
  final last = s.dictationHistory.isEmpty ? null : s.dictationHistory.last.id;
  final lastTemplate = last == null ? null : templateOf(last)?.id;

  if (targetTraps && s.trapScores.isNotEmpty) {
    double bonus(int level) => level == lvl ? 1.2 : 1.0;
    final written = allDictations.where((d) => (d.level - lvl).abs() <= 1 && d.id != last).toList();
    double scoreWritten(Dictation d) {
      var sc = 0.0;
      for (final n in d.notes.values) {
        sc += s.trapScores[n.lesson] ?? 0;
      }
      final rec = s.dictationRecords[d.id];
      if (rec != null) sc *= rec.best <= passMarkFor(d.level) ? 0.5 : 0.8;
      return sc * bonus(d.level);
    }

    final templates = dictationTemplates.where((t) => (t.level - lvl).abs() <= 1 && t.id != lastTemplate).toList();
    double scoreTemplate(DictationTemplate t) {
      var sc = 0.0;
      t.lessonWeights.forEach((lesson, w) => sc += (s.trapScores[lesson] ?? 0) * w);
      return sc * bonus(t.level);
    }

    written.shuffle(r);
    written.sort((a, b) => scoreWritten(b).compareTo(scoreWritten(a)));
    templates.shuffle(r);
    templates.sort((a, b) => scoreTemplate(b).compareTo(scoreTemplate(a)));
    final bestWritten = written.isEmpty ? 0.0 : scoreWritten(written.first);
    final bestTemplate = templates.isEmpty ? 0.0 : scoreTemplate(templates.first);
    if (bestTemplate > bestWritten && bestTemplate > 0) return freshVariant(s, templates.first, r);
    if (bestWritten > 0) return written.first;
  }

  final fresh = dictationsOfLevel(lvl).where((d) => !s.dictationRecords.containsKey(d.id)).toList();
  if (fresh.isNotEmpty) return fresh[r.nextInt(fresh.length)];
  var templates = templatesOfLevel(lvl).where((t) => t.id != lastTemplate).toList();
  if (templates.isEmpty) templates = templatesOfLevel(lvl);
  templates.shuffle(r);
  templates.sort((a, b) => templateUses(s, a).compareTo(templateUses(s, b)));
  return freshVariant(s, templates.first, r);
}

/// Enregistre une dictée corrigée : niveau, pièges, carnet d'erreurs, XP.
Future<DictationOutcome> recordDictationResult(ProgressStore s, DictationCorrection c, {DateTime? now}) =>
    s.recordDictation(
      id: c.dictation.id,
      dictationLevelOfText: c.dictation.level,
      fautes: c.fautes,
      words: c.wordCount,
      passMark: passMarkFor(c.dictation.level),
      struggle: struggleFautes,
      passesToLevelUp: passesToLevelUp,
      strugglesToLevelDown: strugglesToLevelDown,
      startLevel: currentDictationLevel(s),
      maxLevel: dictationLevels.length,
      errorLessons: c.errorLessons,
      masteredLessons: c.masteredLessons,
      reviewKeys: c.reviewKeys,
      errorKinds: {for (final e in c.byKind) e.key.name: e.value},
      now: now,
    );

/// Message qui explique où en est l'utilisateur.
String levelProgressMessage(ProgressStore s) {
  final lvl = currentDictationLevel(s);
  final name = dictationLevel(lvl).name;
  if (s.dictationLevel == null) {
    return 'Niveau conseillé : $lvl — $name. Réussissez $passesToLevelUp dictées d\'affilée '
        '(${passMarkFor(lvl) == 1 ? '1 faute au plus' : '${passMarkFor(lvl)} fautes au plus'}) pour monter.';
  }
  if (lvl >= dictationLevels.length) {
    return 'Niveau maximal atteint. Visez le zéro faute sur toutes les dictées Expert.';
  }
  final left = passesToLevelUp - s.dictationPassStreak;
  return 'Encore $left dictée${left > 1 ? 's' : ''} réussie${left > 1 ? 's' : ''} '
      '(${passMarkFor(lvl) == 1 ? '1 faute au plus' : '${passMarkFor(lvl)} fautes au plus'}) pour passer au niveau ${lvl + 1}.';
}
