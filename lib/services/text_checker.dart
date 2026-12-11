// Assistant de rédaction hors ligne : détecte les fautes les plus fréquentes
// grâce à des règles (typographie, accents, homophones courants, pléonasmes…).
//
// Ce n'est pas un correcteur grammatical complet : il signale des *suspects*
// à vérifier, avec une explication, pour apprendre en se relisant.

enum IssueKind { typographie, orthographe, grammaire, style }

extension IssueKindLabel on IssueKind {
  String get label => switch (this) {
        IssueKind.typographie => 'Typographie',
        IssueKind.orthographe => 'Orthographe',
        IssueKind.grammaire => 'Grammaire',
        IssueKind.style => 'Style',
      };
}

class TextIssue {
  const TextIssue({
    required this.start,
    required this.end,
    required this.original,
    required this.suggestion,
    required this.message,
    required this.kind,
    this.certain = true,
    this.alternatives = const [],
    this.source,
  });

  final int start;
  final int end;
  final String original;

  /// Texte proposé en remplacement (peut être vide = supprimer).
  final String suggestion;
  final String message;
  final IssueKind kind;

  /// false = simple suspicion à vérifier.
  final bool certain;

  /// Autres corrections possibles (proposées par le correcteur en ligne).
  final List<String> alternatives;

  /// Origine du signalement : null = règles intégrées, sinon nom du service.
  final String? source;

  bool get online => source != null;

  TextIssue copyWith({int? start, int? end, String? suggestion}) => TextIssue(
        start: start ?? this.start,
        end: end ?? this.end,
        original: original,
        suggestion: suggestion ?? this.suggestion,
        message: message,
        kind: kind,
        certain: certain,
        alternatives: alternatives,
        source: source,
      );

  @override
  String toString() => '$original → $suggestion ($message)';
}

class TextStats {
  const TextStats({required this.words, required this.sentences, required this.longestSentence, required this.characters});
  final int words;
  final int sentences;
  final int longestSentence;
  final int characters;

  /// Temps de lecture approximatif en secondes (200 mots/minute).
  int get readingSeconds => (words / 200 * 60).round();
}

// Frontière de mot compatible Unicode (\b est limité à l'ASCII en Dart).
const _b0 = r'(?<![\p{L}\p{N}_])';
const _b1 = r'(?![\p{L}\p{N}_])';

RegExp _re(String pattern, {bool ci = true}) => RegExp(pattern, unicode: true, caseSensitive: !ci);

class _Rule {
  _Rule(this.pattern, this.replace, this.message, this.kind, {this.certain = true});
  final RegExp pattern;

  /// Calcule le remplacement à partir de la correspondance.
  final String Function(Match m) replace;
  final String message;
  final IssueKind kind;
  final bool certain;
}

String _keepCase(String original, String replacement) {
  if (original.isNotEmpty &&
      replacement.isNotEmpty &&
      original[0] == original[0].toUpperCase() &&
      original[0] != original[0].toLowerCase()) {
    return replacement[0].toUpperCase() + replacement.substring(1);
  }
  return replacement;
}

_Rule _fixed(String wrong, String right, String message, IssueKind kind, {bool certain = true}) =>
    _Rule(_re('$_b0$wrong$_b1'), (m) => _keepCase(m[0]!, right), message, kind, certain: certain);

/// Pléonasme « verbe + complément redondant » : on garde le verbe (conjugué ou non).
_Rule _pleonasm(String stem, String redundant, String infinitive) => _Rule(
      _re('$_b0($stem\\p{L}*)\\s+${redundant.replaceAll(' ', '\\s+')}$_b1'),
      (m) => m[1]!,
      'Pléonasme : « $infinitive » contient déjà l\'idée de « $redundant ».',
      IssueKind.style,
    );

/// Mots courants écrits sans accent (erreur fréquente au clavier).
const Map<String, String> _missingAccents = {
  'apres': 'après', 'deja': 'déjà', 'tres': 'très', 'meme': 'même', 'voila': 'voilà',
  'etre': 'être', 'ecole': 'école', 'eleve': 'élève', 'francais': 'français', 'probleme': 'problème',
  'systeme': 'système', 'theatre': 'théâtre', 'hopital': 'hôpital', 'foret': 'forêt',
  'premiere': 'première', 'derniere': 'dernière', 'plutot': 'plutôt', 'bientot': 'bientôt',
  'generalement': 'généralement', 'reponse': 'réponse', 'desole': 'désolé',
  'telephone': 'téléphone', 'cafe': 'café', 'ecrire': 'écrire', 'egalement': 'également',
  'evidemment': 'évidemment', 'different': 'différent', 'interessant': 'intéressant',
  'quelqu un': "quelqu'un",
};

