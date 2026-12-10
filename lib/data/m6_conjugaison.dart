import '../models/lesson.dart';
import 'helpers.dart';

final module6 = CourseModule(
  id: 'm6',
  title: 'Conjugaison',
  emoji: '⏳',
  goal: 'Présent, imparfait, passé composé, futur, conditionnel, impératif et subjonctif.',
  lessons: [
    Lesson(
      id: 'm6l1',
      title: 'Le présent de l\'indicatif',
      subtitle: 'Terminaisons et verbes à particularités',
      rules: const [
        RuleCard(
          'Les terminaisons',
          'Verbes en -er : e, es, e, ons, ez, ent. Autres verbes : souvent s, s, t (ou d), ons, ez, ent. '
              'Les verbes en -dre gardent le d à la 3e personne : il prend, il répond.',
          examples: ['j\'aime, tu aimes, il aime', 'je finis, il finit', 'il prend, il rend'],
        ),
        RuleCard(
          'Les exceptions à retenir',
          'À « vous » : -ez sauf vous faites, vous dites, vous êtes. À « ils » : -ent sauf ils ont, ils sont, ils font, ils vont. '
              'Je peux, tu peux, il peut (x et t).',
          examples: ['vous faites', 'vous dites', 'ils vont', 'tu peux'],
          tip: 'Les trois « -tes » : êtes, faites, dites. Les quatre « -ont » : ont, sont, font, vont.',
        ),
        RuleCard(
          'Particularités orthographiques',
          'Verbes en -cer : nous commençons (ç). Verbes en -ger : nous mangeons (e). '
              'Verbes en -yer : il paie / paye, ils envoient. Jeter, appeler : double consonne devant un e muet (je jette, j\'appelle) ; '
              'acheter, geler : accent grave (j\'achète, il gèle).',
          examples: ['nous commençons', 'nous mangeons', 'je jette', 'j\'achète'],
        ),
      ],
      exercises: [
        typed('Nous (manger) ___ ensemble.', ['mangeons'], 'Verbe en -ger : on garde le « e » devant « o ».'),
        typed('Vous (dire) ___ la vérité.', ['dites'], 'Exception : vous dites.'),
        typed('Il (prendre) ___ le train.', ['prend'], 'Verbe en -dre : il prend (avec d).'),
        typed('Tu (jeter) ___ les papiers.', ['jettes'], 'Jeter : double t devant un e muet.'),
        typed('Elle (acheter) ___ du pain.', ['achète'], 'Acheter : accent grave devant un e muet.'),
        typed('Ils (aller) ___ à l\'école.', ['vont'], 'Exception : ils vont.'),
        qcm('Tu (pouvoir) ___ venir demain.', ['peut', 'peux', 'peu'], 1, 'Tu peux : terminaison -x.'),
        gap('Nous ___ le cours à neuf heures.', ['commençons', 'commencons', 'commenceons'], 0, 'Verbe en -cer : ç devant o.'),
        vf('À la 2e personne du pluriel, le verbe finit toujours par -ez.', false, 'Exceptions : vous faites, dites, êtes.'),
        err('Vous faisez du bon travail.', 1, 'faites', 'Exception : vous faites.'),
        assoc('Associez chaque pronom à la forme du verbe être.',
            ['je|suis', 'tu|es', 'nous|sommes', 'vous|êtes', 'ils|sont'], 'Être est très irrégulier : à connaître par cœur.'),
        typed('Je (finir) ___ mon travail.', ['finis'], 'Verbe en -ir (type finir) : je finis.'),
        typed('Vous (être) ___ en avance.', ['êtes'], 'Exception : vous êtes.'),
        typed('Ils (faire) ___ du sport.', ['font'], 'Exception : ils font.'),
        typed('Il (répondre) ___ au téléphone.', ['répond'], 'Verbe en -dre : il répond (avec d).'),
        spot('Tu {peut|peux} venir et il {peux|peut} rester.', 'Tu peux (x), il peut (t).'),
      ],
    ),
    Lesson(
      id: 'm6l2',
      title: 'Imparfait et passé composé',
      subtitle: 'Radical + ais / auxiliaire + participe',
      rules: const [
        RuleCard(
          'L\'imparfait',
          'On prend le radical de « nous » au présent, puis on ajoute : ais, ais, ait, ions, iez, aient. '
              'Verbes en -ier : double i à nous et vous (nous étudiions). Verbes en -ger/-cer : je mangeais, je commençais.',
          examples: ['je jouais', 'nous finissions', 'nous étudiions', 'il mangeait'],
        ),
        RuleCard(
          'Le passé composé',
          'Auxiliaire avoir ou être au présent + participe passé. '
              'Être pour : aller, venir, arriver, partir, entrer, sortir, monter, descendre, naître, mourir, rester, tomber, '
              'retourner, devenir, passer (parfois) et tous les verbes pronominaux.',
          examples: ['J\'ai mangé.', 'Elle est tombée.', 'Nous nous sommes levés.'],
          tip: 'Repère : ce sont surtout des verbes de déplacement (aller, venir, partir, arriver, entrer, sortir, monter, descendre, tomber) '
              'ou de changement d\'état (naître, mourir, devenir, rester).',
        ),
      ],
      exercises: [
        typed('Quand j\'étais petit, je (jouer) ___ dehors.', ['jouais'], 'Imparfait : jou + ais.'),
        typed('Il (manger) ___ une pomme tous les jours (imparfait).', ['mangeait'], 'Verbe en -ger : on garde le « e » devant « a ».'),
        typed('Nous (étudier) ___ à l\'époque (imparfait).', ['étudiions'], 'Verbe en -ier : nous étudi + ions.'),
        gap('Elle ___ tombée dans l\'escalier.', ['a', 'est'], 1, '« Tomber » se conjugue avec être.'),
        gap('Nous ___ mangé au restaurant.', ['avons', 'sommes'], 0, '« Manger » se conjugue avec avoir.'),
        gap('Ils ___ partis hier.', ['ont', 'sont'], 1, '« Partir » se conjugue avec être.'),
        gap('Je ___ arrivé en retard.', ['ai', 'suis'], 1, '« Arriver » se conjugue avec être.'),
        err('Il a allé au marché ce matin.', 1, 'est', '« Aller » se conjugue avec être : il est allé.'),
        vf('Le verbe « rester » se conjugue avec l\'auxiliaire avoir.', false, '« Rester » prend être : je suis resté.'),
        qcm('Imparfait de « finir », à « nous » :', ['finissions', 'finissons', 'finisions'], 0, 'Radical de nous finissons + ions.'),
        order(['Hier,', 'nous', 'sommes', 'allés', 'au', 'cinéma.'], 'Passé composé avec être : accord avec le sujet.'),
        typed('Nous (commencer) ___ toujours à huit heures. (imparfait)', ['commencions'], 'Pas de cédille devant i : nous commencions.'),
        typed('Je (manger) ___ souvent chez ma grand-mère. (imparfait)', ['mangeais'], 'Verbe en -ger : e devant a.'),
        gap('Elle ___ née en 2001.', ['a', 'est'], 1, '« Naître » se conjugue avec être.'),
        gap('Ils ___ restés chez eux.', ['ont', 'sont'], 1, '« Rester » se conjugue avec être.'),
        spot('Nous {avons|sommes} partis tôt ce matin.', '« Partir » se conjugue avec être.'),
      ],
    ),
    Lesson(
      id: 'm6l3',
      title: 'Futur et conditionnel',
      subtitle: 'rai / rais : ne plus se tromper',
      rules: const [
        RuleCard(
          'Formation',
          'Futur : infinitif (ou radical irrégulier) + ai, as, a, ons, ez, ont. '
              'Conditionnel présent : même radical + ais, ais, ait, ions, iez, aient.',
          examples: ['je chanterai / je chanterais', 'j\'irai / j\'irais', 'il pourra / il pourrait'],
          tip: 'Test : mettez « tu » à la place de « je » : tu iras (futur) ou tu irais (conditionnel).',
        ),
        RuleCard(
          'Radicaux irréguliers',
          'aller → ir-, avoir → aur-, être → ser-, faire → fer-, pouvoir → pourr-, savoir → saur-, voir → verr-, '
              'envoyer → enverr-, venir → viendr-, vouloir → voudr-, devoir → devr-.',
        ),
        RuleCard(
          'Après « si »',
          'Après « si » : jamais de futur ni de conditionnel. Si + présent → futur ; si + imparfait → conditionnel.',
          examples: ['Si tu viens, nous irons au parc.', 'Si j\'avais le temps, je lirais plus.'],
        ),
      ],
      exercises: [
        typed('Demain, je (aller) ___ au marché.', ['irai'], 'Futur irrégulier : j\'irai.'),
        typed('Si j\'avais de l\'argent, je (voyager) ___ partout.', ['voyagerais'], 'Si + imparfait → conditionnel.'),
        typed('Il (pouvoir) ___ venir demain.', ['pourra'], 'Futur de pouvoir : pourr- + a.'),
        typed('Nous (voir) ___ bien demain.', ['verrons'], 'Futur de voir : verr-.'),
        gap('Si tu viens, nous ___ au parc.', ['irons', 'irions'], 0, 'Si + présent → futur.'),
        gap('Si j\'avais le temps, je ___ plus.', ['lirai', 'lirais'], 1, 'Si + imparfait → conditionnel.'),
        qcm('Quelle phrase est correcte ?', [
          'Si j\'aurais su, je serais venu.',
          'Si j\'avais su, je serais venu.',
          'Si j\'avais su, je serai venu.'
        ], 1, 'Après « si » : jamais de conditionnel.'),
        err('Si tu viendrais demain, je serais content.', 2, 'venais', 'Après « si » : imparfait, pas conditionnel.'),
        vf('Le futur de « envoyer » est « j\'enverrai ».', true, 'Radical irrégulier : enverr-.'),
        typed('Je (faire) ___ mes devoirs demain.', ['ferai'], 'Futur de faire : fer-.'),
        typed('Tu (être) ___ content demain.', ['seras'], 'Futur de être : ser-.'),
        typed('J\'(aimer) ___ voyager plus souvent. (conditionnel)', ['aimerais'], 'Souhait : conditionnel présent.'),
        typed('Nous (envoyer) ___ la lettre demain.', ['enverrons'], 'Futur irrégulier : enverr-.'),
        gap('Demain, je ___ te voir.', ['viendrai', 'viendrais'], 0, 'Action future certaine : futur (tu viendras).'),
        spot('Si tu {viendras|viens} demain, nous irons au cinéma.', 'Après « si » : présent, pas de futur.'),
      ],
    ),
    Lesson(
      id: 'm6l4',
      title: 'Impératif et subjonctif',
      subtitle: 'Donner un ordre, exprimer un souhait ou un doute',
      rules: const [
        RuleCard(
          'L\'impératif',
          'Pas de pronom sujet. À la 2e personne du singulier, les verbes en -er perdent leur « s » : mange, va, ouvre, cueille. '
              'Mais on garde le « s » devant « y » et « en » : vas-y, manges-en. '
              'Être, avoir, savoir, vouloir : sois, aie, sache, veuille.',
          examples: ['Mange tes légumes !', 'Vas-y !', 'Sois sage !', 'Aie confiance.'],
        ),
        RuleCard(
          'Le subjonctif présent',
          'Après il faut que, vouloir que, pour que, afin que, avant que, bien que, quoique, à condition que, je ne pense pas que. '
              'Après « après que » : indicatif ! Après « je pense que » : indicatif.',
          examples: ['Il faut que tu sois à l\'heure.', 'Bien qu\'il soit fatigué…', 'Après qu\'il est parti…'],
          tip: 'Aux verbes en -er, il ressemble à l\'indicatif sauf à nous et vous : que nous mangions.',
        ),
      ],
      exercises: [
        typed('___ (manger) des fruits, tu seras en forme.', ['Mange'], 'Impératif en -er : pas de « s ».'),
        typed('___ (être) sage !', ['Sois'], 'Impératif de être : sois, soyons, soyez.'),
        typed('___-y ! (aller, 2e pers. du singulier)', ['Vas'], '« s » de liaison devant « y » : vas-y.'),
        typed('Il faut que tu (être) ___ à l\'heure.', ['sois'], 'Subjonctif de être : que tu sois.'),
        typed('Pour qu\'ils (pouvoir) ___ venir, il faut les prévenir.', ['puissent'], 'Subjonctif de pouvoir : qu\'ils puissent.'),
        gap('Il faut que nous ___ ce travail.', ['finissons', 'finissions'], 1, 'Subjonctif : que nous finissions.'),
        gap('Bien qu\'il ___ fatigué, il travaille.', ['est', 'soit'], 1, '« Bien que » + subjonctif.'),
        gap('Après qu\'il ___ parti, nous avons mangé.', ['soit', 'est'], 1, '« Après que » + indicatif.'),
        gap('Je veux que tu ___ la vérité.', ['sais', 'saches'], 1, 'Vouloir que + subjonctif.'),
        gap('Il faut que j\'___ du courage.', ['ai', 'aie'], 1, 'Subjonctif de avoir : que j\'aie.'),
        vf('On emploie le subjonctif après « après que ».', false, 'Après « après que » : indicatif.'),
        err('Il faut que tu fais attention.', 4, 'fasses', 'Il faut que + subjonctif : que tu fasses.'),
        typed('Il faut que vous (faire) ___ attention.', ['fassiez'], 'Subjonctif de faire : que vous fassiez.'),
        typed('Je veux qu\'il (venir) ___ demain.', ['vienne'], 'Subjonctif de venir : qu\'il vienne.'),
        gap('___ tes légumes !', ['Manges', 'Mange'], 1, 'Impératif des verbes en -er : pas de s.'),
        spot('Il faut que tu {vas|ailles} chez le médecin.', 'Il faut que + subjonctif : que tu ailles.'),
      ],
    ),
    Lesson(
      id: 'm6l5',
      title: '-ai ou -ais ? Passé simple et plus-que-parfait',
      subtitle: 'Les temps du récit',
      rules: const [
        RuleCard(
          '-ai ou -ais ?',
          'À la 1re personne du singulier des verbes en -er, le passé simple finit par -ai (je chantai) et l\'imparfait par -ais (je chantais). '
              'Le passé simple raconte une action brève, de premier plan ; l\'imparfait décrit ou exprime une habitude.',
          examples: ['Soudain, je tombai.', 'Chaque jour, je marchais.'],
          tip: 'Test : passez à « il ». Il tomba (passé simple) → je tombai ; il marchait (imparfait) → je marchais.',
        ),
        RuleCard(
          'Le passé simple',
          'Verbes en -er : ai, as, a, âmes, âtes, èrent (il chanta, ils chantèrent). '
              'Autres : -it (il finit, il prit, il fit, il dit), -ut (il fut, il eut, il put, il voulut), -int (il vint, il tint).',
          examples: ['il chanta', 'il finit', 'il fut', 'il eut', 'il vint'],
          tip: 'Pas d\'accent circonflexe à « il » : il fut. L\'accent est au subjonctif imparfait (qu\'il fût).',
        ),
        RuleCard(
          'Plus-que-parfait et passé antérieur',
          'Plus-que-parfait : auxiliaire à l\'imparfait + participe passé (j\'avais mangé, elle était partie). '
              'Passé antérieur : auxiliaire au passé simple + participe passé (quand il eut fini…).',
          examples: ['Nous avions fini avant midi.', 'Quand il eut fini, il sortit.'],
        ),
      ],
      exercises: [
        gap('Hier, quand j\'___ à la gare, le train partait.', ['arrivai', 'arrivais'], 0, 'Action brève de premier plan : il arriva → j\'arrivai.'),
        gap('Chaque matin, je ___ jusqu\'à l\'école.', ['marchai', 'marchais'], 1, 'Habitude : il marchait → je marchais.'),
        gap('Soudain, j\'___ un bruit.', ['entendis', 'entendais'], 0, 'Action soudaine : passé simple.'),
        typed('Il (être, passé simple) ___ surpris.', ['fut'], 'Passé simple de être : il fut.'),
        typed('Ils (avoir, passé simple) ___ peur.', ['eurent'], 'Passé simple de avoir : ils eurent.'),
        typed('Elle (venir, passé simple) ___ nous voir.', ['vint'], 'Passé simple de venir : elle vint.'),
        typed('Il (faire, passé simple) ___ demi-tour.', ['fit'], 'Passé simple de faire : il fit.'),
        typed('Ils (chanter, passé simple) ___ toute la nuit.', ['chantèrent'], 'Verbes en -er : ils -èrent.'),
        typed('Nous (finir, plus-que-parfait) ___ avant midi. (deux mots)', ['avions fini'], 'Imparfait de avoir + participe passé.'),
        typed('Elle (partir, plus-que-parfait) ___ quand je suis arrivé. (deux mots)', ['était partie'], 'Imparfait de être + participe accordé.'),
        qcm('Quelle forme est au passé simple ?', ['il prenait', 'il prit', 'il prend'], 1, 'Prendre : il prit.'),
        vf('« Il fut » (passé simple) prend un accent circonflexe.', false, 'Pas d\'accent : il fut. L\'accent est au subjonctif imparfait.'),
        spot('Ils {chantairent|chantèrent} toute la nuit.', 'Passé simple des verbes en -er : -èrent.'),
        spot('Quand il {eu|eut} fini, il sortit.', 'Passé antérieur : il eut fini (avoir au passé simple).'),
        assoc('Associez chaque verbe à sa forme au passé simple.',
            ['être|il fut', 'avoir|il eut', 'faire|il fit', 'venir|il vint', 'prendre|il prit'], 'Formes irrégulières à connaître.'),
      ],
    ),
    Lesson(
      id: 'm6l6',
      title: 'Verbes pièges',
      subtitle: 'peindre, résoudre, courir, appeler, nettoyer, conclure…',
      rules: const [
        RuleCard(
          'Verbes en -indre et -soudre',
          'Ils perdent le d au singulier du présent : je peins, il peint ; je joins, il joint ; je crains, il craint ; je résous, il résout. '
              '(À ne pas confondre avec les verbes en -dre comme prendre : il prend.)',
          examples: ['il peint', 'il joint', 'il craint', 'il résout'],
        ),
        RuleCard(
          'Futurs à double r',
          'courir → je courrai ; mourir → il mourra ; voir → je verrai ; envoyer → j\'enverrai ; pouvoir → je pourrai ; acquérir → j\'acquerrai. '
              'Mais : cueillir → je cueillerai.',
        ),
        RuleCard(
          'Verbes en -eler, -eter et -yer',
          'Appeler, jeter (et leurs dérivés) doublent la consonne devant un e muet : j\'appelle, je jette. '
              'Acheter, geler, peler prennent un accent grave : j\'achète, il gèle. '
              'Les rectifications de 1990 autorisent l\'accent grave pour la plupart des autres verbes en -eler/-eter. '
              'Verbes en -oyer, -uyer : y → i devant un e muet (il nettoie, il essuie) ; en -ayer : les deux (il paie / il paye).',
          examples: ['j\'appelle', 'je jette', 'j\'achète', 'il nettoie', 'il essuie'],
        ),
        RuleCard(
          'Conclure, inclure, exclure',
          'Présent : il conclut, il inclut, il exclut. Participes : conclu(e), exclu(e) mais inclus(e).',
          examples: ['L\'affaire est conclue.', 'Il a été exclu.', 'Le repas est inclus.'],
        ),
      ],
      exercises: [
        typed('Il (peindre) ___ un tableau.', ['peint'], '-indre : il peint (sans d).'),
        typed('Je (résoudre) ___ le problème.', ['résous'], '-soudre : je résous.'),
        typed('Il (joindre) ___ un document au courriel.', ['joint'], '-indre : il joint.'),
        typed('Demain, je (courir) ___ le marathon.', ['courrai'], 'Futur de courir : deux r.'),
        typed('Je (cueillir, futur) ___ des fleurs.', ['cueillerai'], 'Futur de cueillir : je cueillerai.'),
        typed('Il (nettoyer) ___ sa voiture.', ['nettoie'], '-oyer : y → i devant e muet.'),
        typed('Elle (appeler) ___ sa mère.', ['appelle'], 'Appeler : double l devant e muet.'),
        typed('Il (conclure) ___ son discours.', ['conclut'], 'Présent de conclure : il conclut.'),
        gap('Le petit-déjeuner est ___ dans le prix.', ['inclu', 'inclus', 'inclut'], 1, 'Participe passé de inclure : inclus.'),
        gap('Il a été ___ du club.', ['exclu', 'exclus', 'exclut'], 0, 'Participe passé de exclure : exclu.'),
        gap('Je t\'___ le dossier demain.', ['enverrai', 'envoierai', 'envoyerai'], 0, 'Futur irrégulier : j\'enverrai.'),
        qcm('Quelle forme est correcte ?', ['il résoud', 'il résout', 'il résou'], 1, '-soudre : il résout.'),
        qcm('Quelle forme est correcte ?', ['il craind', 'il craint', 'il crain'], 1, '-indre : il craint.'),
        spot('Je {peind|peins} la porte en bleu.', '-indre : je peins.'),
        spot('Elle {essuye|essuie} la vaisselle.', '-uyer : y → i devant e muet.'),
        spot('Il {jete|jette} les papiers à la poubelle.', 'Jeter : double t devant e muet.'),
      ],
    ),
  ],
);
