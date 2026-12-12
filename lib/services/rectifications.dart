/// Rectifications orthographiques de 1990.
///
/// Les graphies rectifiées (« connaitre », « évènement », « vingt-et-un »…)
/// sont admises par l'Éducation nationale et l'Académie française, au même
/// titre que les graphies traditionnelles. L'application enseigne
/// l'orthographe traditionnelle mais accepte les deux dans les réponses
/// écrites (saisie, dictée, copie).
///
/// Le principe est prudent : on n'accepte une variante que si elle est
/// certaine. Quelques graphies admises peuvent donc être refusées ; une
/// faute ne doit jamais être acceptée.
library;

/// Graphies dont la forme rectifiée ne se déduit pas d'une règle simple
/// (forme traditionnelle → forme rectifiée).
const Map<String, String> rectifiedWords = {
  'événement': 'évènement',
  'événements': 'évènements',
  'événementiel': 'évènementiel',
  'événementielle': 'évènementielle',
  'réglementaire': 'règlementaire',
  'réglementaires': 'règlementaires',
  'réglementation': 'règlementation',
  'réglementations': 'règlementations',
  'crémerie': 'crèmerie',
  'crémeries': 'crèmeries',
  'sécheresse': 'sècheresse',
  'sécheresses': 'sècheresses',
  'allégement': 'allègement',
  'allégements': 'allègements',
  'céleri': 'cèleri',
  'céleris': 'cèleris',
  'empiétement': 'empiètement',
  'empiétements': 'empiètements',
  'aiguë': 'aigüe',
  'aiguës': 'aigües',
  'ambiguë': 'ambigüe',
  'ambiguës': 'ambigües',
  'ambiguïté': 'ambigüité',
  'ambiguïtés': 'ambigüités',
  'contiguë': 'contigüe',
  'contiguës': 'contigües',
  'exiguë': 'exigüe',
  'exiguës': 'exigües',
  'exiguïté': 'exigüité',
  'ciguë': 'cigüe',
  'ciguës': 'cigües',
  'oignon': 'ognon',
  'oignons': 'ognons',
  'nénuphar': 'nénufar',
  'nénuphars': 'nénufars',
  'week-end': 'weekend',
  'week-ends': 'weekends',
  'porte-monnaie': 'portemonnaie',
  'pique-nique': 'piquenique',
  'pique-niques': 'piqueniques',
  'tire-bouchon': 'tirebouchon',
  'tire-bouchons': 'tirebouchons',
  'croque-monsieur': 'croquemonsieur',
  'chauve-souris': 'chauvesouris',
  'basket-ball': 'basketball',
  'base-ball': 'baseball',
  'extra-terrestre': 'extraterrestre',
  'extra-terrestres': 'extraterrestres',
  'contre-attaque': 'contrattaque',
  'contre-attaques': 'contrattaques',
  'mille-feuille': 'millefeuille',
  'mille-feuilles': 'millefeuilles',
  'haut-parleur': 'hautparleur',
  'haut-parleurs': 'hautparleurs',
  'passe-partout': 'passepartout',
  'arc-boutant': 'arcboutant',
  'arc-boutants': 'arcboutants',
  'joaillier': 'joailler',
  'joailliers': 'joaillers',
  'imbécillité': 'imbécilité',
  'combatif': 'combattif',
  'combatifs': 'combattifs',
  'combative': 'combattive',
  'combatives': 'combattives',
  'combativité': 'combattivité',
  'bonhomie': 'bonhommie',
  'boursoufler': 'boursouffler',
  'boursouflé': 'boursoufflé',
  'boursouflée': 'boursoufflée',
  'boursouflure': 'boursoufflure',
  'persifler': 'persiffler',
  'chariot': 'charriot',
  'chariots': 'charriots',
  'dentellière': 'dentelière',
  'dentellières': 'dentelières',
  "prud'homme": 'prudhomme',
  "prud'hommes": 'prudhommes',
  'eczéma': 'exéma',
  'levraut': 'levreau',
  'cuissot': 'cuisseau',
  'interpeller': 'interpeler',
};

