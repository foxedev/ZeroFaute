// Exercices générés : des phrases construites à partir de modèles (sujets,
// verbes, noms et adjectifs variables). On ne peut pas apprendre les réponses
// par cœur : il faut appliquer la règle.
//
// Chaque générateur est rattaché à une leçon du parcours (pour « Mes pièges »).

import 'dart:math';

import '../models/exercise.dart';
import '../models/session_item.dart';

class Generator {
  const Generator({
    required this.id,
    required this.title,
    required this.description,
    required this.lessonId,
    required this.make,
  });
  final String id;
  final String title;
  final String description;

  /// Leçon du parcours qui enseigne la règle.
  final String lessonId;
  final Exercise Function(Random r) make;
}

T _pick<T>(Random r, List<T> list) => list[r.nextInt(list.length)];

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String _genre(bool fem, bool plural) => '${fem ? 'féminin' : 'masculin'} ${plural ? 'pluriel' : 'singulier'}';

/// Accorde un participe passé (ou un adjectif régulier) : +e au féminin, +s au pluriel
/// (sauf s'il se termine déjà par s ou x).
String agree(String base, {required bool fem, required bool plural}) {
  var out = fem ? '${base}e' : base;
  if (plural && !(out.endsWith('s') || out.endsWith('x'))) out = '${out}s';
  return out;
}

// ─── 1. Accord sujet-verbe ────────────────────────────────────────────────

class _Subject {
  const _Subject(this.text, this.person, this.why);
  final String text;
  final int person;
  final String why;
}

const _svSubjects = [
  _Subject('Les enfants de ma voisine', 5, '« les enfants » (et non « ma voisine »)'),
  _Subject('Le directeur des ventes', 2, '« le directeur » (et non « des ventes »)'),
  _Subject('Les amis de mon frère', 5, '« les amis » (et non « mon frère »)'),
  _Subject('Mon frère et moi', 3, '« mon frère et moi », qui équivaut à « nous »'),
  _Subject('Ta sœur et toi', 4, '« ta sœur et toi », qui équivaut à « vous »'),
  _Subject('Chacun de nos clients', 2, '« chacun », toujours singulier'),
  _Subject('Les élèves de cette classe', 5, '« les élèves »'),
  _Subject('C\'est toi qui', 1, '« qui », qui reprend « toi » (2e personne)'),
  _Subject('C\'est moi qui', 0, '« qui », qui reprend « moi » (1re personne)'),
  _Subject('Vous et vos collègues', 4, '« vous et vos collègues », qui équivaut à « vous »'),
  _Subject('Le responsable des achats', 2, '« le responsable »'),
  _Subject('Les clients du magasin', 5, '« les clients »'),
  _Subject('Les parents d\'Émilie', 5, '« les parents »'),
  _Subject('Paul et Julie', 5, '« Paul et Julie », qui équivaut à « ils »'),
  _Subject('La sœur de mes voisins', 2, '« la sœur » (et non « mes voisins »)'),
];

class _Verb {
  const _Verb(this.infinitive, this.forms, this.complement, {this.alt = const {}});
  final String infinitive;
  final List<String> forms;
  final String complement;

  /// Graphies également admises (rectifications de 1990), par personne.
  final Map<int, String> alt;
}

final _svVerbs = [
  _Verb('travailler', 'travaille,travailles,travaille,travaillons,travaillez,travaillent'.split(','), 'tard le soir'),
  _Verb('finir', 'finis,finis,finit,finissons,finissez,finissent'.split(','), 'le travail avant midi'),
  _Verb('choisir', 'choisis,choisis,choisit,choisissons,choisissez,choisissent'.split(','), 'toujours le même menu'),
  _Verb('prendre', 'prends,prends,prend,prenons,prenez,prennent'.split(','), 'le train de huit heures'),
  _Verb('faire', 'fais,fais,fait,faisons,faites,font'.split(','), 'beaucoup d\'efforts'),
  _Verb('vouloir', 'veux,veux,veut,voulons,voulez,veulent'.split(','), 'partir plus tôt'),
  _Verb('pouvoir', 'peux,peux,peut,pouvons,pouvez,peuvent'.split(','), 'venir demain'),
  _Verb('aller', 'vais,vas,va,allons,allez,vont'.split(','), 'au bureau à pied'),
  _Verb('appeler', 'appelle,appelles,appelle,appelons,appelez,appellent'.split(','), 'le service client'),
  _Verb('envoyer', 'envoie,envoies,envoie,envoyons,envoyez,envoient'.split(','), 'le dossier ce soir'),
  _Verb('manger', 'mange,manges,mange,mangeons,mangez,mangent'.split(','), 'à la cantine'),
  _Verb('commencer', 'commence,commences,commence,commençons,commencez,commencent'.split(','), 'à huit heures'),
  _Verb('répondre', 'réponds,réponds,répond,répondons,répondez,répondent'.split(','), 'aux courriels'),
  _Verb('dire', 'dis,dis,dit,disons,dites,disent'.split(','), 'toujours la vérité'),
  _Verb('connaître', 'connais,connais,connaît,connaissons,connaissez,connaissent'.split(','), 'bien la région',
      alt: {2: 'connait'}),
];

