// Conjugueur hors ligne.
//
// Pris en charge :
// - les verbes en -er, y compris ceux qui changent de radical (j'appelle,
//   j'achète, je lève, je cède, je nettoie, je paie) ;
// - les verbes en -ir du 2e groupe (finir) ;
// - une soixantaine de verbes irréguliers et leurs familles (prendre →
//   comprendre, venir → devenir, écrire → décrire, ouvrir → couvrir…) ;
// - les modèles réguliers en -re : vendre, craindre, conduire, connaître ;
// - les verbes pronominaux (se lever, s'asseoir).
//
// Un verbe incertain renvoie null plutôt qu'une conjugaison fausse.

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

  VerbForms derive(String infinitive, String Function(String) map, {required String auxiliary}) =>
      VerbForms(
        infinitive: infinitive,
        present: [for (final f in present) map(f)],
        imparfaitStem: map(imparfaitStem),
        futureStem: map(futureStem),
        subjonctif: [for (final f in subjonctif) map(f)],
        participle: map(participle),
        auxiliary: auxiliary,
        note: note,
      );
}

const _impEnd = ['ais', 'ais', 'ait', 'ions', 'iez', 'aient'];
const _futEnd = ['ai', 'as', 'a', 'ons', 'ez', 'ont'];

VerbForms _v(String inf, String pres, String imp, String fut, String subj, String pp,
        {String aux = 'avoir', String? note}) =>
    VerbForms(
      infinitive: inf,
      present: pres.split(','),
      imparfaitStem: imp,
      futureStem: fut,
      subjonctif: subj.split(','),
      participle: pp,
      auxiliary: aux,
      note: note,
    );

