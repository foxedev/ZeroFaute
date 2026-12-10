import '../models/lesson.dart';
import 'helpers.dart';

final module9 = CourseModule(
  id: 'm9',
  title: 'Ponctuation et typographie',
  emoji: '✒️',
  goal: 'Virgules, espaces, majuscules, nombres et abréviations.',
  lessons: [
    Lesson(
      id: 'm9l1',
      title: 'La ponctuation',
      subtitle: 'Virgule, point-virgule, deux-points, suspension',
      rules: const [
        RuleCard(
          'La virgule',
          'On l\'emploie dans une énumération, avant et après une apposition, après un complément placé en tête de phrase, '
              'après une interjection. Jamais entre le sujet et son verbe, et pas avant « et » dans une énumération.',
          examples: ['Pierre, mon voisin, habite ici.', 'Demain, nous partons.', 'du pain, du lait et des œufs'],
          tip: 'Si vous pouvez supprimer le groupe sans casser la phrase, entourez-le de virgules.',
        ),
        RuleCard(
          'Point-virgule, deux-points, suspension',
          'Le point-virgule relie deux idées proches. Les deux-points introduisent une explication, une énumération, une citation. '
              'Les points de suspension sont toujours trois ; avec « etc. » on ne les ajoute pas.',
          examples: ['Il pleut ; nous restons.', 'Il y a trois choix : A, B ou C.', 'pommes, poires, etc.'],
        ),
      ],
      exercises: [
        vf('On met une virgule entre le sujet et le verbe.', false, 'Jamais de virgule entre le sujet et le verbe.'),
        vf('On écrit « etc... ».', false, 'On écrit « etc. » : le point abréviatif suffit.'),
        qcm('Où placer les virgules ?', [
          'Pierre, mon voisin habite ici.',
          'Pierre, mon voisin, habite ici.',
          'Pierre mon voisin, habite ici.'
        ], 1, 'L\'apposition « mon voisin » est entourée de virgules.'),
        qcm('Quelle phrase est correctement ponctuée ?', [
          'Demain, nous irons à la mer.',
          'Demain nous, irons à la mer.'
        ], 0, 'Virgule après le complément de temps en tête de phrase.'),
        err('Les élèves, applaudissent le professeur.', 1, 'élèves', 'Pas de virgule entre le sujet et le verbe.'),
        qcm('Après un point, on met :', ['une minuscule', 'une majuscule'], 1, 'Après un point, la phrase suivante commence par une majuscule.'),
        typed('Ajoutez la ponctuation : Pierre mon voisin habite ici', ['Pierre, mon voisin, habite ici.'],
            'Apposition entre virgules, point final.'),
        order(['Il', 'a', 'acheté', 'du', 'pain,', 'du', 'lait', 'et', 'des', 'œufs.'], 'Pas de virgule avant « et » dans une énumération.'),
        assoc('Associez chaque signe à son usage.',
            [',|énumération', ';|relier deux idées proches', ':|introduire une explication', '…|phrase inachevée', '« »|citation'],
            'Chaque signe a une fonction précise.'),
      ],
    ),
    Lesson(
      id: 'm9l2',
      title: 'Typographie française',
      subtitle: 'Espaces, majuscules, nombres, abréviations',
      rules: const [
        RuleCard(
          'Les espaces',
          'En français, on met une espace (insécable de préférence) avant ; : ! ? et à l\'intérieur des guillemets « comme ceci ». '
              'Pas d\'espace avant la virgule et le point. Toujours une espace après.',
          examples: ['Que dis-tu ?', 'Attention : danger !', '« Bonjour », dit-il.'],
        ),
        RuleCard(
          'Majuscules et minuscules',
          'Majuscule : début de phrase, noms propres, habitants (un Français), titres d\'œuvres (Le Petit Prince). '
              'Minuscule : jours, mois, langues, adjectifs de nationalité, points cardinaux (le nord de la France).',
          examples: ['lundi 4 mars', 'Il parle français.', 'un Italien / un livre italien'],
        ),
        RuleCard(
          'Nombres, heures, abréviations',
          'Espace pour les milliers : 1 000, virgule pour les décimales : 3,5. '
              'On écrit 2e, 1er, 3es (pas 2ème). Heures : 14 h 30. '
              'Abréviations : M., Mme, Mlle, n°, etc.',
          examples: ['1 250,50 €', '2e étage', '14 h 30', 'Mme Dupont'],
        ),
      ],
      exercises: [
        vf('La forme correcte est « 2e » et non « 2ème ».', true, 'On écrit 2e, 3e, 4e…'),
        qcm('Quelle phrase est correcte ?', ['Nous partons le 3 Mai.', 'Nous partons le 3 mai.'], 1, 'Les mois s\'écrivent sans majuscule.'),
        qcm('Quelle phrase est correcte ?', ['Il parle Français.', 'Il parle français.'], 1, 'Les langues s\'écrivent en minuscule.'),
        qcm('Quelle écriture est correcte ?', ['Que dis-tu?', 'Que dis-tu ?'], 1, 'Espace avant le point d\'interrogation.'),
        err('Mon rendez-vous est Lundi matin.', 3, 'lundi', 'Les jours s\'écrivent en minuscule.'),
        typed('Abrégez « deuxième » : ___', ['2e'], 'On écrit 2e.'),
        typed('Écrivez en abrégé « quatorze heures trente » : ___', ['14 h 30'], 'Format : 14 h 30.'),
        qcm('Comment abrège-t-on « Madame » ?', ['Mme', 'Mme.', 'Md.'], 0, 'Pas de point : Mme.'),
        vf('En français, on met une espace avant « ; », « : », « ! » et « ? ».', true, 'Espace insécable avant les signes doubles.'),
        qcm('Quelle écriture est correcte ?', ['1000', '1 000', '1,000'], 1, 'Espace pour les milliers, virgule pour les décimales.'),
      ],
    ),
  ],
);