const _personLabels = [
  '1re personne du singulier (comme « je »)',
  '2e personne du singulier (comme « tu »)',
  '3e personne du singulier (comme « il »)',
  '1re personne du pluriel (comme « nous »)',
  '2e personne du pluriel (comme « vous »)',
  '3e personne du pluriel (comme « ils »)',
];

Exercise _subjectVerb(Random r) {
  final s = _pick(r, _svSubjects);
  final v = _pick(r, _svVerbs);
  final form = v.forms[s.person];
  return Exercise.typed(
    '${s.text} ___ ${v.complement}. (${v.infinitive}, présent)',
    [form, if (v.alt[s.person] != null) v.alt[s.person]!],
    'Le sujet est ${s.why} : ${_personLabels[s.person]} → $form.',
  );
}

// ─── 2. Participe passé avec être ─────────────────────────────────────────

class _Person {
  const _Person(this.text, this.fem, this.plural, {this.note});
  final String text;
  final bool fem;
  final bool plural;
  final String? note;
}

const _etreSubjects = [
  _Person('Mes sœurs', true, true),
  _Person('Nos invités', false, true),
  _Person('Ma collègue', true, false),
  _Person('Le facteur', false, false),
  _Person('Julie et Marc', false, true, note: 'un masculin et un féminin réunis : masculin pluriel'),
  _Person('Les filles', true, true),
  _Person('Ma grand-mère', true, false),
  _Person('Mes parents', false, true),
  _Person('Léa et sa mère', true, true),
  _Person('Mon oncle', false, false),
  _Person('La directrice', true, false),
  _Person('Les joueurs', false, true),
];

const _etreVerbs = [
  ('arriver', 'arrivé', 'en retard'),
  ('partir', 'parti', 'très tôt ce matin'),
  ('venir', 'venu', 'nous voir dimanche'),
  ('tomber', 'tombé', 'dans l\'escalier'),
  ('rester', 'resté', 'à la maison'),
  ('sortir', 'sorti', 'sans parapluie'),
  ('entrer', 'entré', 'dans la salle'),
  ('rentrer', 'rentré', 'tard hier soir'),
  ('monter', 'monté', 'au dernier étage'),
  ('descendre', 'descendu', 'à la cave'),
  ('naître', 'né', 'à Marseille'),
  ('retourner', 'retourné', 'en Bretagne'),
];

Exercise _ppEtre(Random r) {
  final s = _pick(r, _etreSubjects);
  final (inf, pp, compl) = _pick(r, _etreVerbs);
  final form = agree(pp, fem: s.fem, plural: s.plural);
  final note = s.note == null ? '' : ' (${s.note})';
  return Exercise.typed(
    '${s.text} ${s.plural ? 'sont' : 'est'} ___ $compl. ($inf, passé composé)',
    [form],
    'Avec l\'auxiliaire être, le participe passé s\'accorde avec le sujet « ${s.text} », '
        '${_genre(s.fem, s.plural)}$note : $form.',
  );
}

// ─── 3. Participe passé avec avoir (place du COD) ─────────────────────────

class _Thing {
  const _Thing(this.definite, this.demonstrative, this.fem, this.plural);
  final String definite;
  final String demonstrative;
  final bool fem;
  final bool plural;
}

