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
          'Après « la plupart de », « beaucoup de », « peu de », « trop de », le verbe se met au pluriel. '
              'Avec un nom collectif précédé de « le », « la », « ce » (la foule des spectateurs, le groupe des élèves), '
              'le verbe s\'accorde en général avec le collectif : singulier. '
              'Avec « une foule de », « un grand nombre de », « une dizaine de », l\'accord suit le sens, le plus souvent au pluriel.',
          examples: ['La plupart des élèves ont réussi.', 'La foule des spectateurs applaudit.', 'Un grand nombre de personnes sont venues.'],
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
        gap('C\'est toi qui ___ raison.', ['as', 'a'], 0, '« Qui » reprend « toi » : 2e personne.'),
        gap('Les livres que lit mon frère ___ passionnants.', ['est', 'sont'], 1, 'Le sujet de « sont » est « les livres ».'),
        spot('Les feuilles de cet arbre {tombe|tombent} en automne.', 'Le sujet est « les feuilles ».'),
        spot('C\'est vous qui {a|avez} gagné.', '« Qui » reprend « vous » : vous avez.'),
      ],
    ),
    Lesson(
      id: 'm5l2',
      title: 'Entraînement : accord en nombre',
      subtitle: 'Repérer les signaux du pluriel',
      rules: const [
        RuleCard(
          'Les signaux du pluriel',
          'Les mots les, des, ces, ses, mes, plusieurs, quelques, certains, différents, ainsi que tout nombre supérieur à 1, '
              'annoncent un nom pluriel. « Chaque » et « aucun » sont toujours suivis du singulier.',
          examples: ['plusieurs élèves', 'quelques amis', 'chaque élève', 'aucun problème'],
          tip: 'Avant d\'écrire un nom, regardez le déterminant juste avant : il dit si le nom est singulier ou pluriel.',
        ),
        RuleCard(
          'Plusieurs noms de genres différents',
          'Quand un adjectif se rapporte à plusieurs noms de genres différents, il se met au masculin pluriel.',
          examples: ['Mon père et ma mère sont inquiets.', 'Un garçon et une fille sérieux.'],
        ),
      ],
      exercises: [
        gap('Chaque ___ doit être respecté.', ['élève', 'élèves'], 0, '« Chaque » : singulier.'),
        gap('Plusieurs ___ sont absents.', ['élève', 'élèves'], 1, '« Plusieurs » : pluriel.'),
        gap('Quelques ___ ont réussi.', ['élève', 'élèves'], 1, '« Quelques » : pluriel.'),
        gap('Mon père et ma mère sont très ___.', ['inquiet', 'inquiets', 'inquiète'], 1, 'Genres différents : masculin pluriel.'),
        gap('Tous les ___ sont fermés ce jour-là.', ['magasin', 'magasins'], 1, '« Tous les » : pluriel.'),
        gap('Chaque jour, elle ___ à vélo.', ['vient', 'viennent'], 0, 'Sujet « elle » : singulier.'),
        typed('Des (cheval) ___ blancs.', ['chevaux'], '-al → -aux.'),
        typed('Un garçon et une fille (sérieux) ___ se présentent.', ['sérieux'], 'Masculin pluriel : sérieux (invariable en -x).'),
        spot('Les {enfant|enfants} jouent dans le jardin.', '« Les » annonce un pluriel.'),
        spot('Plusieurs {étudiant|étudiants} {a|ont} échoué.', '« Plusieurs » : nom et verbe au pluriel.'),
        spot('Chaque {élèves|élève} doit apporter son cahier.', '« Chaque » : nom au singulier.'),
        spot('Ces {livre|livres} sont {intéressant|intéressants}.', 'Nom et adjectif au pluriel.'),
        spot('Aucun élève n\'est absent.', 'Phrase correcte : « aucun » + singulier.'),
        order(['Quelques', 'amis', 'sont', 'venus', 'hier', 'soir.'], '« Quelques » : nom et verbe au pluriel.'),
        vf('« Chaque » est toujours suivi d\'un nom au singulier.', true, 'Chaque élève, chaque jour.'),
      ],
    ),
  ],
);
