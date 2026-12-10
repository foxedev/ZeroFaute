import '../models/lesson.dart';
import 'helpers.dart';

final module8 = CourseModule(
  id: 'm8',
  title: 'Orthographe d\'usage',
  emoji: '📚',
  goal: 'Mots piégeux, doubles consonnes, adverbes en -ment.',
  lessons: [
    Lesson(
      id: 'm8l1',
      title: 'Mots piégeux et doubles consonnes',
      subtitle: 'Les mots qu\'on écrit mal… et comment les retenir',
      rules: const [
        RuleCard(
          'Doubles consonnes',
          'Pas de règle absolue, mais des repères : la famille de mots (appeler → appel ; développer ≠ envelopper), '
              'les préfixes ac-, ap-, af-, ef-, of-, at-, ag- souvent suivis d\'une double consonne (accueillir, apparaître, affaire, effort, offrir, attention). '
              'Exceptions : apercevoir, apaiser, aplatir, apitoyer, aboyer, alourdir.',
          examples: ['appartement', 'apparemment', 'développement', 'occasion', 'ennemi', 'apercevoir'],
        ),
        RuleCard(
          'm devant m, b, p',
          'Devant m, b, p, on écrit « m » et non « n » : ampoule, important, emmener, ambition. '
              'Exceptions : bonbon, bonbonne, embonpoint.',
          examples: ['ampoule', 'important', 'emporter'],
        ),
        RuleCard(
          'Orthographe traditionnelle ou rectifiée ?',
          'Les rectifications de 1990 (ognon pour oignon, nénufar pour nénuphar, trois-cents avec trait d\'union…) sont recommandées '
              'par l\'Académie française : les deux graphies sont admises. L\'application utilise la graphie traditionnelle, la plus courante. '
              'Pour un examen précis, vérifiez ses consignes sur ce point.',
        ),
        RuleCard(
          'Mots à retenir',
          'aujourd\'hui (une seule apostrophe, pas de trait d\'union), rythme, intéressant, parmi, quelqu\'un, quelquefois, '
              'dilemme, quand même, sincèrement, réponse, atmosphère, hiver, hôpital.',
        ),
      ],
      exercises: [
        qcm('Quelle est la bonne orthographe ?', ['développement', 'dévelopement', 'devellopement'], 0, 'développer : un l, deux p.'),
        qcm('Quelle est la bonne orthographe ?', ['appartement', 'apartement', 'appartemment'], 0, 'appartement : deux p, un seul m.'),
        qcm('Quelle est la bonne orthographe ?', ['occasion', 'ocasion', 'occassion'], 0, 'Deux c, un seul s.'),
        qcm('Quelle est la bonne orthographe ?', ['rythme', 'rithme', 'rhytme'], 0, 'rythme : y après r, puis th.'),
        qcm('Quelle est la bonne orthographe ?', ['aujourd\'hui', 'aujourdhui', 'aujourd hui'], 0, 'aujourd\'hui : une apostrophe.'),
        qcm('Quelle est la bonne orthographe ?', ['ennemi', 'énnemi', 'enemi'], 0, 'ennemi : deux n.'),
        qcm('Quelle est la bonne orthographe ?', ['intéressant', 'interressant', 'intéresant'], 0, 'intéressant : accent aigu, deux s.'),
        qcm('Quelle est la bonne orthographe ?', ['apercevoir', 'appercevoir'], 0, 'Exception : apercevoir prend un seul p.'),
        err('Elle s\'est apperçue de son erreur.', 2, 'aperçue', 'apercevoir : un seul p.'),
        vf('Devant un « b », on écrit « n » : « enbrasser ».', false, 'Devant m, b, p : on écrit « m » : embrasser.'),
        dictee('Nous avons un appartement très agréable.',
            'appartement : deux p, un m ; très : accent grave ; agréable : accent aigu.'),
      ],
    ),
    Lesson(
      id: 'm8l2',
      title: 'Les adverbes en -ment',
      subtitle: '-emment ou -amment ? gentiment ou gentilment ?',
      rules: const [
        RuleCard(
          'Formation générale',
          'On ajoute -ment au féminin de l\'adjectif : lente → lentement, heureuse → heureusement.',
        ),
        RuleCard(
          '-emment et -amment',
          'Adjectifs en -ent → -emment (évident → évidemment, prudent → prudemment). '
              'Adjectifs en -ant → -amment (constant → constamment, brillant → brillamment). '
              'Exceptions : lentement, présentement.',
          tip: 'Les deux se prononcent [amã]. On retrouve la lettre grâce à l\'adjectif : -ent → emment, -ant → amment.',
        ),
        RuleCard(
          'Cas particuliers',
          'Adjectifs en -é, -i, -u : on ajoute -ment directement : vraiment, poliment, absolument. '
              'Gentil → gentiment. Certains prennent un accent aigu : énormément, précisément, profondément, intensément.',
          examples: ['vraiment', 'poliment', 'gentiment', 'énormément'],
        ),
      ],
      exercises: [
        qcm('Quelle est la bonne orthographe ?', ['évidemment', 'évidamment'], 0, 'évident → -emment.'),
        qcm('Quelle est la bonne orthographe ?', ['constamment', 'constemment'], 0, 'constant → -amment.'),
        qcm('Quelle est la bonne orthographe ?', ['énormément', 'énormement'], 0, 'énorme → énormément.'),
        qcm('Quelle est la bonne orthographe ?', ['vraiment', 'vraiement'], 0, 'vrai → vraiment.'),
        qcm('Quelle est la bonne orthographe ?', ['gentiment', 'gentilment'], 0, 'Exception : gentil → gentiment.'),
        typed('Adverbe de « prudent » : ___', ['prudemment'], 'prudent → -emment.'),
        typed('Adverbe de « brillant » : ___', ['brillamment'], 'brillant → -amment.'),
        typed('Adverbe de « lent » : ___', ['lentement'], 'Exception : lentement.'),
        vf('Les adverbes issus d\'adjectifs en -ant s\'écrivent -amment.', true, 'constant → constamment.'),
        assoc('Associez chaque adjectif à son adverbe.',
            ['évident|évidemment', 'constant|constamment', 'vrai|vraiment', 'précis|précisément'], 'Observez la terminaison de l\'adjectif.'),
      ],
    ),
  ],
);