/// Verbes irréguliers enregistrés tels quels (et modèles des familles).
final Map<String, VerbForms> irregularVerbs = {
  for (final v in [
    _v('être', 'suis,es,est,sommes,êtes,sont', 'ét', 'ser', 'sois,sois,soit,soyons,soyez,soient', 'été'),
    _v('avoir', 'ai,as,a,avons,avez,ont', 'av', 'aur', 'aie,aies,ait,ayons,ayez,aient', 'eu'),
    _v('aller', 'vais,vas,va,allons,allez,vont', 'all', 'ir', 'aille,ailles,aille,allions,alliez,aillent', 'allé', aux: 'être'),
    _v('faire', 'fais,fais,fait,faisons,faites,font', 'fais', 'fer', 'fasse,fasses,fasse,fassions,fassiez,fassent', 'fait'),
    _v('pouvoir', 'peux,peux,peut,pouvons,pouvez,peuvent', 'pouv', 'pourr', 'puisse,puisses,puisse,puissions,puissiez,puissent', 'pu',
        note: 'On dit « puis-je ? » dans une question. Pas d\'impératif.'),
    _v('vouloir', 'veux,veux,veut,voulons,voulez,veulent', 'voul', 'voudr', 'veuille,veuilles,veuille,voulions,vouliez,veuillent', 'voulu'),
    _v('savoir', 'sais,sais,sait,savons,savez,savent', 'sav', 'saur', 'sache,saches,sache,sachions,sachiez,sachent', 'su'),
    _v('venir', 'viens,viens,vient,venons,venez,viennent', 'ven', 'viendr', 'vienne,viennes,vienne,venions,veniez,viennent', 'venu', aux: 'être'),
    _v('tenir', 'tiens,tiens,tient,tenons,tenez,tiennent', 'ten', 'tiendr', 'tienne,tiennes,tienne,tenions,teniez,tiennent', 'tenu'),
    _v('devoir', 'dois,dois,doit,devons,devez,doivent', 'dev', 'devr', 'doive,doives,doive,devions,deviez,doivent', 'dû',
        note: 'Participe passé : dû (accent circonflexe), mais due, dus, dues.'),
    _v('prendre', 'prends,prends,prend,prenons,prenez,prennent', 'pren', 'prendr', 'prenne,prennes,prenne,prenions,preniez,prennent', 'pris'),
    _v('mettre', 'mets,mets,met,mettons,mettez,mettent', 'mett', 'mettr', 'mette,mettes,mette,mettions,mettiez,mettent', 'mis'),
    _v('dire', 'dis,dis,dit,disons,dites,disent', 'dis', 'dir', 'dise,dises,dise,disions,disiez,disent', 'dit'),
    _v('voir', 'vois,vois,voit,voyons,voyez,voient', 'voy', 'verr', 'voie,voies,voie,voyions,voyiez,voient', 'vu'),
    _v('prévoir', 'prévois,prévois,prévoit,prévoyons,prévoyez,prévoient', 'prévoy', 'prévoir',
        'prévoie,prévoies,prévoie,prévoyions,prévoyiez,prévoient', 'prévu',
        note: 'Futur : je prévoirai (et non « je préverrai »).'),
    _v('partir', 'pars,pars,part,partons,partez,partent', 'part', 'partir', 'parte,partes,parte,partions,partiez,partent', 'parti', aux: 'être'),
    _v('sortir', 'sors,sors,sort,sortons,sortez,sortent', 'sort', 'sortir', 'sorte,sortes,sorte,sortions,sortiez,sortent', 'sorti', aux: 'être'),
    _v('dormir', 'dors,dors,dort,dormons,dormez,dorment', 'dorm', 'dormir', 'dorme,dormes,dorme,dormions,dormiez,dorment', 'dormi'),
    _v('sentir', 'sens,sens,sent,sentons,sentez,sentent', 'sent', 'sentir', 'sente,sentes,sente,sentions,sentiez,sentent', 'senti'),
    _v('servir', 'sers,sers,sert,servons,servez,servent', 'serv', 'servir', 'serve,serves,serve,servions,serviez,servent', 'servi'),
    _v('mentir', 'mens,mens,ment,mentons,mentez,mentent', 'ment', 'mentir', 'mente,mentes,mente,mentions,mentiez,mentent', 'menti'),
    _v('ouvrir', 'ouvre,ouvres,ouvre,ouvrons,ouvrez,ouvrent', 'ouvr', 'ouvrir', 'ouvre,ouvres,ouvre,ouvrions,ouvriez,ouvrent', 'ouvert'),
    _v('offrir', 'offre,offres,offre,offrons,offrez,offrent', 'offr', 'offrir', 'offre,offres,offre,offrions,offriez,offrent', 'offert'),
    _v('souffrir', 'souffre,souffres,souffre,souffrons,souffrez,souffrent', 'souffr', 'souffrir',
        'souffre,souffres,souffre,souffrions,souffriez,souffrent', 'souffert'),
    _v('cueillir', 'cueille,cueilles,cueille,cueillons,cueillez,cueillent', 'cueill', 'cueiller',
        'cueille,cueilles,cueille,cueillions,cueilliez,cueillent', 'cueilli',
        note: 'Futur : je cueillerai (comme un verbe en -er).'),
    _v('courir', 'cours,cours,court,courons,courez,courent', 'cour', 'courr', 'coure,coures,coure,courions,couriez,courent', 'couru',
        note: 'Futur et conditionnel avec deux r : je courrai, je courrais.'),
    _v('mourir', 'meurs,meurs,meurt,mourons,mourez,meurent', 'mour', 'mourr', 'meure,meures,meure,mourions,mouriez,meurent', 'mort',
        aux: 'être', note: 'Futur et conditionnel avec deux r : je mourrai.'),
    _v('acquérir', 'acquiers,acquiers,acquiert,acquérons,acquérez,acquièrent', 'acquér', 'acquerr',
        'acquière,acquières,acquière,acquérions,acquériez,acquièrent', 'acquis',
        note: 'Participe passé : acquis (comme « un acquis »), à ne pas confondre avec « acquit » (pour acquit).'),
    _v('fuir', 'fuis,fuis,fuit,fuyons,fuyez,fuient', 'fuy', 'fuir', 'fuie,fuies,fuie,fuyions,fuyiez,fuient', 'fui'),
    _v('haïr', 'hais,hais,hait,haïssons,haïssez,haïssent', 'haïss', 'haïr', 'haïsse,haïsses,haïsse,haïssions,haïssiez,haïssent', 'haï',
        note: 'Pas de tréma au singulier du présent : je hais, tu hais, il hait. Le h est aspiré : je hais (pas d\'élision).'),
    _v('bouillir', 'bous,bous,bout,bouillons,bouillez,bouillent', 'bouill', 'bouillir',
        'bouille,bouilles,bouille,bouillions,bouilliez,bouillent', 'bouilli'),
    _v('lire', 'lis,lis,lit,lisons,lisez,lisent', 'lis', 'lir', 'lise,lises,lise,lisions,lisiez,lisent', 'lu'),
    _v('écrire', 'écris,écris,écrit,écrivons,écrivez,écrivent', 'écriv', 'écrir', 'écrive,écrives,écrive,écrivions,écriviez,écrivent', 'écrit'),
    _v('croire', 'crois,crois,croit,croyons,croyez,croient', 'croy', 'croir', 'croie,croies,croie,croyions,croyiez,croient', 'cru'),
    _v('boire', 'bois,bois,boit,buvons,buvez,boivent', 'buv', 'boir', 'boive,boives,boive,buvions,buviez,boivent', 'bu'),
    _v('naître', 'nais,nais,naît,naissons,naissez,naissent', 'naiss', 'naîtr', 'naisse,naisses,naisse,naissions,naissiez,naissent', 'né',
        aux: 'être'),
    _v('vivre', 'vis,vis,vit,vivons,vivez,vivent', 'viv', 'vivr', 'vive,vives,vive,vivions,viviez,vivent', 'vécu'),
    _v('suivre', 'suis,suis,suit,suivons,suivez,suivent', 'suiv', 'suivr', 'suive,suives,suive,suivions,suiviez,suivent', 'suivi'),
    _v('recevoir', 'reçois,reçois,reçoit,recevons,recevez,reçoivent', 'recev', 'recevr',
        'reçoive,reçoives,reçoive,recevions,receviez,reçoivent', 'reçu',
        note: 'Cédille devant o et u : je reçois, reçu ; pas devant e : nous recevons.'),
    _v('résoudre', 'résous,résous,résout,résolvons,résolvez,résolvent', 'résolv', 'résoudr',
        'résolve,résolves,résolve,résolvions,résolviez,résolvent', 'résolu'),
    _v('plaire', 'plais,plais,plaît,plaisons,plaisez,plaisent', 'plais', 'plair', 'plaise,plaises,plaise,plaisions,plaisiez,plaisent', 'plu',
        note: 'Il plaît (accent circonflexe ; « plait » est admis depuis 1990). Le participe plu est invariable.'),
    _v('taire', 'tais,tais,tait,taisons,taisez,taisent', 'tais', 'tair', 'taise,taises,taise,taisions,taisiez,taisent', 'tu',
        note: 'Il se tait : pas d\'accent circonflexe (contrairement à « il plaît »).'),
    _v('rire', 'ris,ris,rit,rions,riez,rient', 'ri', 'rir', 'rie,ries,rie,riions,riiez,rient', 'ri',
        note: 'Imparfait et subjonctif avec deux i : nous riions, vous riiez.'),
    _v('battre', 'bats,bats,bat,battons,battez,battent', 'batt', 'battr', 'batte,battes,batte,battions,battiez,battent', 'battu'),
    _v('valoir', 'vaux,vaux,vaut,valons,valez,valent', 'val', 'vaudr', 'vaille,vailles,vaille,valions,valiez,vaillent', 'valu'),
    _v('envoyer', 'envoie,envoies,envoie,envoyons,envoyez,envoient', 'envoy', 'enverr',
        'envoie,envoies,envoie,envoyions,envoyiez,envoient', 'envoyé',
        note: 'Futur irrégulier : j\'enverrai (et non « j\'envoierai »).'),
    _v('conclure', 'conclus,conclus,conclut,concluons,concluez,concluent', 'conclu', 'conclur',
        'conclue,conclues,conclue,concluions,concluiez,concluent', 'conclu',
        note: 'Futur : je conclurai (pas de e : « je concluerai » est une faute).'),
    _v('exclure', 'exclus,exclus,exclut,excluons,excluez,excluent', 'exclu', 'exclur',
        'exclue,exclues,exclue,excluions,excluiez,excluent', 'exclu', note: 'Participe passé : exclu, exclue (mais inclus, incluse).'),
    _v('inclure', 'inclus,inclus,inclut,incluons,incluez,incluent', 'inclu', 'inclur',
        'inclue,inclues,inclue,incluions,incluiez,incluent', 'inclus', note: 'Participe passé : inclus, incluse (mais exclu, exclue).'),
    _v('vaincre', 'vaincs,vaincs,vainc,vainquons,vainquez,vainquent', 'vainqu', 'vaincr',
        'vainque,vainques,vainque,vainquions,vainquiez,vainquent', 'vaincu',
        note: 'Il vainc (sans t) ; qu devant une voyelle : nous vainquons.'),
    _v('rompre', 'romps,romps,rompt,rompons,rompez,rompent', 'romp', 'rompr', 'rompe,rompes,rompe,rompions,rompiez,rompent', 'rompu',
        note: 'Il rompt : avec un t.'),
    _v('asseoir', 'assieds,assieds,assied,asseyons,asseyez,asseyent', 'assey', 'assiér',
        'asseye,asseyes,asseye,asseyions,asseyiez,asseyent', 'assis',
        note: 'Autre conjugaison admise : j\'assois, nous assoyons, j\'assoirai. Les rectifications de 1990 admettent aussi « assoir ».'),
    _v('suffire', 'suffis,suffis,suffit,suffisons,suffisez,suffisent', 'suffis', 'suffir',
        'suffise,suffises,suffise,suffisions,suffisiez,suffisent', 'suffi', note: 'Participe passé : suffi (sans t, invariable).'),
    _v('nuire', 'nuis,nuis,nuit,nuisons,nuisez,nuisent', 'nuis', 'nuir', 'nuise,nuises,nuise,nuisions,nuisiez,nuisent', 'nui',
        note: 'Participe passé : nui (sans t, invariable).'),
    _v('contredire', 'contredis,contredis,contredit,contredisons,contredisez,contredisent', 'contredis', 'contredir',
        'contredise,contredises,contredise,contredisions,contredisiez,contredisent', 'contredit',
        note: 'Vous contredisez (et non « vous contredites ») ; seuls dire et redire font « dites ».'),
  ])
    v.infinitive: v,
};