const _things = {
  'lettres': _Thing('les lettres', 'ces lettres', true, true),
  'rapport': _Thing('le rapport', 'ce rapport', false, false),
  'photos': _Thing('les photos', 'ces photos', true, true),
  'dossiers': _Thing('les dossiers', 'ces dossiers', false, true),
  'facture': _Thing('la facture', 'cette facture', true, false),
  'livres': _Thing('les livres', 'ces livres', false, true),
  'clés': _Thing('les clés', 'ces clés', true, true),
  'robe': _Thing('la robe', 'cette robe', true, false),
  'gâteaux': _Thing('les gâteaux', 'ces gâteaux', false, true),
  'chanson': _Thing('la chanson', 'cette chanson', true, false),
};

const _avoirVerbs = [
  ('écrire', 'écrit', ['lettres', 'rapport', 'chanson']),
  ('envoyer', 'envoyé', ['lettres', 'rapport', 'photos', 'dossiers', 'facture']),
  ('recevoir', 'reçu', ['lettres', 'rapport', 'photos', 'dossiers', 'facture', 'livres']),
  ('lire', 'lu', ['lettres', 'rapport', 'dossiers', 'livres']),
  ('prendre', 'pris', ['photos', 'clés', 'livres']),
  ('perdre', 'perdu', ['clés', 'photos', 'dossiers', 'facture']),
  ('acheter', 'acheté', ['livres', 'robe', 'gâteaux']),
  ('choisir', 'choisi', ['robe', 'livres', 'photos', 'chanson']),
  ('oublier', 'oublié', ['clés', 'dossiers', 'facture', 'livres']),
  ('préparer', 'préparé', ['gâteaux', 'dossiers', 'rapport']),
  ('corriger', 'corrigé', ['lettres', 'rapport', 'dossiers']),
];

// (pronom, auxiliaire, forme après « que »)
const _avoirSubjects = [
  ('je', 'ai', 'que j\'ai'),
  ('tu', 'as', 'que tu as'),
  ('elle', 'a', 'qu\'elle a'),
  ('nous', 'avons', 'que nous avons'),
  ('vous', 'avez', 'que vous avez'),
  ('ils', 'ont', 'qu\'ils ont'),
];

const _when = ['hier', 'ce matin', 'la semaine dernière'];

Exercise _ppAvoir(Random r) {
  final (inf, pp, objects) = _pick(r, _avoirVerbs);
  final t = _things[_pick(r, objects)]!;
  final (pron, aux, que) = _pick(r, _avoirSubjects);
  final when = _pick(r, _when);
  final agreed = agree(pp, fem: t.fem, plural: t.plural);
  final g = _genre(t.fem, t.plural);
  switch (r.nextInt(3)) {
    case 0:
      return Exercise.typed(
        '${_cap(t.definite)} $que ___ $when ${t.plural ? 'sont' : 'est'} ici. ($inf)',
        [agreed],
        'Le COD « que » (= ${t.definite}) est placé avant l\'auxiliaire avoir : le participe s\'accorde, $g → $agreed.',
      );
    case 1:
      return Exercise.typed(
        '${_cap(pron == 'je' ? 'j\'' : '$pron ')}$aux ___ ${t.definite} $when. ($inf)',
        [pp],
        'Avec avoir, le COD « ${t.definite} » est placé après le verbe : le participe reste invariable → $pp.',
      );
    default:
      final obj = t.plural ? 'les' : 'l\'';
      final objAux = t.plural ? 'les $aux' : 'l\'$aux';
      return Exercise.typed(
        '${_cap(t.demonstrative)}, $pron $objAux ___ $when. ($inf)',
        [agreed],
        'Le COD « $obj » (= ${t.demonstrative}) est placé avant l\'auxiliaire avoir : accord, $g → $agreed.',
      );
  }
}

// ─── 4. é / er / ez ──────────────────────────────────────────────────────

const _erVerbs = [
  ('envoyer', 'le dossier'),
  ('préparer', 'la réunion'),
  ('signer', 'le contrat'),
  ('vérifier', 'les chiffres'),
  ('terminer', 'le rapport'),
  ('corriger', 'les fautes'),
  ('contacter', 'le service client'),
  ('présenter', 'le projet'),
  ('réparer', 'la voiture'),
  ('organiser', 'la fête'),
  ('appeler', 'le médecin'),
  ('acheter', 'les billets'),
];