final List<_Rule> _phraseRules = [
  _fixed('sa va', 'ça va', '« sa » (possessif) ne convient pas ici : on écrit « ça va » (= cela va).', IssueKind.orthographe),
  _fixed('sa fait', 'ça fait', '« ça fait » = « cela fait ». « sa » est un possessif.', IssueKind.orthographe, certain: false),
  _fixed('malgré que', 'bien que', '« Malgré que » est à éviter à l\'écrit soigné : préférez « bien que » ou « quoique ».', IssueKind.style, certain: false),
  _fixed('voir même', 'voire', '« voire » (= et même). « voir » est un verbe. Évitez aussi « voire même ».', IssueKind.orthographe),
  _fixed('voire même', 'voire', '« Voire même » est un pléonasme : « voire » signifie déjà « et même ».', IssueKind.style),
  _fixed('au jour d\'aujourd\'hui', 'aujourd\'hui', 'Pléonasme : « aujourd\'hui » contient déjà « au jour d\'hui ».', IssueKind.style),
  _fixed('pallier à', 'pallier', '« Pallier » est transitif direct : pallier un problème.', IssueKind.grammaire),
  // Pléonasmes avec le verbe conjugué : « il est monté en haut », « ils sortent dehors »…
  _pleonasm('mont', 'en haut', 'monter'),
  _pleonasm('descend', 'en bas', 'descendre'),
  _pleonasm('sort', 'dehors', 'sortir'),
  _pleonasm('entr', 'dedans', 'entrer'),
  _pleonasm('recul', 'en arrière', 'reculer'),
  _fixed('puis ensuite', 'puis', 'Pléonasme : « puis » et « ensuite » ont le même sens.', IssueKind.style),
  _fixed('se réunir ensemble', 'se réunir', 'Pléonasme : se réunir implique d\'être ensemble.', IssueKind.style),
  _fixed('collaborer ensemble', 'collaborer', 'Pléonasme : collaborer implique d\'être plusieurs.', IssueKind.style),
  _fixed('prévoir d\'avance', 'prévoir', 'Pléonasme : prévoir, c\'est voir à l\'avance.', IssueKind.style),
  _fixed('tout a fait', 'tout à fait', 'Locution : « tout à fait » (préposition « à »).', IssueKind.orthographe),
  _fixed('quelque soit', 'quel que soit', 'En trois mots : « quel que soit » (quel s\'accorde).', IssueKind.orthographe),
  _fixed('quelques soit', 'quel que soit', 'En trois mots : « quel que soit ».', IssueKind.orthographe),
  _fixed('quand à', 'quant à', '« Quant à » = en ce qui concerne.', IssueKind.orthographe),
  _fixed('c\'est a dire', 'c\'est-à-dire', 'Locution : « c\'est-à-dire » (traits d\'union, accent grave).', IssueKind.orthographe),
  _fixed('c\'est à dire', 'c\'est-à-dire', 'Locution : « c\'est-à-dire » (avec traits d\'union).', IssueKind.orthographe),
  _fixed('tous le monde', 'tout le monde', '« tout le monde » : « tout » reste au singulier.', IssueKind.grammaire),
  _fixed('toute le monde', 'tout le monde', '« tout le monde » : « tout » reste au masculin singulier.', IssueKind.grammaire),
  _fixed('parmis', 'parmi', '« parmi » ne prend jamais de « s ».', IssueKind.orthographe),
  _fixed('aujourdhui', 'aujourd\'hui', '« aujourd\'hui » s\'écrit avec une apostrophe.', IssueKind.orthographe),
  _fixed('aujourd hui', 'aujourd\'hui', '« aujourd\'hui » s\'écrit avec une apostrophe.', IssueKind.orthographe),
  _fixed('peut etre', 'peut-être', 'L\'adverbe s\'écrit « peut-être » (trait d\'union, accent circonflexe). Si c\'est le verbe : « il peut être ».', IssueKind.orthographe, certain: false),
  _fixed('peut être', 'peut-être', 'Si c\'est l\'adverbe (= « sans doute »), écrivez « peut-être ». Si c\'est le verbe (« il peut être là »), ne changez rien.', IssueKind.orthographe, certain: false),
  _fixed('de suite', 'tout de suite', '« de suite » = à la suite (trois jours de suite). Pour « immédiatement » : « tout de suite ».', IssueKind.grammaire, certain: false),
  _fixed('d\'avantage', 'davantage', '« davantage » (= plus) s\'écrit en un mot ; « d\'avantage » = « de l\'avantage ».', IssueKind.orthographe, certain: false),
  _fixed('au final', 'finalement', 'Tournure critiquée : préférez « finalement » ou « en définitive ».', IssueKind.style, certain: false),
  _fixed('suite à', 'à la suite de', 'Tournure critiquée : préférez « à la suite de » ou « après ».', IssueKind.style, certain: false),
  _fixed('infractus', 'infarctus', 'Orthographe : « infarctus ».', IssueKind.orthographe),
  _fixed('par contre', 'en revanche', 'Familier à l\'écrit soutenu : préférez « en revanche ».', IssueKind.style, certain: false),
  _fixed('vous faisez', 'vous faites', 'Exception : « vous faites ».', IssueKind.grammaire),
  _fixed('vous disez', 'vous dites', 'Exception : « vous dites ».', IssueKind.grammaire),
  _fixed('vous etes', 'vous êtes', 'Exception : « vous êtes ».', IssueKind.grammaire),
  _fixed('si j\'aurais', 'si j\'avais', 'Après « si », jamais de conditionnel : « si j\'avais ».', IssueKind.grammaire),
  _fixed('si tu aurais', 'si tu avais', 'Après « si », jamais de conditionnel : « si tu avais ».', IssueKind.grammaire),
  _fixed('si il', 's\'il', 'Élision obligatoire : « s\'il ».', IssueKind.orthographe),
  _fixed('si ils', 's\'ils', 'Élision obligatoire : « s\'ils ».', IssueKind.orthographe),
];

