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
              'Exceptions courantes : apercevoir, apaiser, aplatir, apitoyer, apeurer, apostrophe.',
          examples: ['appartement', 'apparemment', 'développement', 'occasion', 'ennemi', 'apercevoir'],
        ),
        RuleCard(
          'm devant m, b, p',
          'Devant m, b, p, on écrit « m » et non « n » : ampoule, important, emmener, ambition. '
              'Exceptions : bonbon, bonbonne, embonpoint, néanmoins.',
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
        qcm('Quelle est la bonne orthographe ?', ['parmi', 'parmis'], 0, '« parmi » ne prend jamais de s.'),
        qcm('Quelle est la bonne orthographe ?', ['un dilemme', 'un dilemne', 'un dilème'], 0, 'dilemme : deux m.'),
        qcm('Quelle est la bonne orthographe ?', ['bizarre', 'bizzare', 'bizare'], 0, 'bizarre : un z, deux r.'),
        qcm('Quelle est la bonne orthographe ?', ['malheureusement', 'malheureusemment', 'malheureusment'], 0, 'malheureuse + ment.'),
        dictee('Il est malheureusement trop tard pour accueillir de nouveaux élèves.', 'malheureusement ; accueillir (cc puis ueil) ; élèves.'),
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
        typed('Adverbe de « courant » : ___', ['couramment'], 'courant → -amment.'),
        typed('Adverbe de « fréquent » : ___', ['fréquemment'], 'fréquent → -emment.'),
        typed('Adverbe de « profond » : ___', ['profondément'], 'Avec accent aigu : profondément.'),
        spot('Il parle {courament|couramment} anglais.', 'courant → couramment (deux m).'),
        spot('Elle répond toujours très {poliement|poliment}.', 'Adjectif en -i : on ajoute -ment directement.'),
      ],
    ),
    Lesson(
      id: 'm8l3',
      title: 'Les accents qui changent le sens',
      subtitle: 'du / dû, sur / sûr, tache / tâche, é ou è…',
      rules: const [
        RuleCard(
          'L\'accent circonflexe distinctif',
          'Il distingue des mots qui s\'écriraient pareil : du / dû, mur / mûr, sur / sûr, cru / crû, jeune / jeûne, '
              'tache / tâche, cote / côte, pécher / pêcher, notre / nôtre, votre / vôtre. '
              'Les rectifications de 1990 suppriment le circonflexe sur i et u, sauf justement dans ces mots qu\'il distingue.',
          examples: ['Il a dû partir.', 'un fruit mûr', 'J\'en suis sûr.', 'C\'est le nôtre.'],
          tip: '« dû » perd son accent au féminin et au pluriel : la somme due, les sommes dues.',
        ),
        RuleCard(
          'é ou è ?',
          'On écrit è quand la syllabe suivante contient un e muet (crème, élève, problème, je lève). '
              'Sinon, on écrit é (été, élever, nous levons).',
          examples: ['un élève / élever', 'la crème', 'un problème', 'complète / compléter'],
        ),
      ],
      exercises: [
        gap('C\'est ___ à la pluie.', ['du', 'dû'], 1, 'Participe passé de devoir : dû.'),
        gap('Il mange ___ pain.', ['du', 'dû'], 0, 'Article : du pain.'),
        gap('Ce fruit est bien ___.', ['mur', 'mûr'], 1, 'Prêt à être mangé : mûr.'),
        gap('Elle est ___ de gagner.', ['sure', 'sûre'], 1, 'Certaine : sûre.'),
        gap('C\'est ___ voiture.', ['notre', 'nôtre'], 0, 'Déterminant devant un nom : notre.'),
        gap('Ce livre est le ___.', ['notre', 'nôtre'], 1, 'Pronom (le, la, les) : nôtre.'),
        gap('Il aime ___ la truite.', ['pécher', 'pêcher'], 1, 'Attraper des poissons : pêcher.'),
        gap('Il a fait un ___ de trois jours.', ['jeune', 'jeûne'], 1, 'Privation de nourriture : jeûne.'),
        gap('Nous habitons sur la ___ atlantique.', ['cote', 'côte'], 1, 'Bord de mer : côte.'),
        qcm('Quelle est la bonne orthographe ?', ['un élève', 'un éléve', 'un elève'], 0, 'è devant une syllabe muette (-ve).'),
        qcm('Quelle est la bonne orthographe ?', ['la crème', 'la créme', 'la crême'], 0, 'è devant une syllabe muette.'),
        qcm('Quelle est la bonne orthographe ?', ['un problème', 'un problême', 'un probléme'], 0, 'è devant une syllabe muette.'),
        spot('Le linge a une {tâche|tache} de café.', 'Salissure : tache (sans accent).'),
        spot('Il a {du|dû} partir tôt.', 'Participe passé de devoir : dû.'),
        vf('« Dû » perd son accent au féminin : « la somme due ».', true, 'L\'accent ne sert qu\'à distinguer « dû » de « du ».'),
      ],
    ),
  ],
);
