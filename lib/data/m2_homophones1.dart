import '../models/lesson.dart';
import 'helpers.dart';

final module2 = CourseModule(
  id: 'm2',
  title: 'Homophones (1/2)',
  emoji: '👂',
  goal: 'a/à, et/est, on/ont, son/sont, ou/où : les confusions les plus fréquentes.',
  lessons: [
    Lesson(
      id: 'm2l1',
      title: 'a / à  ·  et / est',
      subtitle: 'Le test de remplacement',
      rules: const [
        RuleCard(
          'a ou à ?',
          '« a » est le verbe avoir (3e personne du singulier) : on peut le remplacer par « avait ». '
              '« à » est une préposition, sans remplacement possible.',
          examples: ['Il a faim. (Il avait faim.)', 'Il va à Paris.', 'un verre à eau'],
          tip: 'Test : essayez « avait ». Si la phrase reste correcte, écrivez « a » sans accent.',
        ),
        RuleCard(
          'et ou est ?',
          '« et » relie deux mots ou groupes (on peut dire « et puis »). '
              '« est » est le verbe être : on peut le remplacer par « était ».',
          examples: ['Paul et Marie', 'Le ciel est gris. (était gris)'],
          tip: 'Test : « était » ? Alors c\'est « est ».',
        ),
      ],
      exercises: [
        gap('Marie ___ un chat noir.', ['a', 'à'], 0, 'Marie avait un chat noir : verbe avoir, donc « a ».'),
        gap('Nous allons ___ la plage.', ['a', 'à'], 1, 'On ne peut pas dire « avait la plage » : préposition « à ».'),
        gap('Le ciel ___ gris.', ['et', 'est'], 1, 'Le ciel était gris : « est ».'),
        gap('Lui ___ moi, nous sommes amis.', ['et', 'est'], 0, 'Lui et puis moi : conjonction « et ».'),
        typed('Il ___ rendez-vous ___ midi. (écrivez les deux mots séparés par un espace)', ['a à'],
            'Il avait rendez-vous : « a ». À midi : « à ».'),
        err('Elle a oublié son livre a la maison.', 5, 'à',
            'Préposition de lieu : « à la maison ».'),
        vf('Pour choisir entre « a » et « à », on peut essayer de remplacer par « avait ».', true,
            'Si « avait » convient, c\'est le verbe avoir : « a ».'),
        qcm('Quelle phrase est correcte ?', [
          'Il est un grand sportif et il a gagné à Lyon.',
          'Il et un grand sportif est il a gagné a Lyon.',
          'Il a un grand sportif et il est gagné à Lyon.'
        ], 0, 'est (être), et (addition), a (avoir), à (lieu).'),
        order(['Il', 'est', 'parti', 'à', 'Rome', 'et', 'il', 'a', 'pris', 'le', 'train.'],
            'Chaque petit mot a sa place : est, à, et, a.'),
      ],
    ),
    Lesson(
      id: 'm2l2',
      title: 'on / ont  ·  son / sont  ·  ou / où',
      subtitle: 'Trois paires à ne plus jamais confondre',
      rules: const [
        RuleCard(
          'on ou ont ?',
          '« on » est un pronom (on peut dire « il »). « ont » est le verbe avoir au pluriel (« avaient »).',
          examples: ['On part. (Il part.)', 'Ils ont faim. (Ils avaient faim.)'],
        ),
        RuleCard(
          'son ou sont ?',
          '« son » est un déterminant (« mon »). « sont » est le verbe être au pluriel (« étaient »).',
          examples: ['son sac (mon sac)', 'Ils sont là. (Ils étaient là.)'],
        ),
        RuleCard(
          'ou ou où ?',
          '« ou » exprime un choix (« ou bien »). « où » indique le lieu ou le temps, avec un accent grave.',
          examples: ['thé ou café ?', 'Où vas-tu ?', 'le jour où je suis né'],
          tip: 'Où = lieu/temps ; « ou bien » = choix. Le « où » avec accent est le seul des deux qui ne se remplace pas.',
        ),
      ],
      exercises: [
        gap('Les enfants ___ faim.', ['on', 'ont'], 1, 'Ils avaient faim : verbe avoir.'),
        gap('___ ira au cinéma ce soir.', ['On', 'Ont'], 0, '« Il ira » : pronom.'),
        gap('Ils ___ très contents.', ['son', 'sont'], 1, 'Ils étaient contents : verbe être.'),
        gap('Elle a perdu ___ téléphone.', ['son', 'sont'], 0, 'Mon téléphone : déterminant.'),
        gap('Tu préfères le thé ___ le café ?', ['ou', 'où'], 0, '« ou bien » : choix.'),
        gap('___ habites-tu ?', ['Ou', 'Où'], 1, 'Question de lieu : « où » avec accent.'),
        typed('Mes amis (avoir) ___ gagné le match.', ['ont'], 'Mes amis avaient gagné : verbe avoir.'),
        err('Les élèves son partis en vacances.', 2, 'sont',
            'Les élèves étaient partis : « sont ».'),
        qcm('Dans « La ville ___ nous habitons est grande », on écrit :', ['ou', 'où'], 1,
            'Lieu : « où » avec accent grave.'),
        vf('« Ont » peut se remplacer par « avaient ».', true, 'C\'est le verbe avoir au pluriel.'),
        assoc('Associez chaque mot à son test de remplacement.',
            ['ont|avaient', 'sont|étaient', 'son|mon', 'ou|ou bien', 'on|il'],
            'Le test de remplacement lève presque tous les doutes.'),
      ],
    ),
  ],
);
