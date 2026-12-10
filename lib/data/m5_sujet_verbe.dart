import '../models/lesson.dart';
import 'helpers.dart';

final module5 = CourseModule(
  id: 'm5',
  title: 'Accord sujet-verbe',
  emoji: '🔗',
  goal: 'Repérer le vrai sujet, même éloigné, inversé ou collectif.',
  lessons: [
    Lesson(
      id: 'm5l1',
      title: 'Trouver le sujet',
      subtitle: 'Sujet éloigné, inversé, collectif, « qui »',
      rules: const [
        RuleCard(
          'Repérer le sujet',
          'Le verbe s\'accorde avec son sujet, pas avec le mot qui le précède. '
              'Pour trouver le sujet, posez la question « qui est-ce qui + verbe ? » ou encadrez avec « c\'est… qui ».',
          examples: ['Les enfants de ma voisine jouent dans le jardin.', 'Le chien des voisins aboie.'],
          tip: 'Barrez mentalement le complément du nom (« de ma voisine », « des voisins ») avant d\'accorder.',
        ),
        RuleCard(
          'Sujet inversé',
          'Le sujet peut être placé après le verbe : le verbe s\'accorde quand même avec lui.',
          examples: ['Sur la table se trouvent des fruits.', 'Quand arrivent les vacances ?'],
        ),
        RuleCard(
          'Collectifs et quantités',
          'Après « la plupart de », « beaucoup de », « peu de », « un grand nombre de », le verbe est au pluriel. '
              'Avec « la foule de », « un groupe de » + pluriel, l\'accord se fait avec le nom principal (foule, groupe).',
          examples: ['La plupart des élèves ont réussi.', 'La foule applaudit.'],
        ),
        RuleCard(
          'Pronoms et « qui »',
          'Moi et toi → nous. Toi et lui → vous. Lui et elle → ils. '
              'Après « qui », le verbe s\'accorde avec l\'antécédent : C\'est moi qui ai raison.',
          examples: ['Toi et moi, nous sommes amis.', 'C\'est toi qui as gagné.'],
        ),
      ],
      exercises: [
        gap('Les enfants de ma voisine ___ dans le jardin.', ['joue', 'jouent'], 1, 'Le sujet est « les enfants ».'),
        gap('Le chien des voisins ___ toute la nuit.', ['aboie', 'aboient'], 0, 'Le sujet est « le chien ».'),
        gap('La plupart des élèves ___ réussi.', ['a', 'ont'], 1, '« La plupart » : pluriel.'),
        gap('Sur la table ___ des fruits.', ['se trouve', 'se trouvent'], 1, 'Sujet inversé : « des fruits ».'),
        gap('C\'est moi qui ___ raison.', ['ai', 'a'], 0, '« Qui » reprend « moi » : première personne.'),
        gap('Toi et moi, nous ___ amis.', ['sommes', 'êtes'], 0, 'Toi et moi → nous.'),
        gap('Mon frère et ma sœur ___ au cinéma.', ['va', 'vont'], 1, 'Deux sujets : pluriel.'),
        typed('Les enfants (jouer) ___ dans la cour.', ['jouent'], 'Sujet pluriel : -ent.'),
        err('Les voisins de mon oncle habite à Lyon.', 5, 'habitent', 'Le sujet est « les voisins ».'),
        vf('Dans « La foule des spectateurs applaudit », le verbe s\'accorde avec « spectateurs ».', false,
            'Le sujet est « la foule » : singulier.'),
        order(['Les', 'fleurs', 'du', 'jardin', 'sentent', 'très', 'bon.'], 'Le sujet est « les fleurs ».'),
      ],
    ),
  ],
);
