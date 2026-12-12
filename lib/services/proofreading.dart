// Relecture guidée : une passe par type de faute, en surlignant les mots à
// vérifier. Les passes liées aux pièges de l'utilisateur viennent en premier.

const _b0 = r'(?<![\p{L}\p{N}_])';
const _b1 = r'(?![\p{L}\p{N}_])';

class ProofPass {
  const ProofPass({
    required this.id,
    required this.title,
    required this.reflex,
    this.pattern,
    this.lessons = const {},
    this.caseSensitive = false,
  });
  final String id;
  final String title;

  /// La question à se poser pendant cette passe.
  final String reflex;

  /// Mots à surligner ; null = pas de surlignage (lecture à rebours).
  final String? pattern;

  /// Leçons du parcours liées à cette passe.
  final Set<String> lessons;

  /// Vrai si le motif distingue majuscules et minuscules.
  final bool caseSensitive;

  RegExp? get regex => pattern == null ? null : RegExp(pattern!, unicode: true, caseSensitive: caseSensitive);

  /// Zones (début, fin) à surligner dans [text].
  List<(int, int)> highlights(String text) {
    final re = regex;
    if (re == null) return const [];
    return [for (final m in re.allMatches(text)) if (m.end > m.start) (m.start, m.end)];
  }
}