/// Familles : un verbe préfixé se conjugue comme son modèle
/// (comprendre comme prendre, décrire comme écrire…).
class _Family {
  const _Family(this.model, this.suffix, {this.only, this.exclude = const {}});

  /// Infinitif du modèle (clé de [irregularVerbs]).
  final String model;

  /// Fin d'infinitif commune au modèle et aux verbes de la famille.
  final String suffix;

  /// Si renseigné, seuls ces verbes appartiennent à la famille.
  final Set<String>? only;
  final Set<String> exclude;
}

const List<_Family> _families = [
  _Family('prendre', 'prendre'),
  _Family('mettre', 'mettre'),
  _Family('venir', 'venir'),
  _Family('tenir', 'tenir'),
  _Family('faire', 'faire'),
  _Family('écrire', 'crire'),
  _Family('courir', 'courir'),
  _Family('partir', 'partir', exclude: {'répartir', 'impartir'}),
  _Family('sortir', 'sortir', exclude: {'assortir', 'désassortir', 'réassortir'}),
  _Family('dormir', 'dormir'),
  _Family('sentir', 'sentir'),
  _Family('servir', 'servir', exclude: {'asservir'}),
  _Family('mentir', 'mentir'),
  _Family('ouvrir', 'ouvrir'),
  _Family('offrir', 'offrir'),
  _Family('cueillir', 'cueillir'),
  _Family('battre', 'battre'),
  _Family('suivre', 'suivre'),
  _Family('vivre', 'vivre'),
  _Family('lire', 'lire', only: {'relire', 'élire', 'réélire'}),
  _Family('voir', 'voir', only: {'revoir', 'entrevoir'}),
  _Family('recevoir', 'cevoir'),
  _Family('plaire', 'plaire'),
  _Family('rire', 'rire', only: {'sourire'}),
  _Family('acquérir', 'quérir'),
  _Family('envoyer', 'envoyer'),
  _Family('fuir', 'fuir'),
  _Family('vaincre', 'vaincre'),
  _Family('rompre', 'rompre'),
  _Family('naître', 'naître', only: {'renaître'}),
  _Family('dire', 'dire', only: {'redire'}),
  _Family('contredire', 'dire', only: {'dédire', 'interdire', 'médire', 'prédire'}),
];

