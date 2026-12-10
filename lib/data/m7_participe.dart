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
        gap('Il est ___ hier.', ['arrivé', 'arriver', 'arrivez'], 0, 'Il est vendu ? Oui : participe passé.'),
        gap('Pensez à ___ vos affaires.', ['ranger', 'rangé', 'rangez'], 0, 'Après « à » : infinitif.'),
        gap('___ vos affaires, s\'il vous plaît.', ['Ranger', 'Rangé', 'Rangez'], 2, 'Impératif à « vous » : -ez.'),
        gap('Elle a fini de ___.', ['travailler', 'travaillé'], 0, 'Après « de » : infinitif.'),
        spot('Je vais {acheté|acheter} du pain.', 'Je vais vendre : infinitif.'),
        spot('Nous avons {travailler|travaillé} toute la journée.', 'Nous avons vendu : participe passé.'),
        spot('Vous {voulé|voulez} venir ?', 'Sujet « vous » : -ez.'),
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
        gap('Les chansons que tu as ___ étaient belles.', ['chanté', 'chantées'], 1, 'COD « que » (= les chansons) placé avant.'),
        typed('Elles se sont (laver) ___ les cheveux.', ['lavé'], 'COD « les cheveux » placé après : invariable.'),
        spot('Ma sœur est {arrivé|arrivée} en retard.', 'Avec être : accord avec le sujet féminin.'),
      ],
    ),
    Lesson(
      id: 'm7l3',
      title: 'Entraînement : participe passé',
      subtitle: 'COD avant ou après ? se = COD ou COI ?',
      rules: const [
        RuleCard(
          'La méthode en 3 questions',
          '1. Quel est l\'auxiliaire ? Être : accord avec le sujet. Avoir : question 2. '
              '2. Y a-t-il un COD ? Posez « quoi ? » ou « qui ? » après le verbe. '
              '3. Est-il placé AVANT le verbe ? Oui : accord avec lui. Non : invariable. '
              'Pour un verbe pronominal, demandez si « se » est COD (se laver) ou COI (se parler, se téléphoner).',
          examples: ['Les lettres qu\'il a écrites.', 'Il a écrit des lettres.', 'Elles se sont parlé.', 'Elle s\'est lavée.'],
          tip: 'Verbes pronominaux « sans accord » : se parler, se téléphoner, se sourire, se plaire, se nuire, se succéder.',
        ),
      ],
      exercises: [
        gap('Les lettres qu\'elle a ___ sont arrivées.', ['écrit', 'écrites'], 1, 'COD « que » (= les lettres) avant.'),
        gap('Elle a ___ les lettres hier.', ['écrit', 'écrites'], 0, 'COD après le verbe : invariable.'),
        gap('Quelle robe as-tu ___ ?', ['choisi', 'choisie'], 1, 'COD « quelle robe » placé avant.'),
        gap('Voici les photos que j\'ai ___.', ['prises', 'pris'], 0, 'COD « que » (= les photos) avant.'),
        gap('Elles se sont ___ la main.', ['serré', 'serrées'], 0, 'COD « la main » après : invariable.'),
        gap('Ils se sont ___ hier soir.', ['téléphoné', 'téléphonés'], 0, 'On téléphone à quelqu\'un : « se » est COI.'),
        gap('Paul et Marc, nous nous sommes ___ à huit heures.', ['réveillés', 'réveillé'], 0, '« se » est COD : accord avec nous (masculin pluriel).'),
        gap('Les efforts qu\'il a ___ ont payé.', ['fait', 'faits'], 1, 'COD « que » (= les efforts) avant.'),
        gap('Elle est ___ chez sa tante.', ['allé', 'allée'], 1, 'Être : accord avec le sujet féminin.'),
        typed('Les erreurs qu\'il a (commettre) ___ sont graves.', ['commises'], 'COD « que » (= les erreurs) avant.'),
        typed('Marie et Paul sont (rester) ___ à la maison.', ['restés'], 'Être : masculin pluriel.'),
        spot('Les fleurs que j\'ai {cueilli|cueillies} sont belles.', 'COD « que » (= les fleurs) avant.'),
        spot('Elle a {cueillies|cueilli} des fleurs.', 'COD « des fleurs » après : invariable.'),
        spot('Les voisins se sont {salué|salués}.', '« se » est COD : accord avec « les voisins ».'),
        spot('Ils se sont {parlés|parlé} hier.', 'On parle à quelqu\'un : « se » est COI, invariable.'),
        vf('Un participe passé employé seul (« une porte ouverte ») s\'accorde comme un adjectif.', true, 'Il s\'accorde avec le nom.'),
      ],
    ),
    Lesson(
      id: 'm7l4',
      title: 'Participe présent ou adjectif verbal ?',
      subtitle: 'fatiguant / fatigant, négligeant / négligent…',
      rules: const [
        RuleCard(
          'Deux formes, deux rôles',
          'Le participe présent (en -ant) exprime une action ; il est invariable et souvent suivi d\'un complément. '
              'L\'adjectif verbal exprime une qualité ; il s\'accorde comme un adjectif.',
          examples: ['Les élèves négligeant leurs devoirs…', 'Des élèves négligents.'],
          tip: 'Test : remplacez par un autre adjectif (« des élèves sérieux ») ou mettez au féminin. Si ça marche : adjectif verbal.',
        ),
        RuleCard(
          'Les orthographes différentes',
          '-quant → -cant : convainquant / convaincant, provoquant / provocant, communiquant / communicant. '
              '-guant → -gant : fatiguant / fatigant, naviguant / navigant, intriguant / intrigant. '
              '-ant → -ent : négligeant / négligent, différant / différent, précédant / précédent, excellant / excellent, influant / influent.',
        ),
      ],
      exercises: [
        gap('C\'est un travail très ___.', ['fatiguant', 'fatigant'], 1, 'Qualité : adjectif verbal fatigant.'),
        gap('En se ___ trop, il est tombé malade.', ['fatiguant', 'fatigant'], 0, 'Action (« en… ») : participe présent.'),
        gap('Ses arguments sont ___.', ['convainquants', 'convaincants'], 1, 'Qualité : adjectif verbal, accordé.'),
        gap('___ ses collègues, il a obtenu leur accord.', ['Convainquant', 'Convaincant'], 0, 'Action avec complément : participe présent.'),
        gap('Le jour ___ la fête, nous étions prêts.', ['précédant', 'précédent'], 0, 'Action avec complément (« la fête ») : participe présent.'),
        gap('Il l\'a vu l\'année ___.', ['précédante', 'précédente'], 1, 'Adjectif : précédent(e).'),
        gap('Ce sont des élèves ___.', ['négligeants', 'négligents'], 1, 'Qualité : adjectif verbal négligent.'),
        gap('Ce résultat est ___ du précédent.', ['différant', 'différent'], 1, 'Qualité : adjectif différent.'),
        gap('Le personnel ___ assure la sécurité à bord.', ['naviguant', 'navigant'], 1, 'Adjectif : navigant.'),
        qcm('Quelle phrase est correcte ?', ['Les enfants, riant aux éclats, couraient.', 'Les enfants, riants aux éclats, couraient.'], 0,
            'Action avec complément : participe présent invariable.'),
        spot('Ce discours était très {convainquant|convaincant}.', 'Qualité : adjectif verbal convaincant.'),
        spot('Les jours {précédents|précédant} l\'examen, il a beaucoup révisé.', 'Action avec complément : participe présent.'),
        spot('C\'est une personne {négligeante|négligente}.', 'Adjectif : négligent(e).'),
        vf('Le participe présent (« en marchant ») est toujours invariable.', true, 'Seul l\'adjectif verbal s\'accorde.'),
        assoc('Associez chaque participe présent à son adjectif verbal.',
            ['fatiguant|fatigant', 'convainquant|convaincant', 'négligeant|négligent', 'précédant|précédent', 'différant|différent'],
            'Retenez ces paires : l\'orthographe change.'),
      ],
    ),
  ],
);
