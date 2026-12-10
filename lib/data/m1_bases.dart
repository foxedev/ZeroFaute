import '../models/lesson.dart';
import 'helpers.dart';

final module1 = CourseModule(
  id: 'm1',
  title: 'Les bases',
  emoji: '🌱',
  goal: 'Accents, signes, élision et lettres muettes : le socle de toute orthographe.',
  lessons: [
    Lesson(
      id: 'm1l1',
      title: 'Accents, cédille et tréma',
      subtitle: 'é è ê à ù ç ï œ : ne plus jamais les oublier',
      rules: const [
        RuleCard(
          'Les accents',
          'L\'accent aigu (é), l\'accent grave (è, à, ù) et l\'accent circonflexe (ê, â, î, ô, û) '
              'changent le son et parfois le sens. Le circonflexe est souvent la trace d\'un « s » '
              'disparu : forêt (forestier), hôpital (hospitalier), fête (festival).',
          examples: ['été', 'très', 'à / a', 'où / ou', 'sûr / sur', 'mûr / mur'],
          tip: 'Les majuscules s\'accentuent aussi : École, À bientôt, État, Éric.',
        ),
        RuleCard(
          'La cédille',
          'Le « ç » se prononce [s] et ne s\'écrit que devant a, o, u. Devant e et i, on écrit simplement « c ».',
          examples: ['garçon', 'leçon', 'reçu', 'façade', 'ça', 'cinéma'],
        ),
        RuleCard(
          'Le tréma et la ligature',
          'Le tréma (ë, ï, ü) indique que la voyelle se prononce séparément. '
              'Les ligatures œ et æ se trouvent dans cœur, sœur, œuf, œil, bœuf, œuvre.',
          examples: ['maïs', 'Noël', 'ambiguë', 'cœur'],
        ),
        RuleCard(
          'L\'élision et l\'apostrophe',
          'Devant une voyelle ou un « h » muet, l\', d\', j\', n\', s\', c\', qu\', m\', t\' remplacent le, de, je, ne, se, ce, que, me, te. '
              'Devant un « h » aspiré, pas d\'élision : le haricot, la honte, le héros.',
          examples: ['l\'homme', 'l\'hôtel', 'le haricot', 'jusqu\'à', 'lorsqu\'il', 'puisqu\'on'],
          tip: 'On élide aussi « que » dans parce qu\'il, quoiqu\'il, presqu\'île.',
        ),
      ],
      exercises: [
        qcm('Quelle orthographe est correcte ?', ['garcon', 'garçon', 'garçón'], 1,
            'La cédille se place sous le « c » devant a, o, u : garçon.'),
        gap('Nous avons visité la ___ en automne.', ['forêt', 'foret', 'forèt'], 0,
            'Forêt prend un accent circonflexe (souvenir de « forest »).'),
        typed('Écrivez le mot correctement : la ___ de français (lecon).', ['leçon'],
            'Devant « o », le c prend une cédille : leçon.'),
        err('Jai oublié mon cartable à l\'école.', 0, 'J\'ai',
            'Il faut élider « je » devant « ai » : j\'ai.'),
        vf('On n\'accentue pas les majuscules.', false,
            'Les majuscules s\'accentuent : École, État, À bientôt. C\'est la norme typographique.'),
        order(['Lorsqu\'il', 'pleut,', 'nous', 'restons', 'à', 'la', 'maison.'],
            '« Lorsque » s\'élide devant « il » : lorsqu\'il.'),
        assoc('Associez chaque signe au mot qui l\'utilise.',
            ['œ|cœur', 'ç|façade', 'ï|maïs', 'ê|fête', 'ë|Noël'],
            'Chaque signe a sa fonction : ligature, cédille, tréma ou accent circonflexe.'),
        qcm('Quelle phrase respecte l\'élision ?',
            ['Je pense que il viendra.', 'Je pense qu\'il viendra.', 'Je pense queil viendra.'], 1,
            '« que » devant « il » devient « qu\' ».'),
        gap('___ haricot est un légume.', ['Le', 'L\''], 0,
            'Le « h » de haricot est aspiré : pas d\'élision. (Comparez : l\'homme, h muet.)'),
        dictee('Où est ma leçon de français ?',
            'Attention à l\'accent grave sur « où », à la cédille de « leçon » et à l\'espace avant le « ? ».'),
      ],
    ),
    Lesson(
      id: 'm1l2',
      title: 'Lettres muettes et familles de mots',
      subtitle: 'Retrouver la lettre qu\'on n\'entend pas',
      rules: const [
        RuleCard(
          'La famille de mots révèle la lettre muette',
          'Pour trouver la lettre finale d\'un mot, cherchez un mot de la même famille, ou le féminin, '
              'où cette lettre se prononce.',
          examples: [
            'froid → froideur',
            'long → longue',
            'plomb → plomberie',
            'toit → toiture',
            'tapis → tapisserie',
            'galop → galoper',
            'retard → retarder',
            'nid → nidifier',
          ],
          tip: 'Doute sur un mot ? Écrivez-en le féminin, le verbe ou un dérivé : la lettre apparaît.',
        ),
      ],
      exercises: [
        qcm('Pour trouver la lettre finale muette de « respect », on cherche :',
            ['un mot de la même famille (respecter)', 'le pluriel', 'la prononciation'], 0,
            'Respecter fait entendre le « t » final de respect.'),
        qcm('Quelle orthographe est correcte ?', ['un tapi', 'un tapis', 'un tappis'], 1,
            'tapisserie : le « s » se fait entendre.'),
        qcm('Quelle orthographe est correcte ?', ['un galop', 'un galot', 'un galo'], 0,
            'galoper : le « p » apparaît.'),
        typed('Famille de « retarder » : j\'ai dix minutes de ___.', ['retard'],
            'retarder → retard, avec un « d » final.'),
        err('Il fait un froit glacial ce matin.', 3, 'froid',
            'froideur : froid se termine par un « d ».'),
        vf('Le mot « nid » prend un « d » final parce qu\'on dit « nidifier ».', true,
            'Exact : nidifier révèle le « d » final.'),
        vf('On écrit « un plon » sans lettre finale.', false,
            'On écrit « un plomb » : plomberie, plomber.'),
        assoc('Associez chaque mot à un mot de sa famille qui révèle sa lettre muette.',
            ['froid|froideur', 'long|longue', 'plomb|plomberie', 'toit|toiture'],
            'Dérivés et féminins font entendre la lettre muette.'),
        order(['Le', 'bébé', 'dort', 'dans', 'son', 'petit', 'lit.'],
            'Phrase simple : sujet, verbe, complément.'),
      ],
    ),
  ],
);