/// Mots où l'accent circonflexe sur i ou u reste obligatoire : il distingue
/// deux mots (dû/du, sûr/sur, mûr/mur, jeûne/jeune, croît/croit) ou marque
/// une terminaison verbale (passé simple, subjonctif imparfait).
const Set<String> _circumflexKept = {
  'dû', 'mû', 'crû', 'crûs', 'crûe', 'crûes', 'recrû',
  'mûr', 'mûrs', 'mûre', 'mûres', 'mûrement', 'mûrir', 'mûri', 'mûrie',
  'sûr', 'sûrs', 'sûre', 'sûres', 'sûrement', 'sûreté',
  'jeûne', 'jeûnes',
  // Subjonctif imparfait (3e personne du singulier).
  'fût', 'eût', 'fît', 'dît', 'mît', 'vît', 'prît', 'vînt', 'tînt', 'pût',
  'sût', 'dût', 'lût', 'bût', 'plût', 'crût', 'voulût', 'connût', 'parût',
  'reçût', 'valût', 'mourût', 'courût', 'vécût', 'fallût',
};

/// Formes en -ît / -ût / -îtes / -îmes où l'accent tombe sans ambiguïté
/// (présent de l'indicatif, noms). Les autres formes ainsi terminées sont
/// en général des passés simples ou des subjonctifs imparfaits.
const Set<String> _circumflexFinalAllowed = {
  'connaît', 'reconnaît', 'méconnaît', 'paraît', 'apparaît', 'disparaît',
  'comparaît', 'transparaît', 'reparaît', 'naît', 'renaît', 'plaît',
  'déplaît', 'complaît', 'gît', 'goût', 'goûts', 'coût', 'coûts', 'août',
  'ragoût', 'ragoûts', 'dégoût', 'dégoûts', 'surcoût', 'surcoûts',
  'boîtes', 'gîtes', 'faîtes', 'abîmes', 'emboîtes', 'déboîtes',
};

final RegExp _finalCircumflex =
    RegExp(r'(ît|ût|înt|îtes|ûtes|îmes|ûmes|întes|înmes)s?$');

/// Variante sans accent circonflexe sur i et u, ou `null` si l'accent est
/// obligatoire (ou absent).
String? _withoutCircumflex(String word) {
  if (!RegExp('[îûÎÛ]').hasMatch(word)) return null;
  final w = _lowerFirst(word);
  if (_circumflexKept.contains(w)) return null;
  if (w.contains('croî') || w.startsWith('crû')) return null;
  if (_finalCircumflex.hasMatch(w) && !_circumflexFinalAllowed.contains(w)) {
    return null;
  }
  return word
      .replaceAll('î', 'i')
      .replaceAll('û', 'u')
      .replaceAll('Î', 'I')
      .replaceAll('Û', 'U');
}

const _consonants = 'bcdfghjklmnpqrstvwxzç';

/// Futur et conditionnel des verbes comme « céder » : il cèdera, je
/// préfèrerais (au lieu de il cédera, je préférerais).
final RegExp _futureAccent = RegExp(
    '^(.*)é([$_consonants]+)er(ai|as|a|ons|ez|ont|ais|ait|ions|iez|aient)\$');

String? _futureVariant(String word) {
  final m = _futureAccent.firstMatch(word);
  if (m == null) return null;
  return '${m[1]}è${m[2]}er${m[3]}';
}

String _lowerFirst(String s) =>
    s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

bool _startsUpper(String s) =>
    s.isNotEmpty && s[0] != s[0].toLowerCase();

String _restoreCase(String model, String s) =>
    _startsUpper(model) && s.isNotEmpty ? s[0].toUpperCase() + s.substring(1) : s;

/// Graphies rectifiées admises pour un mot (sans ponctuation autour).
/// L'ensemble ne contient pas le mot lui-même.
Set<String> rectifiedVariants(String word) {
  final out = <String>{};
  if (word.isEmpty) return out;
  final dict = rectifiedWords[_lowerFirst(word)];
  if (dict != null) out.add(_restoreCase(word, dict));

  // Élision : l'événement, qu'il connaît…
  final apostrophe = word.indexOf("'");
  if (apostrophe > 0 && apostrophe < word.length - 1 && dict == null) {
    final head = word.substring(0, apostrophe + 1);
    for (final v in rectifiedVariants(word.substring(apostrophe + 1))) {
      out.add('$head$v');
    }
  }

  // Mots composés : chaque élément peut être rectifié (connaît-il).
  if (word.contains('-') && dict == null) {
    final parts = word.split('-');
    var combos = <String>[''];
    for (var i = 0; i < parts.length; i++) {
      final options = {parts[i], ...rectifiedVariants(parts[i])};
      combos = [
        for (final c in combos)
          for (final o in options) i == 0 ? o : '$c-$o',
      ];
      if (combos.length > 64) break;
    }
    out.addAll(combos);
  }

  final base = {word, ...out};
  for (final w in base.toList()) {
    if (_futureVariant(w) case final v?) base.add(v);
  }
  for (final w in base.toList()) {
    if (_withoutCircumflex(w) case final v?) base.add(v);
  }
  out.addAll(base);
  out.remove(word);
  return out;
}