const List<ProofPass> proofPasses = [
  ProofPass(
    id: 'a',
    title: 'a ou à',
    reflex: 'Remplacez par « avait » : si la phrase marche, c\'est « a » ; sinon, « à ».',
    pattern: '$_b0(a|à)$_b1',
    lessons: {'m2l1', 'm2l3'},
  ),
  ProofPass(
    id: 'homophones',
    title: 'et/est, on/ont, son/sont, ou/où',
    reflex: '« était » possible → est ; « avaient » → ont ; « étaient » → sont ; « ou bien » → ou ; sinon où (lieu). « on » se remplace par « il ».',
    pattern: '$_b0(et|est|on|ont|son|sont|ou|où)$_b1',
    lessons: {'m2l1', 'm2l2'},
  ),
  ProofPass(
    id: 'petits-mots',
    title: 'Petits mots : ce/se, ces/ses, leur, quel, tout…',
    reflex: 'Devant un verbe, essayez « je me » (il se lève). ces → ceux-là, ses → les siens. leur devant un verbe : jamais de s. qu\'il possible → qu\'elle.',
    pattern: '$_b0(ce|se|ces|ses|c[\'’]est|s[\'’]est|ça|sa|la|l[\'’]a|là|leurs?|quel(le)?s?|qu[\'’]elles?|peu|peut|peux|quand|quant|tout|tous|toute|toutes|sans|s[\'’]en|si|s[\'’]y|ni|n[\'’]y|dans|d[\'’]en|mais|mes|ma|m[\'’]a)$_b1',
    lessons: {'m3l1', 'm3l2', 'm3l3'},
  ),
  ProofPass(
    id: 'er',
    title: 'é, er, ez',
    reflex: 'Remplacez par « vendre » ou « vendu » : vendre → -er, vendu → -é ; avec « vous » au présent → -ez.',
    pattern: '$_b0\\p{L}+(é|ée|és|ées|er|ez)$_b1',
    lessons: {'m7l1'},
  ),
  ProofPass(
    id: 'participes',
    title: 'Participes passés',
    reflex: 'Avec être : accord avec le sujet. Avec avoir : accord seulement si le COD est placé avant (la lettre que j\'ai écrite).',
    pattern: '$_b0(ai|as|a|avons|avez|ont|avais|avait|avions|aviez|avaient|suis|es|est|sommes|êtes|sont|étais|était|étions|étiez|étaient|été)'
        '\\s+((pas|plus|jamais|bien|déjà|tout|toujours|beaucoup|trop|souvent)\\s+)?\\p{L}+',
    lessons: {'m7l2', 'm7l3'},
  ),
  ProofPass(
    id: 'ant',
    title: 'Mots en -ant',
    reflex: 'Peut-on mettre « très » devant ? Adjectif verbal, qui s\'accorde (des journées très fatigantes). Suivi d\'un complément ? Participe présent, invariable (fatiguant ses collègues).',
    pattern: '$_b0\\p{L}{3,}(ant|ante|ants|antes)$_b1',
    lessons: {'m7l4'},
  ),
  ProofPass(
    id: 'pluriels',
    title: 'Accords dans le groupe du nom',
    reflex: 'Après les, des, ces, mes, plusieurs… le nom et ses adjectifs prennent la marque du pluriel. Une couleur venant d\'un nom (marron, orange) reste invariable.',
    pattern: '$_b0(les|des|ces|mes|tes|ses|nos|vos|leurs|plusieurs|quelques|certains|certaines|nombreux|nombreuses|aux|deux|trois|quatre|cinq|six|sept|huit|neuf|dix)'
        '\\s+\\p{L}+(\\s+\\p{L}+)?',
    lessons: {'m4l1', 'm4l2', 'm4l3'},
  ),
  ProofPass(
    id: 'sujets',
    title: 'Accord sujet-verbe',
    reflex: 'Pour chaque verbe, demandez « qui est-ce qui ? » et accordez avec ce sujet, même éloigné ou placé après.',
    pattern: '$_b0(je|tu|il|elle|on|nous|vous|ils|elles|qui)\\s+((ne|me|te|se|le|la|les|lui|leur|nous|vous|y|en)\\s+)?\\p{L}+|${_b0}j[\'’]\\p{L}+',
    lessons: {'m5l1', 'm5l2', 'm6l1'},
  ),
  ProofPass(
    id: 'conjugaison',
    title: 'Terminaisons : -ai, -ais, -rai, -rais',
    reflex: 'Mettez « nous » : « nous ferons » → je ferai (futur) ; « nous ferions » → je ferais (conditionnel) ; « nous allions » → j\'allais.',
    pattern: '$_b0\\p{L}+(ai|ais|ait|aient)$_b1',
    lessons: {'m6l2', 'm6l3', 'm6l4', 'm6l5', 'm6l6'},
  ),
  ProofPass(
    id: 'negation',
    title: 'Négation',
    reflex: 'À l\'écrit, la négation a deux mots : ne… pas, ne… plus, ne… jamais. Après « on », pensez au n\' : on n\'a pas.',
    pattern: '$_b0(ne|pas|plus|jamais|rien|personne|aucun|aucune|guère|on)$_b1|${_b0}n[\'’]',
    lessons: {'m10l3'},
  ),
  ProofPass(
    id: 'confusions',
    title: 'Mots qu\'on confond',
    reflex: 'Vérifiez le sens : prêt/près, plutôt/plus tôt, quoique/quoi que, censé/sensé, voire/voir… et supprimez les pléonasmes.',
    pattern: '$_b0(prêt|prête|prêts|prêtes|près|plutôt|plus tôt|quoique|quoi que|quelque|quelques|quel que|quelle que|censé|censée|sensé|sensée|voire|voir|davantage|d[\'’]avantage|pallier|en haut|ensemble)$_b1',
    lessons: {'m10l1', 'm10l2', 'm3l4'},
  ),
  ProofPass(
    id: 'usage',
    title: 'Mots longs ou rares',
    reflex: 'Lisez chaque mot long syllabe par syllabe : doubles consonnes, accents, lettres muettes. Au moindre doute, le dictionnaire.',
    pattern: '$_b0\\p{L}{9,}$_b1',
    lessons: {'m1l1', 'm1l2', 'm8l1', 'm8l2', 'm8l3'},
  ),
  ProofPass(
    id: 'ponctuation',
    title: 'Ponctuation et majuscules',
    reflex: 'Espace avant ; : ! ? ; majuscule après un point ; virgule avant mais et car ; jamais de virgule entre le sujet et le verbe.',
    pattern: '[,;:!?«»…]|(?<=[.!?…]\\s{1,3})\\p{L}',
    lessons: {'m9l1', 'm9l2', 'm9l3'},
  ),
  ProofPass(
    id: 'majuscules',
    title: 'Majuscules, sigles et nombres',
    reflex: 'Chaque majuscule est-elle justifiée (début de phrase, nom propre, sigle) ? Jours, mois, langues : minuscule. '
        'Sigles sans points (SNCF), M. mais Mme, espace avant le symbole (25 %, 12 €, 9 h 30), 2e et non 2ème.',
    pattern: '\\p{Lu}[\\p{L}\\p{N}\'’-]*|\\p{N}+(?:[\u00A0\u202F ]\\p{N}{3})*(?:[,.]\\p{N}+)?(?:ème|eme|er|re|e)?|$_b0(?:n°|etc\\.*|cf\\.)',
    lessons: {'m9l4', 'm9l5'},
    caseSensitive: true,
  ),
  ProofPass(
    id: 'rebours',
    title: 'Lecture à rebours',
    reflex: 'Relisez de la dernière phrase à la première : vous ne suivez plus le sens, vous voyez enfin chaque mot.',
    lessons: {'m11l3'},
  ),
];

/// Passes dans l'ordre de relecture : d'abord celles liées aux pièges
/// ([trapLessons], du plus fréquent au moins fréquent), la lecture à rebours toujours en dernier.
List<ProofPass> orderedPasses(List<String> trapLessons) {
  int rank(ProofPass p) {
    if (p.id == 'rebours') return 1 << 20;
    for (var i = 0; i < trapLessons.length; i++) {
      if (p.lessons.contains(trapLessons[i])) return i;
    }
    return 1000 + proofPasses.indexOf(p);
  }

  return [...proofPasses]..sort((a, b) => rank(a).compareTo(rank(b)));
}

/// Découpe un texte en phrases (pour la lecture à rebours).
List<String> sentencesOf(String text) => [
      for (final m in RegExp(r'[^.!?…\n]+[.!?…]*', unicode: true).allMatches(text))
        if (m[0]!.trim().isNotEmpty) m[0]!.trim(),
    ];
