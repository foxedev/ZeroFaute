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
        gap('Elle ___ appris à nager.', ['a', 'à'], 0, 'Elle avait appris : verbe avoir.'),
        gap('C\'est une machine ___ laver.', ['a', 'à'], 1, 'Préposition : une machine à laver.'),
        gap('Le café ___ froid.', ['et', 'est'], 1, 'Le café était froid : verbe être.'),
        spot('Paul {est|et} Marie sont venus.', 'Paul et puis Marie : conjonction « et ».'),
        spot('Il {à|a} oublié son parapluie {a|à} la gare.', 'Il avait oublié : « a » ; lieu : « à la gare ».'),
        dictee('Il a laissé son vélo à la gare et il est rentré à pied.', 'a (avait) ; à la gare ; et (et puis) ; est (était) ; à pied.'),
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
        gap('Mes cousins ___ arrivés hier.', ['son', 'sont'], 1, 'Ils étaient arrivés : verbe être.'),
        gap('___ ne sait jamais.', ['On', 'Ont'], 0, '« Il ne sait jamais » : pronom.'),
        gap('Je ne sais pas ___ j\'ai mis mes clés.', ['ou', 'où'], 1, 'Lieu : où.'),
        spot('Ils {on|ont} perdu {sont|son} chien.', 'Ils avaient perdu : « ont » ; mon chien : « son ».'),
        spot('Où sont tes clés ? Dans ton sac ou sur la table ?', 'Phrase correcte : « où » (lieu), « sont » (étaient), « ou » (choix).'),
      ],
    ),
    Lesson(
      id: 'm2l3',
      title: 'Entraînement : a / à et des / dès',
      subtitle: 'L\'erreur n°1 des Français, travaillée à fond',
      rules: const [
        RuleCard(
          'a / à : les repères en plus',
          '« à » s\'écrit dans de nombreuses locutions : à peu près, à peine, à cause de, à côté de, à bientôt, tout à fait, penser à, parler à. '
              '« a » est toujours le verbe avoir : il a mal, elle a faim, il a dit.',
          examples: ['à peine', 'à cause du bruit', 'penser à son avenir', 'Il a mal à la tête.'],
          tip: 'Dans « Il a mal à la tête », les deux sont présents : le premier se remplace par « avait », pas le second.',
        ),
        RuleCard(
          'des / dès',
          '« dès » signifie « à partir de » ou « aussitôt que » et prend un accent grave : dès demain, dès que, dès lors. '
              '« des » est un article pluriel (des amis) ou « de + les » (parler des vacances).',
          examples: ['dès demain', 'dès que tu arrives', 'des amis', 'Je parle des vacances.'],
          tip: 'Test : remplacez par « à partir de ». Si cela marche, c\'est « dès ».',
        ),
      ],
      exercises: [
        gap('___ demain, je commence.', ['Des', 'Dès'], 1, '« À partir de demain » : dès.'),
        gap('Il a ___ amis partout.', ['des', 'dès'], 0, 'Article pluriel : des amis.'),
        gap('___ que tu arrives, appelle-moi.', ['Des', 'Dès'], 1, '« Aussitôt que » : dès que.'),
        gap('Elle parle ___ vacances.', ['des', 'dès'], 0, 'Parler de + les vacances : des.'),
        gap('Il ___ gagné le match.', ['a', 'à'], 0, 'Il avait gagné : verbe avoir.'),
        gap('Il pense ___ son avenir.', ['a', 'à'], 1, 'Penser à : préposition.'),
        gap('C\'est ___ peu près fini.', ['a', 'à'], 1, 'Locution : à peu près.'),
        gap('Elle a mal ___ la tête.', ['a', 'à'], 1, 'Avoir mal à : préposition.'),
        qcm('Quelle phrase est correcte ?', [
          'Il a dit a son frère de venir.',
          'Il a dit à son frère de venir.',
          'Il à dit à son frère de venir.'
        ], 1, 'a (avoir) puis à (préposition devant « son frère »).'),
        typed('Il ___ (avoir) peur ___ cause du bruit. (deux mots séparés par un espace)', ['a à'],
            'Il avait peur : a. À cause de : à.'),
        spot('Il {à|a} beaucoup à faire dès demain.', 'Il avait beaucoup à faire : verbe avoir, sans accent.'),
        spot('Elle a {a|à} peine commencé.', 'Locution : à peine.'),
        spot('{Des|Dès} qu\'il pleut, nous rentrons.', 'Aussitôt qu\'il pleut : dès que.'),
        vf('« Des » peut remplacer « dès » dans « dès demain ».', false, 'Il faut « dès » : à partir de demain.'),
      ],
    ),
  ],
);
