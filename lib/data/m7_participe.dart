import '../models/lesson.dart';
import 'helpers.dart';

final module7 = CourseModule(
  id: 'm7',
  title: 'é / er / ez et participe passé',
  emoji: '✍️',
  goal: 'Choisir la bonne terminaison et accorder le participe passé.',
  lessons: [
    Lesson(
      id: 'm7l1',
      title: 'é, er, ez',
      subtitle: 'Le test de « vendre / vendu »',
      rules: const [
        RuleCard(
          'Le test de remplacement',
          'Remplacez le mot par « vendre » : si ça marche, c\'est l\'infinitif en -er. '
              'Par « vendu » : participe passé en -é. Si le sujet est « vous » : -ez.',
          examples: ['Il faut manger. (vendre)', 'J\'ai mangé. (vendu)', 'Vous mangez. (vous)'],
          tip: 'Après une préposition (à, de, pour, sans, par) : infinitif, sauf après « après » (après avoir mangé).',
        ),
      ],
      exercises: [
        gap('Nous allons ___ ce soir.', ['manger', 'mangé', 'mangez'], 0, 'Nous allons vendre : infinitif.'),
        gap('J\'ai ___ une glace.', ['mangé', 'manger', 'mangez'], 0, 'J\'ai vendu : participe passé.'),
        gap('Vous devez ___ vos devoirs.', ['terminer', 'terminé', 'terminez'], 0, 'Vous devez vendre : infinitif.'),
        gap('Vous ___ trop vite.', ['parlez', 'parlé', 'parler'], 0, 'Le sujet est « vous » : -ez.'),
        gap('Elle a commencé à ___.', ['chanter', 'chanté'], 0, 'À chanter → à vendre : infinitif.'),
        err('Il a décidé de partir sans nous prévenu.', 7, 'prévenir.', 'Après « sans » : infinitif.'),
        vf('Après une préposition comme « pour » ou « sans », le verbe est à l\'infinitif.', true, 'Pour manger, sans parler.'),
        qcm('Quelle phrase est correcte ?', [
          'Elle a oublié de fermé la porte.',
          'Elle a oublié de fermer la porte.',
          'Elle a oublié de fermez la porte.'
        ], 1, 'De + verbe → infinitif.'),
      ],
    ),
    Lesson(
      id: 'm7l2',
      title: 'Accord du participe passé',
      subtitle: 'être, avoir, verbes pronominaux',
      rules: const [
        RuleCard(
          'Avec être',
          'Le participe passé s\'accorde avec le sujet.',
          examples: ['Elles sont parties.', 'Marie est arrivée.'],
        ),
        RuleCard(
          'Avec avoir',
          'Le participe passé s\'accorde avec le COD s\'il est placé AVANT le verbe. Sinon, il est invariable.',
          examples: ['J\'ai mangé des pommes.', 'Les pommes que j\'ai mangées étaient bonnes.', 'Des pommes, j\'en ai mangé.'],
          tip: 'Posez la question « quoi ? » ou « qui ? » après le verbe : si la réponse est devant, accordez.',
        ),
        RuleCard(
          'Verbes pronominaux',
          'Le participe passé s\'accorde avec le sujet si « se » est COD : Elle s\'est lavée. '
              'Si « se » est COI (ou s\'il y a un COD placé après) : invariable : Elle s\'est lavé les mains. Elles se sont parlé.',
          examples: ['Elle s\'est levée.', 'Elle s\'est lavé les mains.', 'Elles se sont écrit.'],
        ),
      ],
      exercises: [
        gap('Elles sont ___ hier.', ['parti', 'parties'], 1, 'Avec être : accord avec le sujet féminin pluriel.'),
        gap('Les pommes que j\'ai ___ étaient bonnes.', ['mangé', 'mangées'], 1, 'COD « que » (= les pommes) placé avant.'),
        gap('J\'ai ___ des pommes.', ['mangé', 'mangées'], 0, 'COD après le verbe : invariable.'),
        gap('Elle s\'est ___ les mains.', ['lavée', 'lavé'], 1, 'COD « les mains » placé après : invariable.'),
        gap('Elle s\'est ___ très tôt.', ['levé', 'levée'], 1, '« se » est COD : accord.'),
        gap('Elles se sont ___ (parler) hier.', ['parlé', 'parlées', 'parlés'], 0, '« se » est COI (parler à) : invariable.'),
        gap('La lettre qu\'il a ___ est arrivée.', ['écrit', 'écrite'], 1, 'COD « que » = la lettre.'),
        gap('Des fleurs, il en a ___.', ['acheté', 'achetées'], 0, '« en » ne déclenche pas l\'accord.'),
        typed('Les photos que j\'ai (prendre) ___ sont belles.', ['prises'], 'COD avant : prises.'),
        typed('Marie est (arriver) ___ en retard.', ['arrivée'], 'Avec être : accord avec Marie.'),
        err('Nous avons vues un beau film.', 2, 'vu', 'COD après le verbe : invariable.'),
        vf('Avec l\'auxiliaire avoir, le participe passé s\'accorde toujours avec le sujet.', false,
            'Avec avoir : accord avec le COD placé avant.'),
      ],
    ),
  ],
);