/// Verbes dont la conjugaison est trop particulière pour ce conjugueur.
const Set<String> _unsupported = {
  'pourvoir', 'dépourvoir', 'mouvoir', 'émouvoir', 'promouvoir', 'falloir', 'pleuvoir', 'équivaloir',
  'prévaloir', 'revaloir', 'absoudre', 'dissoudre', 'coudre', 'découdre', 'recoudre', 'moudre',
  'croître', 'accroître', 'décroître', 'vêtir', 'revêtir', 'dévêtir', 'faillir', 'défaillir',
  'assaillir', 'tressaillir', 'saillir', 'gésir', 'ouïr', 'choir', 'déchoir', 'échoir', 'seoir',
  'surseoir', 'clore', 'éclore', 'traire', 'distraire', 'extraire', 'soustraire', 'abstraire',
  'braire', 'frire', 'luire', 'reluire', 'occlure', 'maudire', 'paître', 'repaître', 'sourdre',
  'accroire', 'mévendre', 'quérir', 'enquérir', 'messeoir', 'bruire', 'circoncire', 'confire',
  'déconfire',
};

/// Verbes qui se conjuguent avec « être » au passé composé (hors pronominaux).
const Set<String> etreVerbs = {
  'aller', 'venir', 'arriver', 'partir', 'entrer', 'sortir', 'monter', 'descendre', 'naître',
  'mourir', 'rester', 'tomber', 'retourner', 'devenir', 'rentrer', 'revenir', 'parvenir',
  'intervenir', 'survenir', 'provenir', 'redevenir', 'ressortir', 'repartir', 'renaître',
  'décéder', 'apparaître', 'redescendre', 'retomber', 'repasser', 'advenir',
};