// ils/elles + verbe au singulier.
final _pluralSubject = _re('$_b0(ils|elles)\\s+(est|a|va|fait|peut|doit|veut|sait|dit|vient)$_b1');
const Map<String, String> _pluralVerbs = {
  'est': 'sont', 'a': 'ont', 'va': 'vont', 'fait': 'font', 'peut': 'peuvent', 'doit': 'doivent',
  'veut': 'veulent', 'sait': 'savent', 'dit': 'disent', 'vient': 'viennent',
};

// ils on / ils son / elles on...
final _onOntRule = _re('$_b0(ils|elles)\\s+(on|son)$_b1');

// Auxiliaire + infinitif à la place du participe passé : « il a manger ».
final _auxInf = _re('$_b0(ai|as|a|avons|avez|ont|suis|es|est|sommes|êtes|sont)\\s+(\\p{L}+er)$_b1');
const Set<String> _erNotVerbs = {
  'premier', 'dernier', 'léger', 'cher', 'fier', 'entier', 'ouvrier', 'étranger', 'boulanger', 'berger',
  'danger', 'cuisinier', 'passager', 'hier', 'mer', 'fer', 'hiver', 'enfer', 'amer', 'régulier', 'singulier',
  'particulier', 'financier', 'volontier', 'plancher', 'boucher', 'rocher', 'clocher', 'fermier', 'pompier',
  'sanglier', 'papier', 'quartier', 'métier', 'escalier', 'collier', 'soulier', 'cahier', 'panier', 'foyer',
  'loyer', 'super', 'hyper', 'poker', 'joker', 'boxer', 'mixer', 'laser', 'cancer', 'tiers',
};

// Infinitif attendu : « il faut mangé », « pour mangé », « sans mangé ».
final _needInf = _re(
    '$_b0(pour|sans|va|vais|vas|vont|allons|allez|peut|peux|peuvent|pouvons|pouvez|doit|doivent|devons|devez|veut|veux|veulent|voulons|voulez|faut)\\s+(\\p{L}+é)$_b1');
const Set<String> _eNouns = {
  'été', 'café', 'thé', 'comité', 'clé', 'pré', 'gré', 'bébé', 'côté', 'qualité', 'santé', 'beauté',
  'liberté', 'société', 'vérité', 'cité', 'activité', 'égalité', 'fierté', 'moitié', 'pitié', 'amitié',
  'musée', 'idée', 'armée', 'année', 'journée', 'soirée', 'matinée', 'entrée', 'durée', 'purée', 'fée',
};