const _erTemplates = [
  ('Il faut ___ {o} avant midi.', 0),
  ('Je vais ___ {o} demain.', 0),
  ('Pensez à ___ {o}.', 0),
  ('Elle a oublié de ___ {o}.', 0),
  ('Pouvez-vous ___ {o} ?', 0),
  ('Nous avons déjà ___ {o}.', 1),
  ('Avez-vous ___ {o} ?', 1),
  ('Après avoir ___ {o}, il est parti.', 1),
  ('Hier, j\'ai ___ {o}.', 1),
  ('Si vous ___ {o} aujourd\'hui, tout sera prêt.', 2),
  ('Quand vous ___ {o}, prévenez-moi.', 2),
];

Exercise _erEz(Random r) {
  final (inf, obj) = _pick(r, _erVerbs);
  final stem = inf.substring(0, inf.length - 2);
  final forms = [inf, '$stemé', '${stem}ez'];
  final (tpl, kind) = _pick(r, _erTemplates);
  final order = [0, 1, 2]..shuffle(r);
  final why = switch (kind) {
    0 => 'On peut dire « vendre » à la place : c\'est l\'infinitif → ${forms[0]}.',
    1 => 'Après l\'auxiliaire avoir, on peut dire « vendu » : c\'est le participe passé → ${forms[1]} '
        '(COD placé après : pas d\'accord).',
    _ => 'Le sujet est « vous » : le verbe conjugué au présent se termine par -ez → ${forms[2]}.',
  };
  return Exercise.gap(
    tpl.replaceAll('{o}', obj),
    [for (final i in order) forms[i]],
    order.indexOf(kind),
    why,
  );
}

// ─── 5. Accord de l'adjectif ─────────────────────────────────────────────

class _Noun {
  const _Noun(this.text, this.fem, this.plural, this.person);
  final String text;
  final bool fem;
  final bool plural;
  final bool person;
}

const _nouns = [
  _Noun('Mes voisines', true, true, true),
  _Noun('Mon oncle', false, false, true),
  _Noun('Ces vendeurs', false, true, true),
  _Noun('Ta tante', true, false, true),
  _Noun('Nos amies', true, true, true),
  _Noun('Les joueurs', false, true, true),
  _Noun('Ses chemises', true, true, false),
  _Noun('Ce manteau', false, false, false),
  _Noun('Les rideaux', false, true, false),
  _Noun('Sa robe', true, false, false),
  _Noun('Ces chaussures', true, true, false),
  _Noun('Mes gants', false, true, false),
];

class _Adj {
  const _Adj(this.forms, this.person, this.note);

  /// masculin singulier, féminin singulier, masculin pluriel, féminin pluriel.
  final List<String> forms;
  final bool person;
  final String note;
}

const _adjectives = [
  _Adj(['heureux', 'heureuse', 'heureux', 'heureuses'], true, '-eux devient -euse au féminin ; le x ne change pas au pluriel'),
  _Adj(['gentil', 'gentille', 'gentils', 'gentilles'], true, '-il devient -ille au féminin'),
  _Adj(['actif', 'active', 'actifs', 'actives'], true, '-if devient -ive au féminin'),
  _Adj(['discret', 'discrète', 'discrets', 'discrètes'], true, '-et devient -ète au féminin'),
  _Adj(['fier', 'fière', 'fiers', 'fières'], true, '-er devient -ère au féminin'),
  _Adj(['sérieux', 'sérieuse', 'sérieux', 'sérieuses'], true, '-eux devient -euse au féminin'),
  _Adj(['blanc', 'blanche', 'blancs', 'blanches'], false, 'blanc fait blanche au féminin'),
  _Adj(['neuf', 'neuve', 'neufs', 'neuves'], false, '-f devient -ve au féminin'),
  _Adj(['long', 'longue', 'longs', 'longues'], false, 'long fait longue au féminin'),
  _Adj(['vert', 'verte', 'verts', 'vertes'], false, 'adjectif de couleur simple : il s\'accorde'),
  _Adj(['marron', 'marron', 'marron', 'marron'], false, 'couleur issue d\'un nom (le marron) : invariable'),
  _Adj(['orange', 'orange', 'orange', 'orange'], false, 'couleur issue d\'un nom (l\'orange) : invariable'),
  _Adj(['bleu foncé', 'bleu foncé', 'bleu foncé', 'bleu foncé'], false, 'couleur composée : invariable'),
];

