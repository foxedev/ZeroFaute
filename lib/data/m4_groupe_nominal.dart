import '../models/lesson.dart';
import 'helpers.dart';

final module4 = CourseModule(
  id: 'm4',
  title: 'Accords dans le groupe nominal',
  emoji: '🧩',
  goal: 'Pluriel des noms, féminin et pluriel des adjectifs, couleurs et nombres.',
  lessons: [
    Lesson(
      id: 'm4l1',
      title: 'Le pluriel des noms',
      subtitle: 's, x, aux : règles et exceptions',
      rules: const [
        RuleCard(
          'Règle générale et x',
          'En général, on ajoute un « s ». Les noms en -eau, -au, -eu prennent un « x » '
              '(bateaux, tuyaux, cheveux), sauf landau, sarrau, bleu, pneu, émeu, lieu (poisson) qui prennent un « s ». '
              'Sept noms en -ou prennent un « x » : bijou, caillou, chou, genou, hibou, joujou, pou.',
          examples: ['des bateaux', 'des pneus', 'des bijoux', 'des clous'],
          tip: 'Retenez la phrase : « Bijou, caillou, chou, genou, hibou, joujou, pou : des x partout ! »',
        ),
        RuleCard(
          '-al et -ail',
          'Les noms en -al font -aux (cheval → chevaux), sauf bal, carnaval, festival, récital, régal, chacal, narval, cérémonial : -als. '
              'Les noms en -ail font -ails (détails), sauf travail, vitrail, corail, émail, soupirail, bail, vantail, '
              'ventail : -aux.',
          examples: ['des chevaux', 'des festivals', 'des détails', 'des travaux'],
        ),
        RuleCard(
          'Invariables',
          'Les noms qui se terminent par -s, -x, -z ne changent pas au pluriel : un nez → des nez, une souris → des souris.',
        ),
      ],
      exercises: [
        qcm('Pluriel de « un cheval » :', ['des chevals', 'des chevaux', 'des chevaus'], 1, '-al → -aux.'),
        qcm('Pluriel de « un festival » :', ['des festivaux', 'des festivals'], 1, 'Exception : -als.'),
        qcm('Pluriel de « un bijou » :', ['des bijous', 'des bijoux'], 1, 'Un des sept noms en -ou qui prennent un x.'),
        qcm('Pluriel de « un clou » :', ['des clous', 'des cloux'], 0, 'Clou n\'est pas dans la liste : -s.'),
        qcm('Pluriel de « un pneu » :', ['des pneus', 'des pneux'], 0, 'Exception : pneu prend un s.'),
        qcm('Pluriel de « un travail » :', ['des travails', 'des travaux'], 1, 'Exception : travail → travaux.'),
        typed('un journal → des ___', ['journaux'], '-al → -aux.'),
        typed('un bal → des ___', ['bals'], 'Exception : bals.'),
        vf('Le pluriel de « un nez » est « des nez ».', true, 'Nom en -z : invariable.'),
        assoc('Associez chaque singulier à son pluriel.',
            ['un cheval|des chevaux', 'un chou|des choux', 'un détail|des détails', 'un hôpital|des hôpitaux', 'un carnaval|des carnavals'],
            'Retenez les exceptions : -als et -ails.'),
        err('Les chevals galopent dans le pré.', 1, 'chevaux', 'cheval → chevaux.'),
        typed('un bateau → des ___', ['bateaux'], '-eau → -eaux.'),
        typed('un genou → des ___', ['genoux'], 'Un des sept noms en -ou qui prennent un x.'),
        typed('un éventail → des ___', ['éventails'], '-ail → -ails (sauf travail, vitrail, corail…).'),
        qcm('Pluriel de « un landau » :', ['des landaus', 'des landaux'], 0, 'Exception : landaus.'),
        spot('Les {hibous|hiboux} chassent la nuit.', 'Hibou fait partie des sept noms en -ou qui prennent un x.'),
      ],
    ),
    Lesson(
      id: 'm4l2',
      title: 'Adjectifs, couleurs et nombres',
      subtitle: 'Féminin, pluriel, couleurs invariables, vingt et cent',
      rules: const [
        RuleCard(
          'Le féminin des adjectifs',
          'On ajoute un « e » (petit → petite). Cas particuliers : -eux → -euse (heureuse), -if → -ive (sportive), '
              '-er → -ère (légère), -on → -onne (bonne), -el → -elle (réelle), -eur → -euse ou -rice (trompeuse, créatrice).',
          examples: ['heureux → heureuse', 'actif → active', 'léger → légère', 'créateur → créatrice'],
        ),
        RuleCard(
          'Les couleurs',
          'Les adjectifs de couleur simples s\'accordent (des robes rouges). '
              'Les noms employés comme couleur sont invariables (des chaussures marron, des yeux noisette, des robes orange). '
              'Les couleurs composées restent invariables (des yeux bleu clair). '
              'Exceptions : rose, mauve, pourpre, écarlate, fauve s\'accordent.',
          examples: ['des rubans rouges', 'des sacs marron', 'des yeux bleu clair', 'des roses roses'],
        ),
        RuleCard(
          'Vingt, cent, mille',
          '« Vingt » et « cent » prennent un « s » quand ils sont multipliés et ne sont pas suivis d\'un autre nombre : '
              'quatre-vingts, deux cents ; mais quatre-vingt-deux, deux cent trois. « Mille » est invariable : deux mille.',
          examples: ['quatre-vingts', 'quatre-vingt-trois', 'trois cents', 'trois cent deux', 'deux mille'],
        ),
      ],
      exercises: [
        gap('Elle est très ___.', ['heureux', 'heureuse'], 1, 'Féminin : heureuse.'),
        gap('Cette sportive est très ___.', ['actif', 'active'], 1, 'Féminin en -ive.'),
        gap('Des chaussures ___.', ['marron', 'marrons'], 0, 'Nom employé comme couleur : invariable.'),
        gap('Des rubans ___.', ['rouge', 'rouges'], 1, 'Adjectif de couleur simple : accord.'),
        qcm('Quelle phrase est correcte ?', [
          'Elle a les yeux bleus clairs.',
          'Elle a les yeux bleu clair.',
          'Elle a les yeux bleu clairs.'
        ], 1, 'Couleur composée : invariable.'),
        qcm('Comment écrit-on 80 ?', ['quatre-vingt', 'quatre-vingts', 'quatres-vingts'], 1, 'Multiplié et non suivi : un s.'),
        qcm('Comment écrit-on 300 ?', ['trois cent', 'trois cents', 'trois-cents'], 1, 'Cent multiplié, non suivi : cents.'),
        qcm('Comment écrit-on 302 ?', ['trois cents deux', 'trois cent deux', 'trois cents-deux'], 1, 'Cent suivi d\'un nombre : invariable.'),
        vf('« Mille » prend un « s » au pluriel.', false, 'Mille est invariable : deux mille.'),
        err('Elle porte des robes oranges.', 4, 'orange.', 'Nom employé comme couleur : invariable.'),
        typed('Cette femme est très (créateur) ___.', ['créatrice'], 'Féminin de créateur : créatrice.'),
        gap('Des robes ___.', ['rose', 'roses'], 1, 'Exception : rose s\'accorde.'),
        gap('Des vestes ___ foncé.', ['vert', 'verts'], 0, 'Couleur composée : invariable.'),
        typed('Une réponse (exact) ___', ['exacte'], 'Féminin : + e.'),
        typed('Une huile (naturel) ___', ['naturelle'], '-el → -elle.'),
        spot('Elle porte des chaussettes {oranges|orange}.', 'Nom employé comme couleur : invariable.'),
      ],
    ),
    Lesson(
      id: 'm4l3',
      title: 'Noms composés, demi, nu, même',
      subtitle: 'Les accords qui piègent même les bons élèves',
      rules: const [
        RuleCard(
          'Le pluriel des noms composés',
          'Seuls les noms et les adjectifs peuvent prendre la marque du pluriel. Les verbes, adverbes et prépositions restent invariables. '
              'Avec « de » entre deux noms, seul le premier varie.',
          examples: [
            'des choux-fleurs (nom + nom)',
            'des coffres-forts (nom + adjectif)',
            'des arrière-pensées (adverbe + nom)',
            'des tire-bouchons (verbe + nom)',
            'des chefs-d\'œuvre (nom + de + nom)',
          ],
        ),
        RuleCard(
          'demi et nu',
          'Avant le nom : invariables et suivis d\'un trait d\'union (une demi-heure, nu-pieds). '
              'Après le nom : « demi » s\'accorde en genre seulement (deux heures et demie) ; « nu » s\'accorde normalement (pieds nus).',
          examples: ['une demi-heure', 'trois heures et demie', 'nu-tête', 'les bras nus'],
        ),
        RuleCard(
          'même',
          'Adverbe (= aussi, jusqu\'à) : invariable. Adjectif (= identique, ou après un pronom) : il s\'accorde.',
          examples: ['Même les enfants ont ri.', 'les mêmes livres', 'eux-mêmes', 'elles-mêmes'],
        ),
      ],
      exercises: [
        qcm('Pluriel de « un chou-fleur » :', ['des chou-fleurs', 'des choux-fleurs', 'des choux-fleur'], 1, 'Nom + nom : les deux varient.'),
        qcm('Pluriel de « un coffre-fort » :', ['des coffres-forts', 'des coffre-forts', 'des coffres-fort'], 0, 'Nom + adjectif : les deux varient.'),
        qcm('Pluriel de « un chef-d\'œuvre » :', ['des chef-d\'œuvres', 'des chefs-d\'œuvre', 'des chefs-d\'œuvres'], 1, 'Nom + de + nom : seul le premier varie.'),
        qcm('Pluriel de « une arrière-pensée » :', ['des arrières-pensées', 'des arrière-pensées', 'des arrière-pensée'], 1, '« Arrière » est un adverbe : invariable.'),
        qcm('Pluriel de « un tire-bouchon » :', ['des tires-bouchons', 'des tire-bouchons', 'des tire-bouchon'], 1, 'Le verbe « tire » ne varie pas.'),
        gap('Nous avons attendu une ___.', ['demi-heure', 'demie-heure', 'demi heure'], 0, 'Avant le nom : invariable + trait d\'union.'),
        gap('Il est trois heures et ___.', ['demi', 'demie'], 1, 'Après le nom : accord en genre avec « heure ».'),
        gap('Il a mangé deux pains et ___.', ['demi', 'demis'], 0, 'Après le nom : accord en genre seulement, jamais en nombre.'),
        gap('Ils marchent ___ sur la plage.', ['nu-pieds', 'nus-pieds', 'nu pieds'], 0, 'Avant le nom : invariable + trait d\'union.'),
        gap('Ils marchent pieds ___.', ['nu', 'nus'], 1, 'Après le nom : accord.'),
        gap('___ les enfants ont ri.', ['Même', 'Mêmes'], 0, 'Adverbe (= aussi) : invariable.'),
        gap('Ils ont les ___ chaussures.', ['même', 'mêmes'], 1, 'Adjectif (= identiques) : accord.'),
        gap('Elles l\'ont fait elles-___.', ['même', 'mêmes'], 1, 'Après un pronom pluriel : mêmes.'),
        spot('Nous partirons dans une {demie-heure|demi-heure}.', 'Avant le nom : demi invariable.'),
        vf('Dans « des arrière-pensées », « arrière » prend un s.', false, '« Arrière » est un adverbe : invariable.'),
      ],
    ),
  ],
);