final _doubleSpace = _re('[ \\t]{2,}');
final _spaceBeforeComma = _re('[ \\t\u00A0\u202F]+(?=[,.](?!\\.))');
final _missingSpaceBeforeDouble = RegExp('(?<=[\\p{L}\\p{N}\\)»"])([?!;])(?=\\s|\$)', unicode: true);
final _missingSpaceBeforeColon = RegExp('(?<=\\p{L})(:)(?=\\s)', unicode: true);
final _missingSpaceAfter = RegExp('(?<=[\\p{L}])([,;])(?=\\p{L})', unicode: true);
final _missingSpaceAfterDot = RegExp('(?<=\\p{Ll}{3})(\\.)(?=\\p{Lu})', unicode: true);
final _lowerAfterDot = RegExp('(?<=\\p{L}{4}[.!?])([ \\t]+)(\\p{Ll})', unicode: true);
final _repeated = _re('$_b0(\\p{L}+)(\\s+)\\1$_b1');
const Set<String> _legitDouble = {'nous', 'vous', 'ça', 'bien', 'très', 'tout', 'peu', 'plus', 'moins', 'si', 'non', 'oui'};
final _bareCa = _re('${_b0}ca$_b1');
final _aVille = _re(
    '${_b0}a\\s+(Paris|Lyon|Marseille|Bordeaux|Lille|Nantes|Toulouse|Nice|Strasbourg|Rennes|Montréal|Bruxelles|Genève|bientôt|demain|midi|minuit|peine|présent|propos)$_b1');

List<TextIssue> checkText(String text) {
  final issues = <TextIssue>[];

  void add(Match m, String suggestion, String message, IssueKind kind, {bool certain = true, int? start, int? end}) {
    issues.add(TextIssue(
      start: start ?? m.start,
      end: end ?? m.end,
      original: text.substring(start ?? m.start, end ?? m.end),
      suggestion: suggestion,
      message: message,
      kind: kind,
      certain: certain,
    ));
  }

  // 1. Règles de locutions.
  for (final r in _phraseRules) {
    for (final m in r.pattern.allMatches(text)) {
      final rep = r.replace(m);
      if (rep == m[0]) continue;
      add(m, rep, r.message, r.kind, certain: r.certain);
    }
  }

  // 2. Accents oubliés.
  for (final e in _missingAccents.entries) {
    final re = _re('$_b0${RegExp.escape(e.key)}$_b1');
    for (final m in re.allMatches(text)) {
      add(m, _keepCase(m[0]!, e.value), 'Accent manquant : « ${e.value} ».', IssueKind.orthographe);
    }
  }
  for (final m in _bareCa.allMatches(text)) {
    // « ca » seul n'existe pas en français courant (sauf abréviation « ca. »).
    if (m.end < text.length && text[m.end] == '.') continue;
    add(m, _keepCase(m[0]!, 'ça'), '« ça » prend une cédille.', IssueKind.orthographe);
  }

  // 3. à/a devant des lieux ou expressions typiques.
  for (final m in _aVille.allMatches(text)) {
    add(m, _keepCase(m[0]!, 'à${m[0]!.substring(1)}'), 'Préposition : « à » avec accent grave (à + lieu/moment).', IssueKind.orthographe);
  }

  // 4. ils/elles + singulier.
  for (final m in _pluralSubject.allMatches(text)) {
    final fixed = '${m[1]} ${_pluralVerbs[m[2]!.toLowerCase()]}';
    add(m, fixed, 'Le sujet « ${m[1]} » est pluriel : le verbe doit l\'être aussi.', IssueKind.grammaire);
  }
  for (final m in _onOntRule.allMatches(text)) {
    final v = m[2]!.toLowerCase() == 'on' ? 'ont' : 'sont';
    add(m, '${m[1]} $v', 'Avec « ${m[1]} », on écrit « $v » (verbe ${v == 'ont' ? 'avoir' : 'être'}).', IssueKind.grammaire);
  }

  // 5. Infinitif / participe.
  for (final m in _auxInf.allMatches(text)) {
    final inf = m[2]!.toLowerCase();
    if (_erNotVerbs.contains(inf)) continue;
    final aux = m[1]!.toLowerCase();
    // « il a manger » : participe attendu. On évite « a » + verbe en -er sans doute : on signale en suspicion.
    final pp = '${m[2]!.substring(0, m[2]!.length - 2)}é';
    add(m, '${m[1]} $pp', 'Après « $aux », on attend un participe passé (-é) et non l\'infinitif (-er). Test : remplacez par « vendu ».',
        IssueKind.grammaire, certain: false);
  }
  for (final m in _needInf.allMatches(text)) {
    final pp = m[2]!.toLowerCase();
    if (_eNouns.contains(pp)) continue;
    final inf = '${m[2]!.substring(0, m[2]!.length - 1)}er';
    add(m, '${m[1]} $inf', 'Après « ${m[1]} », on attend l\'infinitif (-er) et non le participe (-é). Test : remplacez par « vendre ».',
        IssueKind.grammaire, certain: false);
  }

  // 6. Typographie.
  for (final m in _doubleSpace.allMatches(text)) {
    add(m, ' ', 'Espaces multiples : une seule espace suffit.', IssueKind.typographie);
  }
  for (final m in _spaceBeforeComma.allMatches(text)) {
    add(m, '', 'Pas d\'espace avant une virgule ou un point.', IssueKind.typographie);
  }
  for (final m in _missingSpaceBeforeDouble.allMatches(text)) {
    add(m, '\u202F${m[1]}', 'En français, une espace (insécable) précède ? ! ;', IssueKind.typographie);
  }
  for (final m in _missingSpaceBeforeColon.allMatches(text)) {
    add(m, '\u00A0:', 'En français, une espace (insécable) précède les deux-points.', IssueKind.typographie);
  }
  for (final m in _missingSpaceAfter.allMatches(text)) {
    add(m, '${m[1]} ', 'Il faut une espace après la virgule ou le point-virgule.', IssueKind.typographie);
  }
  for (final m in _missingSpaceAfterDot.allMatches(text)) {
    add(m, '. ', 'Il faut une espace après le point.', IssueKind.typographie);
  }
  for (final m in _lowerAfterDot.allMatches(text)) {
    add(m, m[2]!.toUpperCase(), 'Une phrase commence par une majuscule.', IssueKind.typographie,
        start: m.start + m[1]!.length, end: m.end);
  }
  for (final m in _repeated.allMatches(text)) {
    final w = m[1]!.toLowerCase();
    if (_legitDouble.contains(w)) continue;
    add(m, m[1]!, 'Mot répété : « ${m[1]} ». Oubli ou doublon ?', IssueKind.style, certain: false);
  }

  // 7. Phrases trop longues.
  for (final s in _sentenceSpans(text)) {
    final words = _wordCount(text.substring(s.$1, s.$2));
    if (words > 40) {
      issues.add(TextIssue(
        start: s.$1,
        end: s.$2,
        original: text.substring(s.$1, s.$2),
        suggestion: text.substring(s.$1, s.$2),
        message: 'Phrase de $words mots : envisagez de la couper pour faciliter la relecture.',
        kind: IssueKind.style,
        certain: false,
      ));
    }
  }

  // Dédoublonnage (même zone, même suggestion) et tri par position.
  final seen = <String>{};
  final unique = <TextIssue>[];
  issues.sort((a, b) => a.start != b.start ? a.start.compareTo(b.start) : a.end.compareTo(b.end));
  for (final i in issues) {
    final k = '${i.start}-${i.end}-${i.suggestion}';
    if (seen.add(k)) unique.add(i);
  }
  return unique;
}