Exercise _adjective(Random r) {
  final a = _pick(r, _adjectives);
  final candidates = _nouns.where((n) => n.person == a.person).toList();
  final n = _pick(r, candidates);
  final form = a.forms[(n.plural ? 2 : 0) + (n.fem ? 1 : 0)];
  final invariable = a.forms.toSet().length == 1;
  return Exercise.typed(
    '${n.text} ${n.plural ? 'sont' : 'est'} ___. (${a.forms[0]})',
    [form],
    invariable
        ? 'Même avec « ${n.text} » (${_genre(n.fem, n.plural)}), on écrit « $form » : ${a.note}.'
        : 'L\'adjectif s\'accorde avec « ${n.text} », ${_genre(n.fem, n.plural)} : $form (${a.note}).',
  );
}

// ─── 6. Nombres en lettres (vingt, cent, mille) ──────────────────────────

const _units = [
  'zéro', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', 'neuf', 'dix',
  'onze', 'douze', 'treize', 'quatorze', 'quinze', 'seize',
];
const _tens = ['', 'dix', 'vingt', 'trente', 'quarante', 'cinquante', 'soixante'];

String _below20(int n) => n < 17 ? _units[n] : 'dix-${_units[n - 10]}';

String _below100(int n, {required bool last}) {
  if (n < 20) return _below20(n);
  final t = n ~/ 10;
  final u = n % 10;
  if (t <= 6) {
    if (u == 0) return _tens[t];
    if (u == 1) return '${_tens[t]} et un';
    return '${_tens[t]}-${_units[u]}';
  }
  if (t == 7) return u == 1 ? 'soixante et onze' : 'soixante-${_below20(10 + u)}';
  if (t == 8) return u == 0 ? (last ? 'quatre-vingts' : 'quatre-vingt') : 'quatre-vingt-${_units[u]}';
  return 'quatre-vingt-${_below20(10 + u)}';
}

String _below1000(int n, {required bool last}) {
  if (n < 100) return _below100(n, last: last);
  final h = n ~/ 100;
  final rest = n % 100;
  final head = h == 1 ? 'cent' : '${_units[h]} cent';
  if (rest == 0) return h > 1 && last ? '${head}s' : head;
  return '$head ${_below100(rest, last: last)}';
}

/// Écrit un nombre (1 à 999 999) en lettres, orthographe traditionnelle.
/// [last] = false si le nombre est suivi d'un autre mot numéral (mille) :
/// vingt et cent restent alors sans s.
String numberToFrench(int n, {bool last = true}) {
  assert(n > 0 && n < 1000000);
  final thousands = n ~/ 1000;
  final rest = n % 1000;
  if (thousands == 0) return _below1000(rest, last: last);
  final head = thousands == 1 ? 'mille' : '${_below1000(thousands, last: false)} mille';
  return rest == 0 ? head : '$head ${_below1000(rest, last: last)}';
}

/// Variante fautive : on retire les s de vingt/cent, ou on en ajoute un où il ne faut pas.
String _wrongNumber(String correct) {
  if (RegExp(r'(vingts|cents)').hasMatch(correct)) {
    return correct.replaceAll('vingts', 'vingt').replaceAll('cents', 'cent');
  }
  final m = RegExp(r'(vingt|cent)(?!s)').allMatches(correct).toList();
  if (m.isNotEmpty) {
    final last = m.last;
    return correct.replaceRange(last.start, last.end, '${last[0]}s');
  }
  return correct.replaceFirst('mille', 'milles');
}

String _digits(int n) {
  final s = n.toString();
  if (s.length <= 3) return s;
  return '${s.substring(0, s.length - 3)} ${s.substring(s.length - 3)}';
}