/// Verbes commençant par un h aspiré : pas d'élision (je hais, je me hâte).
const Set<String> _hAspire = {
  'haïr', 'hacher', 'haleter', 'hanter', 'harceler', 'harasser', 'harponner', 'hasarder', 'hâter',
  'hausser', 'héler', 'hennir', 'hérisser', 'heurter', 'hisser', 'hocher', 'honnir', 'houspiller',
  'huer', 'hurler', 'hâler', 'hiérarchiser', 'hululer',
};

bool _vowelStart(String form, {bool hAspire = false}) {
  if (RegExp(r'^[aeiouyâàéèêëîïôûùœ]').hasMatch(form)) return true;
  return form.startsWith('h') && !hAspire;
}

const _subjects = ['je', 'tu', 'il', 'nous', 'vous', 'ils'];
const _subjSubjects = ['que je', 'que tu', "qu'il", 'que nous', 'que vous', "qu'ils"];
const _reflexives = ['me', 'te', 'se', 'nous', 'vous', 'se'];
const _imperativeReflexives = ['toi', 'nous', 'vous'];

/// Forme complète avec pronom(s), élision comprise.
String _withPronoun(int i, String form,
    {required bool pronominal, bool subjunctive = false, bool hAspire = false}) {
  final subject = subjunctive ? _subjSubjects[i] : _subjects[i];
  final vowel = _vowelStart(form, hAspire: hAspire);
  if (pronominal) {
    final r = _reflexives[i];
    final refl = vowel && i != 3 && i != 4 ? "${r[0]}'$form" : '$r $form';
    return '$subject $refl';
  }
  if (i == 0 && vowel) return subjunctive ? "que j'$form" : "j'$form";
  return '$subject $form';
}

class ConjugationTable {
  ConjugationTable(this.verb, this.tenses, {this.warning});
  final String verb;

  /// Nom du temps → six formes complètes (avec pronom).
  final Map<String, List<String>> tenses;

  /// Remarques sur le verbe (particularités, autres graphies admises).
  final String? warning;
}

/// Retourne la conjugaison, ou null si le verbe n'est pas pris en charge.
/// Accepte les verbes pronominaux : « se lever », « s'asseoir ».
ConjugationTable? conjugate(String raw) {
  var inf = raw.trim().toLowerCase().replaceAll('’', "'").replaceAll(RegExp(r'\s+'), ' ');
  var pronominal = false;
  if (inf.startsWith('se ')) {
    pronominal = true;
    inf = inf.substring(3);
  } else if (inf.startsWith("s'")) {
    pronominal = true;
    inf = inf.substring(2);
  }
  if (inf.length < 3 || inf.contains(' ')) return null;
  if (pronominal && !_vowelStart(inf) && raw.trim().toLowerCase().startsWith("s'")) return null;
  final forms = verbForms(inf);
  if (forms == null) return null;
  return _build(forms, pronominal: pronominal);
}