const Set<String> _numerals = {
  'un', 'une', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit',
  'neuf', 'dix', 'onze', 'douze', 'treize', 'quatorze', 'quinze', 'seize',
  'vingt', 'vingts', 'trente', 'quarante', 'cinquante', 'soixante', 'cent',
  'cents', 'mille',
};

const Set<String> _tens = {
  'vingt', 'trente', 'quarante', 'cinquante', 'soixante',
};

final RegExp _edges = RegExp(r'^([«"(\[]*)(.*?)([.,;:!?»")\]…]*)$');

/// Découpe un mot de texte en (ponctuation avant, mot, ponctuation après).
(String, String, String) splitPunctuation(String token) {
  final m = _edges.firstMatch(token)!;
  return (m[1]!, m[2]!, m[3]!);
}

bool _isNumeralWord(String core) {
  if (core.isEmpty) return false;
  return core.toLowerCase().split('-').every(_numerals.contains);
}

/// Écrit les nombres en toutes lettres avec des traits d'union partout,
/// comme le proposent les rectifications : « vingt et un » → « vingt-et-un »,
/// « deux cents » → « deux-cents ».
String hyphenateNumerals(String text) {
  final tokens = text.split(' ');
  final out = <String>[];
  var i = 0;
  while (i < tokens.length) {
    final (pre, core, post) = splitPunctuation(tokens[i]);
    if (!_isNumeralWord(core) || post.isNotEmpty) {
      out.add(tokens[i]);
      i++;
      continue;
    }
    final run = <String>[core];
    var last = post;
    var j = i + 1;
    while (j < tokens.length) {
      final (p, c, s) = splitPunctuation(tokens[j]);
      if (p.isNotEmpty) break;
      if (c == 'et' &&
          _tens.contains(run.last.toLowerCase().split('-').last) &&
          j + 1 < tokens.length) {
        final (p2, c2, s2) = splitPunctuation(tokens[j + 1]);
        final next = c2.toLowerCase().split('-').first;
        if (p2.isEmpty && (next == 'un' || next == 'une' || next == 'onze')) {
          run.addAll(['et', c2]);
          last = s2;
          j += 2;
          if (s2.isNotEmpty) break;
          continue;
        }
        break;
      }
      if (!_isNumeralWord(c)) break;
      run.add(c);
      last = s;
      j++;
      if (s.isNotEmpty) break;
    }
    out.add(run.length > 1 ? '$pre${run.join('-')}$last' : tokens[i]);
    i = run.length > 1 ? j : i + 1;
  }
  return out.join(' ');
}

/// Vrai si [got] est [expected] ou l'une de ses graphies rectifiées
/// (mot de texte, ponctuation comprise).
bool tokenMatches(String expected, String got) {
  if (expected == got) return true;
  final (pe, ce, se) = splitPunctuation(expected);
  final (pg, cg, sg) = splitPunctuation(got);
  if (pe != pg || se != sg) return false;
  return rectifiedVariants(ce).contains(cg);
}

/// Vrai si [input] est [expected] écrit avec des graphies rectifiées
/// de 1990 (les deux textes doivent déjà être normalisés). Renvoie faux si
/// les textes sont identiques.
bool isRectifiedSpelling(String expected, String input) {
  if (expected == input) return false;
  final candidates = {expected, hyphenateNumerals(expected)};
  final got = input.split(' ');
  for (final c in candidates) {
    if (c == input) return true;
    final want = c.split(' ');
    if (want.length != got.length) continue;
    var ok = true;
    for (var i = 0; i < want.length && ok; i++) {
      ok = tokenMatches(want[i], got[i]);
    }
    if (ok) return true;
  }
  return false;
}