Exercise _numbers(Random r) {
  final int n;
  switch (r.nextInt(5)) {
    case 0:
      n = (2 + r.nextInt(8)) * 100; // deux cents … neuf cents
    case 1:
      n = (2 + r.nextInt(8)) * 100 + 1 + r.nextInt(99); // deux cent trois
    case 2:
      n = 80 + r.nextInt(20); // quatre-vingts, quatre-vingt-cinq
    case 3:
      n = (2 + r.nextInt(8)) * 1000 + (r.nextBool() ? (1 + r.nextInt(9)) * 100 : 0); // deux mille trois cents
    default:
      n = (r.nextBool() ? 80 : (2 + r.nextInt(8)) * 100) * 1000; // quatre-vingt mille, deux cent mille
  }
  final correct = numberToFrench(n);
  final options = <String>{correct, _wrongNumber(correct)};
  if (n >= 2000) options.add(correct.replaceFirst('mille', 'milles'));
  final list = options.toList()..shuffle(r);
  return Exercise.qcm(
    'Comment écrit-on « ${_digits(n)} » en lettres ?',
    list,
    list.indexOf(correct),
    'Vingt et cent prennent un s quand ils sont multipliés et terminent le nombre (quatre-vingts, deux cents), '
        'mais pas s\'ils sont suivis d\'un autre nombre (quatre-vingt-trois, deux cent dix, deux cent mille). '
        'Mille est toujours invariable. Les rectifications de 1990 permettent aussi de relier tous les mots '
        'par des traits d\'union (deux-cent-trois).',
  );
}

// ─── 7. Homophones grammaticaux en contexte ──────────────────────────────

const _swap = {
  'a': 'à', 'à': 'a',
  'et': 'est', 'est': 'et',
  'son': 'sont', 'sont': 'son',
  'on': 'ont', 'ont': 'on',
  'ou': 'où', 'où': 'ou',
  'ce': 'se', 'se': 'ce',
  'peu': 'peut', 'peut': 'peu',
  'leur': 'leurs', 'leurs': 'leur',
  'sa': 'ça', 'ça': 'sa',
  'la': 'là', 'là': 'la',
  'quand': 'quant',
};

const _homophoneRules = {
  'a': '« a » est le verbe avoir (on peut dire « avait »)',
  'à': '« à » est une préposition (on ne peut pas dire « avait »)',
  'et': '« et » relie deux éléments (« et puis »)',
  'est': '« est » est le verbe être (on peut dire « était »)',
  'son': '« son » est un déterminant (« le sien »)',
  'sont': '« sont » est le verbe être (« étaient »)',
  'on': '« on » est un pronom (on peut dire « il »)',
  'ont': '« ont » est le verbe avoir (« avaient »)',
  'ou': '« ou » marque un choix (« ou bien »)',
  'où': '« où » indique le lieu ou le moment',
  'ce': '« ce » est un démonstratif (« ce travail-ci »)',
  'se': '« se » est un pronom devant un verbe (je me, tu te, il se)',
  'peu': '« peu » signifie « pas beaucoup »',
  'peut': '« peut » est le verbe pouvoir (« pouvait »)',
  'leur': '« leur » devant un verbe, ou devant un nom singulier, ne prend pas de s',
  'leurs': '« leurs » devant un nom pluriel prend un s',
  'sa': '« sa » est un déterminant (« la sienne »)',
  'ça': '« ça » signifie « cela »',
  'la': '« la » est un article (« une »)',
  'là': '« là » indique le lieu (« ici »)',
  'quand': '« quand » signifie « lorsque »',
};

/// Phrases correctes ; les mots entre crochets peuvent être remplacés par leur homophone.
const homophoneFrames = [
  'Mon frère [a] rendez-vous [à] dix heures [et] il [est] déjà en retard.',
  'Mes parents [sont] partis [à] Lyon avec [leurs] amis.',
  '[On] m\'[a] dit qu\'ils [ont] accepté [son] offre.',
  '[Où] veux-tu dîner ce soir : chez nous [ou] au restaurant ?',
  'Il [se] lève tôt car [ce] travail lui demande beaucoup d\'énergie.',
  'Elle [peut] partir : il reste très [peu] de travail.',
  'Je [leur] ai envoyé [leurs] billets [et] [leur] programme.',
  '[Quand] il pleut, nous restons [à] la maison [et] nous lisons.',
  'Pose [ça] [là], sur [la] table du salon.',
  'Mes collègues [sont] arrivés : ils [ont] apporté [leurs] dossiers.',
  'C\'est [à] toi de choisir : la mer [ou] la montagne ?',
  'Paul [a] oublié [son] parapluie [et] [sa] veste.',
  'Les enfants [ont] joué dehors [et] sont rentrés [à] midi.',
  '[On] ne sait pas [où] elle [est] allée.',
  'Nous avons [peu] de temps : le train [est] [à] quai.',
  'Ce restaurant [est] fermé le lundi [et] le mardi.',
  'Il [se] demande si [ce] projet [peut] aboutir.',
  'Les invités [ont] trouvé [leur] chemin sans difficulté.',
  'Elle [a] réservé une table [à] côté de la fenêtre.',
  'Ils [sont] contents [et] fiers de [leur] travail.',
];