/// Les formes de base d'un verbe, ou null s'il n'est pas pris en charge.
VerbForms? verbForms(String inf) {
  if (_unsupported.contains(inf)) return null;
  final irr = irregularVerbs[inf];
  if (irr != null) return irr;
  final family = _familyOf(inf);
  if (family != null) return family;
  if (inf.endsWith('aître')) return _aitre(inf);
  if (inf.endsWith('uire') && inf != 'nuire') return _uire(inf);
  if (inf.endsWith('indre')) return _indre(inf);
  if (inf.endsWith('dre') && !inf.endsWith('soudre')) return _dre(inf);
  if (inf.endsWith('er') && inf != 'aller') return _regularEr(inf);
  if (inf.endsWith('ir') && !inf.endsWith('oir') && !_irIrregular.contains(inf)) return _regularIr(inf);
  return null;
}

String _auxFor(String inf) => etreVerbs.contains(inf) ? 'être' : 'avoir';

VerbForms? _familyOf(String inf) {
  _Family? best;
  for (final f in _families) {
    if (!inf.endsWith(f.suffix) || inf == f.model) continue;
    if (f.only != null && !f.only!.contains(inf)) continue;
    if (f.exclude.contains(inf)) continue;
    if (inf.length == f.suffix.length && f.model != inf) {
      // Même fin que le modèle sans préfixe : ce n'est pas un dérivé.
      continue;
    }
    if (best == null || f.suffix.length > best.suffix.length) best = f;
  }
  if (best == null) return null;
  final model = irregularVerbs[best.model]!;
  final lead = model.infinitive.substring(0, model.infinitive.length - best.suffix.length);
  final prefix = inf.substring(0, inf.length - best.suffix.length);
  String map(String form) => form.startsWith(lead) ? '$prefix${form.substring(lead.length)}' : form;
  return model.derive(inf, map, auxiliary: _auxFor(inf));
}

/// connaître, paraître, apparaître, disparaître, reconnaître.
VerbForms _aitre(String inf) {
  final s = inf.substring(0, inf.length - 5);
  return VerbForms(
    infinitive: inf,
    present: ['${s}ais', '${s}ais', '${s}aît', '${s}aissons', '${s}aissez', '${s}aissent'],
    imparfaitStem: '${s}aiss',
    futureStem: '${s}aîtr',
    subjonctif: ['${s}aisse', '${s}aisses', '${s}aisse', '${s}aissions', '${s}aissiez', '${s}aissent'],
    participle: '${s}u',
    auxiliary: _auxFor(inf),
    note: 'Accent circonflexe sur le i devant t : il ${s}aît, il ${s}aîtra (« il ${s}ait » est admis depuis 1990).',
  );
}

/// conduire, construire, produire, traduire, détruire, cuire…
VerbForms _uire(String inf) {
  final s = inf.substring(0, inf.length - 3);
  return VerbForms(
    infinitive: inf,
    present: ['${s}is', '${s}is', '${s}it', '${s}isons', '${s}isez', '${s}isent'],
    imparfaitStem: '${s}is',
    futureStem: '${s}ir',
    subjonctif: ['${s}ise', '${s}ises', '${s}ise', '${s}isions', '${s}isiez', '${s}isent'],
    participle: '${s}it',
    auxiliary: _auxFor(inf),
  );
}

/// craindre, peindre, joindre, éteindre, plaindre, atteindre…
VerbForms _indre(String inf) {
  final s = inf.substring(0, inf.length - 4);
  return VerbForms(
    infinitive: inf,
    present: ['${s}ns', '${s}ns', '${s}nt', '${s}gnons', '${s}gnez', '${s}gnent'],
    imparfaitStem: '${s}gn',
    futureStem: '${s}ndr',
    subjonctif: ['${s}gne', '${s}gnes', '${s}gne', '${s}gnions', '${s}gniez', '${s}gnent'],
    participle: '${s}nt',
    auxiliary: _auxFor(inf),
    note: 'Pas de d au présent : je ${s}ns, il ${s}nt ; gn devant une voyelle : nous ${s}gnons.',
  );
}

/// vendre, attendre, répondre, perdre, descendre, mordre…
VerbForms _dre(String inf) {
  final s = inf.substring(0, inf.length - 2);
  return VerbForms(
    infinitive: inf,
    present: ['${s}s', '${s}s', s, '${s}ons', '${s}ez', '${s}ent'],
    imparfaitStem: s,
    futureStem: '${s}r',
    subjonctif: ['${s}e', '${s}es', '${s}e', '${s}ions', '${s}iez', '${s}ent'],
    participle: '${s}u',
    auxiliary: _auxFor(inf),
    note: 'Il $s : le d du radical reste, sans t.',
  );
}

