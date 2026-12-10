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
      ],
    ),
  ],
);