final _slot = RegExp(r'\[([^\]]+)\]');

Exercise _homophones(Random r) {
  final frame = _pick(r, homophoneFrames);
  final slots = _slot.allMatches(frame).toList();
  final roll = r.nextInt(100);
  final errors = min(slots.length, roll < 15 ? 0 : (roll < 60 ? 1 : 2));
  final wrong = (List.generate(slots.length, (i) => i)..shuffle(r)).take(errors).toSet();
  var i = 0;
  final rules = <String>[];
  final marked = frame.replaceAllMapped(_slot, (m) {
    final correct = m[1]!;
    final idx = i++;
    if (!wrong.contains(idx)) return correct;
    final lower = correct.toLowerCase();
    var bad = _swap[lower]!;
    if (correct[0] != lower[0]) bad = _cap(bad);
    rules.add(_homophoneRules[lower]!);
    return '{$bad|$correct}';
  });
  final why = rules.isEmpty
      ? 'Phrase correcte. ${_cap(_homophoneRules[slots.first[1]!.toLowerCase()]!)}.'
      : '${_cap(rules.join(' ; '))}.';
  return Exercise.spotMarked(marked, why);
}

// ─── Catalogue ───────────────────────────────────────────────────────────

final List<Generator> generators = [
  const Generator(
    id: 'sv',
    title: 'Accord sujet-verbe',
    description: 'Sujets éloignés, « moi qui », « chacun »… : conjuguer au présent.',
    lessonId: 'm5l1',
    make: _subjectVerb,
  ),
  const Generator(
    id: 'pp-etre',
    title: 'Participe passé avec être',
    description: 'Accorder avec le sujet : elles sont parties, il est né…',
    lessonId: 'm7l2',
    make: _ppEtre,
  ),
  const Generator(
    id: 'pp-avoir',
    title: 'Participe passé avec avoir',
    description: 'Le COD est-il placé avant ? Les lettres que j\'ai écrites…',
    lessonId: 'm7l3',
    make: _ppAvoir,
  ),
  const Generator(
    id: 'er-e-ez',
    title: 'é, er ou ez ?',
    description: 'Infinitif, participe passé ou présent avec « vous ».',
    lessonId: 'm7l1',
    make: _erEz,
  ),
  const Generator(
    id: 'adj',
    title: 'Accord de l\'adjectif',
    description: 'Féminin, pluriel et couleurs invariables.',
    lessonId: 'm4l2',
    make: _adjective,
  ),
  const Generator(
    id: 'nombres',
    title: 'Nombres en lettres',
    description: 'Vingt, cent et mille : quand mettre un s ?',
    lessonId: 'm4l2',
    make: _numbers,
  ),
  const Generator(
    id: 'homophones',
    title: 'Homophones en contexte',
    description: 'a/à, et/est, son/sont, on/ont, ou/où… dans des phrases à corriger.',
    lessonId: 'm2l1',
    make: _homophones,
  ),
];

Generator? generatorById(String id) {
  for (final g in generators) {
    if (g.id == id) return g;
  }
  return null;
}

/// Clé d'un exercice généré : « gen:<générateur>#<numéro> ».
String generatedKey(String generatorId, Random r) => 'gen:$generatorId#${r.nextInt(1 << 30)}';

Generator? generatorForKey(String key) {
  if (!key.startsWith('gen:')) return null;
  final end = key.indexOf('#');
  return generatorById(key.substring(4, end < 0 ? key.length : end));
}

SessionItem generateItem(Generator g, Random r) =>
    SessionItem(generatedKey(g.id, r), g.make(r), topic: g.lessonId);

/// Série d'exercices générés ; [only] = un seul générateur, sinon tous mélangés.
List<SessionItem> buildGenerated({Generator? only, int count = 10, Random? rng}) {
  final r = rng ?? Random();
  return [for (var i = 0; i < count; i++) generateItem(only ?? generators[i % generators.length], r)]
    ..shuffle(r);
}
