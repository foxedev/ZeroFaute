import 'package:flutter_test/flutter_test.dart';
import 'package:zero_faute/services/conjugator.dart';

void main() {
  test('verbe en -er régulier', () {
    final t = conjugate('chanter')!;
    expect(t.tenses['Présent'], ['je chante', 'tu chantes', 'il chante', 'nous chantons', 'vous chantez', 'ils chantent']);
    expect(t.tenses['Imparfait']![3], 'nous chantions');
    expect(t.tenses['Futur simple']![0], 'je chanterai');
    expect(t.tenses['Conditionnel présent']![2], 'il chanterait');
    expect(t.tenses['Passé composé']![0], "j'ai chanté");
    expect(t.tenses['Subjonctif présent']![0], 'que je chante');
    expect(t.tenses['Impératif (tu · nous · vous)'], ['chante', 'chantons', 'chantez']);
  });

  test('élision devant voyelle', () {
    final t = conjugate('aimer')!;
    expect(t.tenses['Présent']![0], "j'aime");
    expect(t.tenses['Subjonctif présent']![0], "que j'aime");
  });

  test('verbes en -ger et -cer', () {
    final m = conjugate('manger')!;
    expect(m.tenses['Présent']![3], 'nous mangeons');
    expect(m.tenses['Imparfait']![0], 'je mangeais');
    expect(m.tenses['Imparfait']![3], 'nous mangions');
    final c = conjugate('commencer')!;
    expect(c.tenses['Présent']![3], 'nous commençons');
    expect(c.tenses['Imparfait']![0], 'je commençais');
    expect(c.tenses['Imparfait']![4], 'vous commenciez');
  });

  test('verbes en -ier : double i', () {
    expect(conjugate('étudier')!.tenses['Imparfait']![3], 'nous étudiions');
  });

  test('verbe en -ir du 2e groupe', () {
    final t = conjugate('finir')!;
    expect(t.tenses['Présent']![3], 'nous finissons');
    expect(t.tenses['Imparfait']![5], 'ils finissaient');
    expect(t.tenses['Futur simple']![1], 'tu finiras');
    expect(t.tenses['Passé composé']![2], 'il a fini');
  });

  test('irréguliers', () {
    final e = conjugate('être')!;
    expect(e.tenses['Présent']![4], 'vous êtes');
    expect(e.tenses['Imparfait']![0], "j'étais");
    expect(e.tenses['Futur simple']![0], 'je serai');
    expect(e.tenses['Subjonctif présent']![2], "qu'il soit");
    expect(e.tenses['Impératif (tu · nous · vous)'], ['sois', 'soyons', 'soyez']);

    final a = conjugate('aller')!;
    expect(a.tenses['Futur simple']![0], "j'irai");
    expect(a.tenses['Conditionnel présent']![0], "j'irais");
    expect(a.tenses['Passé composé']![0], 'je suis allé');
    expect(a.tenses['Impératif (tu · nous · vous)']![0], 'va');

    expect(conjugate('pouvoir')!.tenses['Futur simple']![5], 'ils pourront');
    expect(conjugate('voir')!.tenses['Futur simple']![0], 'je verrai');
    expect(conjugate('prendre')!.tenses['Futur simple']![3], 'nous prendrons');
    expect(conjugate('faire')!.tenses['Présent']![4], 'vous faites');
    expect(conjugate('faire')!.tenses['Imparfait']![0], 'je faisais');
  });

  test('verbe inconnu, invalide ou trop particulier', () {
    expect(conjugate('xyz'), isNull);
    expect(conjugate(''), isNull);
    expect(conjugate('pleuvoir'), isNull);
    expect(conjugate('coudre'), isNull);
    expect(conjugate('émouvoir'), isNull);
  });

  test('remarques pour les verbes à particularités', () {
    expect(conjugate('appeler')!.warning, isNotNull);
    expect(conjugate('chanter')!.warning, isNull);
  });

  Map<String, List<String>> t(String v) => conjugate(v)!.tenses;
  const imp = 'Impératif (tu · nous · vous)';

  test('verbes en -er qui changent de radical', () {
    expect(t('appeler')['Présent'], ["j'appelle", 'tu appelles', 'il appelle', 'nous appelons', 'vous appelez', 'ils appellent']);
    expect(t('appeler')['Futur simple']![0], "j'appellerai");
    expect(t('jeter')['Présent']![2], 'il jette');
    expect(t('acheter')['Présent']![0], "j'achète");
    expect(t('acheter')['Futur simple']![3], 'nous achèterons');
    expect(t('acheter')['Présent']![3], 'nous achetons');
    expect(t('geler')['Présent']![2], 'il gèle');
    expect(t('lever')['Présent'], ['je lève', 'tu lèves', 'il lève', 'nous levons', 'vous levez', 'ils lèvent']);
    expect(t('lever')['Futur simple']![0], 'je lèverai');
    expect(t('mener')['Subjonctif présent']![3], 'que nous menions');
    expect(t('préférer')['Présent'], ['je préfère', 'tu préfères', 'il préfère', 'nous préférons', 'vous préférez', 'ils préfèrent']);
    expect(t('préférer')['Futur simple']![0], 'je préférerai');
    expect(t('céder')['Subjonctif présent']![5], "qu'ils cèdent");
    expect(t('protéger')['Présent']![3], 'nous protégeons');
    expect(t('protéger')['Présent']![0], 'je protège');
    expect(t('nettoyer')['Présent']![0], 'je nettoie');
    expect(t('nettoyer')['Futur simple']![0], 'je nettoierai');
    expect(t('nettoyer')['Présent']![3], 'nous nettoyons');
    expect(t('essuyer')['Présent']![5], 'ils essuient');
    expect(t('payer')['Présent']![0], 'je paie');
    expect(t('envoyer')['Futur simple']![0], "j'enverrai");
    expect(t('renvoyer')['Futur simple']![2], 'il renverra');
    expect(t('lever')[imp], ['lève', 'levons', 'levez']);
    expect(t('chanter')['Passé composé']![3], 'nous avons chanté');
    expect(t('arriver')['Passé composé'], [
      'je suis arrivé', 'tu es arrivé', 'il est arrivé', 'nous sommes arrivés', 'vous êtes arrivés', 'ils sont arrivés'
    ]);
  });

  test('verbes en -ir du 3e groupe', () {
    expect(t('partir')['Présent'], ['je pars', 'tu pars', 'il part', 'nous partons', 'vous partez', 'ils partent']);
    expect(t('partir')['Passé composé']![0], 'je suis parti');
    expect(t('repartir')['Présent']![0], 'je repars');
    expect(t('répartir')['Présent']![3], 'nous répartissons');
    expect(t('dormir')['Présent']![2], 'il dort');
    expect(t('endormir')['Présent']![2], 'il endort');
    expect(t('sentir')['Présent']![0], 'je sens');
    expect(t('ressentir')['Présent']![5], 'ils ressentent');
    expect(t('servir')['Présent']![2], 'il sert');
    expect(t('ouvrir')['Présent']![0], "j'ouvre");
    expect(t('ouvrir')[imp], ['ouvre', 'ouvrons', 'ouvrez']);
    expect(t('ouvrir')['Passé composé']![0], "j'ai ouvert");
    expect(t('découvrir')['Passé composé']![2], 'il a découvert');
    expect(t('couvrir')['Présent']![0], 'je couvre');
    expect(t('offrir')['Passé composé']![0], "j'ai offert");
    expect(t('souffrir')['Présent']![2], 'il souffre');
    expect(t('cueillir')['Futur simple']![0], 'je cueillerai');
    expect(t('accueillir')['Présent']![0], "j'accueille");
    expect(t('accueillir')['Futur simple']![3], 'nous accueillerons');
    expect(t('tenir')['Présent']![5], 'ils tiennent');
    expect(t('obtenir')['Futur simple']![0], "j'obtiendrai");
    expect(t('obtenir')['Passé composé']![0], "j'ai obtenu");
    expect(t('devenir')['Passé composé']![2], 'il est devenu');
    expect(t('prévenir')['Passé composé']![2], 'il a prévenu');
    expect(t('courir')['Futur simple']![0], 'je courrai');
    expect(t('parcourir')['Passé composé']![0], "j'ai parcouru");
    expect(t('mourir')['Présent']![2], 'il meurt');
    expect(t('mourir')['Passé composé']![2], 'il est mort');
    expect(t('acquérir')['Présent']![5], 'ils acquièrent');
    expect(t('conquérir')['Passé composé']![0], "j'ai conquis");
    expect(t('fuir')['Présent']![3], 'nous fuyons');
    expect(t('finir')['Présent']![0], 'je finis');
    expect(t('choisir')['Subjonctif présent']![0], 'que je choisisse');
  });

  test('verbes en -re et en -oir', () {
    expect(t('mettre')['Présent']![2], 'il met');
    expect(t('permettre')['Passé composé']![0], "j'ai permis");
    expect(t('promettre')['Présent']![3], 'nous promettons');
    expect(t('comprendre')['Présent']![5], 'ils comprennent');
    expect(t('apprendre')['Passé composé']![0], "j'ai appris");
    expect(t('lire')['Passé composé']![2], 'il a lu');
    expect(t('relire')['Présent']![0], 'je relis');
    expect(t('élire')['Passé composé']![2], 'il a élu');
    expect(t('écrire')['Présent']![3], 'nous écrivons');
    expect(t('décrire')['Présent']![3], 'nous décrivons');
    expect(t('inscrire')['Passé composé']![0], "j'ai inscrit");
    expect(t('croire')['Imparfait']![3], 'nous croyions');
    expect(t('croire')['Subjonctif présent']![3], 'que nous croyions');
    expect(t('connaître')['Présent'], ['je connais', 'tu connais', 'il connaît', 'nous connaissons', 'vous connaissez', 'ils connaissent']);
    expect(t('connaître')['Passé composé']![0], "j'ai connu");
    expect(t('reconnaître')['Futur simple']![0], 'je reconnaîtrai');
    expect(t('paraître')['Présent']![2], 'il paraît');
    expect(t('disparaître')['Passé composé']![2], 'il a disparu');
    expect(t('naître')['Passé composé']![2], 'il est né');
    expect(t('vivre')['Passé composé']![0], "j'ai vécu");
    expect(t('survivre')['Passé composé']![0], "j'ai survécu");
    expect(t('suivre')['Présent']![0], 'je suis');
    expect(t('poursuivre')['Passé composé']![2], 'il a poursuivi');
    expect(t('recevoir')['Présent']![5], 'ils reçoivent');
    expect(t('apercevoir')['Présent']![0], "j'aperçois");
    expect(t('décevoir')['Passé composé']![0], "j'ai déçu");
    expect(t('boire')['Présent']![3], 'nous buvons');
    expect(t('craindre')['Présent'], ['je crains', 'tu crains', 'il craint', 'nous craignons', 'vous craignez', 'ils craignent']);
    expect(t('craindre')['Passé composé']![0], "j'ai craint");
    expect(t('peindre')['Imparfait']![0], 'je peignais');
    expect(t('joindre')['Futur simple']![0], 'je joindrai');
    expect(t('éteindre')['Passé composé']![0], "j'ai éteint");
    expect(t('résoudre')['Présent']![2], 'il résout');
    expect(t('résoudre')['Passé composé']![0], "j'ai résolu");
    expect(t('conduire')['Passé composé']![0], "j'ai conduit");
    expect(t('construire')['Présent']![3], 'nous construisons');
    expect(t('traduire')['Futur simple']![2], 'il traduira');
    expect(t('nuire')['Passé composé']![0], "j'ai nui");
    expect(t('plaire')['Présent']![2], 'il plaît');
    expect(t('taire')['Présent']![2], 'il tait');
    expect(t('rire')['Imparfait']![3], 'nous riions');
    expect(t('sourire')['Présent']![0], 'je souris');
    expect(t('battre')['Présent']![2], 'il bat');
    expect(t('combattre')['Passé composé']![0], "j'ai combattu");
    expect(t('valoir')['Futur simple']![2], 'il vaudra');
    expect(t('vendre')['Présent'], ['je vends', 'tu vends', 'il vend', 'nous vendons', 'vous vendez', 'ils vendent']);
    expect(t('vendre')['Passé composé']![0], "j'ai vendu");
    expect(t('attendre')['Futur simple']![0], "j'attendrai");
    expect(t('répondre')['Subjonctif présent']![0], 'que je réponde');
    expect(t('descendre')['Passé composé']![0], 'je suis descendu');
    expect(t('perdre')['Présent']![2], 'il perd');
    expect(t('rompre')['Présent']![2], 'il rompt');
    expect(t('interrompre')['Passé composé']![0], "j'ai interrompu");
    expect(t('vaincre')['Présent']![2], 'il vainc');
    expect(t('convaincre')['Présent']![3], 'nous convainquons');
    expect(t('conclure')['Futur simple']![0], 'je conclurai');
    expect(t('inclure')['Passé composé']![0], "j'ai inclus");
    expect(t('prévoir')['Futur simple']![0], 'je prévoirai');
    expect(t('revoir')['Futur simple']![0], 'je reverrai');
    expect(t('interdire')['Présent']![4], 'vous interdisez');
    expect(t('redire')['Présent']![4], 'vous redites');
    expect(t('satisfaire')['Présent']![4], 'vous satisfaites');
    expect(t('suffire')['Passé composé']![0], "j'ai suffi");
    expect(t('haïr')['Présent']![0], 'je hais');
    expect(t('haïr')['Présent']![3], 'nous haïssons');
    expect(t('pouvoir')[imp], ['—', '—', '—']);
  });

  test('verbes pronominaux', () {
    final lever = conjugate('se lever')!;
    expect(lever.verb, 'se lever');
    expect(lever.tenses['Présent'], ['je me lève', 'tu te lèves', 'il se lève', 'nous nous levons', 'vous vous levez', 'ils se lèvent']);
    expect(lever.tenses['Passé composé']![0], 'je me suis levé');
    expect(lever.tenses['Passé composé']![1], "tu t'es levé");
    expect(lever.tenses['Passé composé']![2], "il s'est levé");
    expect(lever.tenses['Passé composé']![3], 'nous nous sommes levés');
    expect(lever.tenses['Subjonctif présent']![0], 'que je me lève');
    expect(lever.tenses[imp], ['lève-toi', 'levons-nous', 'levez-vous']);

    final asseoir = conjugate("s'asseoir")!;
    expect(asseoir.verb, "s'asseoir");
    expect(asseoir.tenses['Présent']![0], "je m'assieds");
    expect(asseoir.tenses['Présent']![2], "il s'assied");
    expect(asseoir.tenses[imp], ['assieds-toi', 'asseyons-nous', 'asseyez-vous']);
    expect(conjugate('s’appeler')!.tenses['Présent']![0], "je m'appelle");
    expect(conjugate('se souvenir')!.tenses['Passé composé']![0], 'je me suis souvenu');
    expect(conjugate('se hâter')!.tenses['Présent']![0], 'je me hâte');
  });
}