/// Applique une correction (en remplaçant exactement la zone signalée).
String applyIssue(String text, TextIssue issue) =>
    text.replaceRange(issue.start, issue.end, issue.suggestion);

/// Applique toutes les corrections « certaines » sans chevauchement (de la fin vers le début).
String applyAllCertain(String text, List<TextIssue> issues) {
  final sorted = issues.where((i) => i.certain && i.original != i.suggestion).toList()
    ..sort((a, b) => b.start.compareTo(a.start));
  var out = text;
  var limit = text.length + 1;
  for (final i in sorted) {
    if (i.end <= limit && i.original != i.suggestion) {
      out = out.replaceRange(i.start, i.end, i.suggestion);
      limit = i.start;
    }
  }
  return out;
}

int _wordCount(String s) => RegExp(r"[\p{L}\p{N}'’-]+", unicode: true).allMatches(s).length;

List<(int, int)> _sentenceSpans(String text) {
  final spans = <(int, int)>[];
  var start = 0;
  for (final m in RegExp(r'[.!?…]+(\s+|$)').allMatches(text)) {
    spans.add((start, m.end));
    start = m.end;
  }
  if (start < text.length) spans.add((start, text.length));
  return spans.where((s) => text.substring(s.$1, s.$2).trim().isNotEmpty).toList();
}

TextStats computeStats(String text) {
  final spans = _sentenceSpans(text);
  var longest = 0;
  for (final s in spans) {
    final c = _wordCount(text.substring(s.$1, s.$2));
    if (c > longest) longest = c;
  }
  return TextStats(
    words: _wordCount(text),
    sentences: spans.length,
    longestSentence: longest,
    characters: text.length,
  );
}
