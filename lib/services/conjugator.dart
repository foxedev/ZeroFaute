// Conjugueur hors ligne : verbes irréguliers courants + verbes réguliers en -er et -ir (type finir).

const List<String> personsLabels = ['je', 'tu', 'il/elle', 'nous', 'vous', 'ils/elles'];

class VerbForms {
  const VerbForms({
    required this.infinitive,
    required this.present,
    required this.imparfaitStem,
    required this.futureStem,
    required this.subjonctif,
    required this.participle,
    this.auxiliary = 'avoir',
    this.note,
  });

  final String infinitive;
  final List<String> present;
  final String imparfaitStem;
  final String futureStem;
  final List<String> subjonctif;
  final String participle;
  final String auxiliary;
  final String? note;
}

const _impEnd = ['ais', 'ais', 'ait', 'ions', 'iez', 'aient'];
const _futEnd = ['ai', 'as', 'a', 'ons', 'ez', 'ont'];

VerbForms _v(String inf, String pres, String imp, String fut, String subj, String pp,
        {String aux = 'avoir'}) =>
    VerbForms(
      infinitive: inf,
      present: pres.split(','),
      imparfaitStem: imp,
      futureStem: fut,
      subjonctif: subj.split(','),
      participle: pp,
      auxiliary: aux,
    );

final Map<String, VerbForms> irregularVerbs = {
  for (final v in [
    _v('être', 'suis,es,est,sommes,êtes,sont', 'ét', 'ser', 'sois,sois,soit,soyons,soyez,soient', 'été'),
    _v('avoir', 'ai,as,a,avons,avez,ont', 'av', 'aur', 'aie,aies,ait,ayons,ayez,aient', 'eu'),
    _v('aller', 'vais,vas,va,allons,allez,vont', 'all', 'ir', 'aille,ailles,aille,allions,alliez,aillent', 'allé', aux: 'être'),
    _v('faire', 'fais,fais,fait,faisons,faites,font', 'fais', 'fer', 'fasse,fasses,fasse,fassions,fassiez,fassent', 'fait'),
    _v('pouvoir', 'peux,peux,peut,pouvons,pouvez,peuvent', 'pouv', 'pourr', 'puisse,puisses,puisse,puissions,puissiez,puissent', 'pu'),
    _v('vouloir', 'veux,veux,veut,voulons,voulez,veulent', 'voul', 'voudr', 'veuille,veuilles,veuille,voulions,vouliez,veuillent', 'voulu'),
    _v('savoir', 'sais,sais,sait,savons,savez,savent', 'sav', 'saur', 'sache,saches,sache,sachions,sachiez,sachent', 'su'),
    _v('venir', 'viens,viens,vient,venons,venez,viennent', 'ven', 'viendr', 'vienne,viennes,vienne,venions,veniez,viennent', 'venu', aux: 'être'),
    _v('devoir', 'dois,dois,doit,devons,devez,doivent', 'dev', 'devr', 'doive,doives,doive,devions,deviez,doivent', 'dû'),
    _v('prendre', 'prends,prends,prend,prenons,prenez,prennent', 'pren', 'prendr', 'prenne,prennes,prenne,prenions,preniez,prennent', 'pris'),
    _v('dire', 'dis,dis,dit,disons,dites,disent', 'dis', 'dir', 'dise,dises,dise,disions,disiez,disent', 'dit'),
    _v('voir', 'vois,vois,voit,voyons,voyez,voient', 'voy', 'verr', 'voie,voies,voie,voyions,voyiez,voient', 'vu'),
  ])
    v.infinitive: v,
};

/// Verbes qui se conjuguent avec « être » au passé composé (hors pronominaux).
const Set<String> etreVerbs = {
  'aller', 'venir', 'arriver', 'partir', 'entrer', 'sortir', 'monter', 'descendre', 'naître',
  'mourir', 'rester', 'tomber', 'retourner', 'devenir', 'rentrer', 'revenir', 'parvenir',
};

String _elide(String pronoun, String verb) {
  if (pronoun == 'je' && RegExp(r'^[aeiouyhâàéèêëîïôûùœ]', caseSensitive: false).hasMatch(verb)) {
    return "j'$verb";
  }
  return '$pronoun $verb';
}

String _subjPron(int i, String verb) {
  const base = ['que je', 'que tu', "qu'il", 'que nous', 'que vous', "qu'ils"];
  if (i == 0 && RegExp(r'^[aeiouyhâàéèêëîïôûùœ]', caseSensitive: false).hasMatch(verb)) {
    return "que j'$verb";
  }
  return '${base[i]} $verb';
}

class ConjugationTable {
  ConjugationTable(this.verb, this.tenses, {this.warning});
  final String verb;

  /// Nom du temps → six formes complètes (avec pronom).
  final Map<String, List<String>> tenses;
  final String? warning;
}

/// Retourne la conjugaison, ou null si le verbe n'est pas pris en charge.
ConjugationTable? conjugate(String raw) {
  final inf = raw.trim().toLowerCase();
  if (inf.length < 3) return null;
  final irr = irregularVerbs[inf];
  if (irr != null) return _build(irr);
  if (inf.endsWith('er') && inf != 'aller') return _build(_regularEr(inf), warning: _erWarning(inf));
  if (inf.endsWith('ir') && !_irIrregular.contains(inf)) return _build(_regularIr(inf));
  return null;
}

const _irIrregular = {
  'venir', 'tenir', 'partir', 'sortir', 'dormir', 'mourir', 'courir', 'ouvrir', 'offrir', 'souffrir',
  'cueillir', 'servir', 'sentir', 'mentir', 'devenir', 'revenir', 'obtenir', 'maintenir', 'asseoir',
};