const _irIrregular = {
  'venir', 'tenir', 'partir', 'sortir', 'dormir', 'mourir', 'courir', 'ouvrir', 'offrir', 'souffrir',
  'cueillir', 'servir', 'sentir', 'mentir', 'devenir', 'revenir', 'obtenir', 'maintenir', 'asseoir',
  'fuir', 'acquérir', 'conquérir', 'requérir', 'bouillir', 'haïr',
};

/// Verbes en -eler / -eter qui prennent un accent grave (j'achète, je gèle)
/// au lieu de doubler la consonne (j'appelle, je jette).
const Set<String> _eGrave = {
  'acheter', 'racheter', 'crocheter', 'fureter', 'haleter', 'corseter', 'geler', 'congeler',
  'dégeler', 'surgeler', 'regeler', 'peler', 'modeler', 'remodeler', 'harceler', 'ciseler',
  'démanteler', 'écarteler', 'marteler', 'celer', 'déceler', 'receler',
};

/// Verbes qui doublent la consonne même selon les rectifications de 1990.
const Set<String> _alwaysDouble = {'appeler', 'rappeler', 'jeter', 'rejeter', 'projeter', 'interjeter', 'déjeter'};

const _consonants = 'bcdfghjklmnpqrstvwxzç';

VerbForms _regularEr(String inf) {
  final stem = inf.substring(0, inf.length - 2);
  String adapt(String s, String ending) {
    // -ger : e devant a, o ; -cer : ç devant a, o.
    final startsAO = ending.startsWith('a') || ending.startsWith('o');
    if (startsAO && s.endsWith('g')) return '${s}e$ending';
    if (startsAO && s.endsWith('c')) return '${s.substring(0, s.length - 1)}ç$ending';
    return '$s$ending';
  }

  // Radical devant un e muet (je -e, tu -es, il -e, ils -ent) et au futur.
  var mute = stem;
  var future = inf;
  String? note;
  final eCons = RegExp('^(.*)e([$_consonants]|vr)\$').firstMatch(stem);
  final eAcute = RegExp('^(.*)é(gu|qu|[$_consonants]+)\$').firstMatch(stem);
  if (stem.endsWith('oy') || stem.endsWith('uy')) {
    mute = '${stem.substring(0, stem.length - 1)}i';
    future = '${mute}er';
    note = 'y devient i devant un e muet : il ${mute}e, il ${mute}era ; mais nous ${stem}ons.';
  } else if (stem.endsWith('ay')) {
    mute = '${stem.substring(0, stem.length - 1)}i';
    future = '${mute}er';
    note = 'On peut aussi garder le y : il ${stem}e, il ${stem}era.';
  } else if (RegExp('[$_consonants]e[lt]\$').hasMatch(stem)) {
    final c = stem[stem.length - 1];
    final head = stem.substring(0, stem.length - 2);
    if (_eGrave.contains(inf)) {
      mute = '$headè$c';
      note = 'Accent grave devant un e muet : il ${mute}e, il ${mute}era ; mais nous ${stem}ons.';
    } else {
      mute = '$stem$c';
      note = 'Consonne doublée devant un e muet : il ${mute}e, il ${mute}era ; mais nous ${stem}ons.';
      if (!_alwaysDouble.contains(inf)) {
        note += ' Les rectifications de 1990 admettent aussi l\'accent grave : il $headè${c}e.';
      }
    }
    future = '${mute}er';
  } else if (eCons != null) {
    mute = '${eCons[1]}è${eCons[2]}';
    future = '${mute}er';
    note = 'Accent grave devant un e muet : il ${mute}e, il ${mute}era ; mais nous ${adapt(stem, 'ons')}.';
  } else if (eAcute != null) {
    mute = '${eAcute[1]}è${eAcute[2]}';
    note = 'é devient è devant une terminaison muette : il ${mute}e, ils ${mute}ent ; '
        'mais nous ${adapt(stem, 'ons')} et il ${inf}a (« il ${mute}era » est admis depuis 1990).';
  }

  final present = [
    adapt(mute, 'e'),
    adapt(mute, 'es'),
    adapt(mute, 'e'),
    adapt(stem, 'ons'),
    adapt(stem, 'ez'),
    adapt(mute, 'ent'),
  ];
  final subj = [
    adapt(mute, 'e'),
    adapt(mute, 'es'),
    adapt(mute, 'e'),
    adapt(stem, 'ions'),
    adapt(stem, 'iez'),
    adapt(mute, 'ent'),
  ];
  return VerbForms(
    infinitive: inf,
    present: present,
    imparfaitStem: stem,
    futureStem: future,
    subjonctif: subj,
    participle: '$stemé',
    auxiliary: _auxFor(inf),
    note: note,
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
    auxiliary: _auxFor(inf),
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

ConjugationTable _build(VerbForms v, {bool pronominal = false}) {
  final h = _hAspire.contains(v.infinitive);
  List<String> six(String Function(int) form, {bool subjunctive = false}) => [
        for (var i = 0; i < 6; i++)
          _withPronoun(i, form(i), pronominal: pronominal, subjunctive: subjunctive, hAspire: h)
      ];

  final present = six((i) => v.present[i]);
  final imparfait = six((i) => '${_impStem(v, _impEnd[i])}${_impEnd[i]}');
  final futur = six((i) => '${v.futureStem}${_futEnd[i]}');
  final cond = six((i) => '${v.futureStem}${_impEnd[i]}');
  final subj = six((i) => v.subjonctif[i], subjunctive: true);

  final auxName = pronominal ? 'être' : v.auxiliary;
  final aux = irregularVerbs[auxName]!;
  final pc = [
    for (var i = 0; i < 6; i++)
      _withPronoun(i, '${aux.present[i]} ${_agree(v.participle, plural: auxName == 'être' && i >= 3)}',
          pronominal: pronominal)
  ];

  final imperative = [
    for (final p in [1, 3, 4])
      pronominal ? '${_impImp(v, p)}-${_imperativeReflexives[[1, 3, 4].indexOf(p)]}' : _impImp(v, p)
  ];

  final notes = <String>[
    if (v.note != null) v.note!,
    if (pronominal)
      'Verbe pronominal : passé composé avec être ; le participe s\'accorde en général avec le sujet (elle s\'est ${_agree(v.participle, feminine: true)}).'
    else if (v.auxiliary == 'être')
      'Passé composé avec être : le participe s\'accorde avec le sujet (elle est ${_agree(v.participle, feminine: true)}, '
          'elles sont ${_agree(v.participle, feminine: true, plural: true)}).',
  ];

  final display = pronominal ? (_vowelStart(v.infinitive, hAspire: h) ? "s'${v.infinitive}" : 'se ${v.infinitive}') : v.infinitive;
  return ConjugationTable(
    display,
    {
      'Présent': present,
      'Imparfait': imparfait,
      'Passé composé': pc,
      'Futur simple': futur,
      'Conditionnel présent': cond,
      'Subjonctif présent': subj,
      'Impératif (tu · nous · vous)': imperative,
    },
    warning: notes.isEmpty ? null : notes.join('\n'),
  );
}

/// Accorde un participe passé (dû → due, dus ; pris → prise, pris).
String _agree(String pp, {bool feminine = false, bool plural = false}) {
  var w = pp;
  if (feminine) w = w == 'dû' ? 'due' : '${w}e';
  if (plural && !w.endsWith('s')) w = w == 'dû' ? 'dus' : '${w}s';
  return w;
}

String _impImp(VerbForms v, int person) {
  // Impératif : formes du présent (sans « s » quand la 2e personne finit par
  // -es, et pour aller), cas particuliers pour être/avoir/savoir/vouloir.
  const special = {
    'être': ['sois', 'soyons', 'soyez'],
    'avoir': ['aie', 'ayons', 'ayez'],
    'savoir': ['sache', 'sachons', 'sachez'],
    'vouloir': ['veuille', 'voulons', 'voulez'],
    'pouvoir': ['—', '—', '—'],
  };
  final s = special[v.infinitive];
  if (s != null) return s[person == 1 ? 0 : person == 3 ? 1 : 2];
  var form = v.present[person];
  if (person == 1 && form.endsWith('es')) {
    form = form.substring(0, form.length - 1);
  }
  if (person == 1 && v.infinitive == 'aller') form = 'va';
  return form;
}