String? _erWarning(String inf) {
  if (RegExp(r'(eler|eter|ener|eser|ever|yer|érer|écer|éder)$').hasMatch(inf)) {
    return 'Ce verbe a des particularités (double consonne ou accent selon la forme : j\'appelle, j\'achète, je jette, il paie…). '
        'Vérifiez les formes au présent et au futur.';
  }
  return null;
}

VerbForms _regularEr(String inf) {
  final stem = inf.substring(0, inf.length - 2);
  String adapt(String s, String ending) {
    // -ger : e devant a, o ; -cer : ç devant a, o.
    final startsAO = ending.startsWith('a') || ending.startsWith('o');
    if (startsAO && s.endsWith('g')) return '${s}e$ending';
    if (startsAO && s.endsWith('c')) return '${s.substring(0, s.length - 1)}ç$ending';
    return '$s$ending';
  }

  final present = [
    adapt(stem, 'e'),
    adapt(stem, 'es'),
    adapt(stem, 'e'),
    adapt(stem, 'ons'),
    adapt(stem, 'ez'),
    adapt(stem, 'ent'),
  ];
  final subj = [
    adapt(stem, 'e'),
    adapt(stem, 'es'),
    adapt(stem, 'e'),
    adapt(stem, 'ions'),
    adapt(stem, 'iez'),
    adapt(stem, 'ent'),
  ];
  return VerbForms(
    infinitive: inf,
    present: present,
    imparfaitStem: stem,
    futureStem: inf,
    subjonctif: subj,
    participle: '$stem\u00E9',
    auxiliary: etreVerbs.contains(inf) ? 'être' : 'avoir',
  );
}

VerbForms _regularIr(String inf) {
  final stem = inf.substring(0, inf.length - 2);
  return VerbForms(
    infinitive: inf,
    present: ['${stem}is', '${stem}is', '${stem}it', '${stem}issons', '${stem}issez', '${stem}issent'],
    imparfaitStem: '${stem}iss',
    futureStem: inf,
    subjonctif: ['${stem}isse', '${stem}isses', '${stem}isse', '${stem}issions', '${stem}issiez', '${stem}issent'],
    participle: '${stem}i',
    auxiliary: etreVerbs.contains(inf) ? 'être' : 'avoir',
  );
}

String _impStem(VerbForms v, String ending) {
  final stem = v.imparfaitStem;
  // -ger / -cer : adaptation devant a (imparfait aux personnes 1, 2, 3, 6).
  if (v.infinitive.endsWith('ger') && ending.startsWith('a') && stem.endsWith('g')) return '${stem}e';
  if (v.infinitive.endsWith('cer') && ending.startsWith('a') && stem.endsWith('c')) {
    return '${stem.substring(0, stem.length - 1)}ç';
  }
  return stem;
}

ConjugationTable _build(VerbForms v, {String? warning}) {
  final present = [for (var i = 0; i < 6; i++) _elide(['je', 'tu', 'il', 'nous', 'vous', 'ils'][i], v.present[i])];
  final imparfait = [
    for (var i = 0; i < 6; i++)
      _elide(['je', 'tu', 'il', 'nous', 'vous', 'ils'][i], '${_impStem(v, _impEnd[i])}${_impEnd[i]}')
  ];
  final futur = [
    for (var i = 0; i < 6; i++)
      _elide(['je', 'tu', 'il', 'nous', 'vous', 'ils'][i], '${_fs(v)}${_futEnd[i]}')
  ];
  final cond = [
    for (var i = 0; i < 6; i++)
      _elide(['je', 'tu', 'il', 'nous', 'vous', 'ils'][i], '${_fs(v)}${_impEnd[i]}')
  ];
  final subj = [for (var i = 0; i < 6; i++) _subjPron(i, v.subjonctif[i])];

  final aux = irregularVerbs[v.auxiliary]!;
  final pc = [
    for (var i = 0; i < 6; i++)
      _elide(['je', 'tu', 'il', 'nous', 'vous', 'ils'][i], '${aux.present[i]} ${v.participle}')
  ];

  final imperative = <String>[_impImp(v, 1), _impImp(v, 3), _impImp(v, 4)];

  return ConjugationTable(
    v.infinitive,
    {
      'Présent': present,
      'Imparfait': imparfait,
      'Passé composé': pc,
      'Futur simple': futur,
      'Conditionnel présent': cond,
      'Subjonctif présent': subj,
      'Impératif (tu · nous · vous)': imperative,
    },
    warning: warning,
  );
}

String _fs(VerbForms v) => v.futureStem;

String _impImp(VerbForms v, int person) {
  // Impératif : formes du présent (sans « s » à tu pour -er et aller), cas particuliers pour être/avoir/savoir/vouloir.
  const special = {
    'être': ['sois', 'soyons', 'soyez'],
    'avoir': ['aie', 'ayons', 'ayez'],
    'savoir': ['sache', 'sachons', 'sachez'],
    'vouloir': ['veuille', 'voulons', 'voulez'],
  };
  final s = special[v.infinitive];
  if (s != null) return s[person == 1 ? 0 : person == 3 ? 1 : 2];
  var form = v.present[person];
  if (person == 1 && form.endsWith('es') && v.infinitive.endsWith('er')) {
    form = form.substring(0, form.length - 1);
  }
  if (person == 1 && v.infinitive == 'aller') form = 'va';
  return form;
}
