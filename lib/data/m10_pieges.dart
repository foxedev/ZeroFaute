import '../models/lesson.dart';
import 'helpers.dart';

final module10 = CourseModule(
  id: 'm10',
  title: 'Pièges, confusions et style',
  emoji: '⚠️',
  goal: 'Paronymes, pléonasmes, barbarismes : les fautes qui font perdre en crédibilité.',
  lessons: [
    Lesson(
      id: 'm10l1',
      title: 'Les mots qu\'on confond',
      subtitle: 'prêt/près, plutôt/plus tôt, quoique/quoi que…',
      rules: const [
        RuleCard(
          'Paires à ne plus confondre',
          '• prêt (disposé) / près (proche) ; • plutôt (de préférence) / plus tôt (avant) ; '
              '• quoique (= bien que) / quoi que (= quelle que soit la chose que) ; • censé (supposé) / sensé (raisonnable) ; '
              '• tâche (travail) / tache (salissure) ; • sur / sûr ; mur / mûr ; • tant (quantité) / temps (durée) ; '
              '• différent (adj.) / différend (conflit) ; • davantage (plus) / d\'avantage (de l\'avantage).',
          examples: ['Je suis prêt.', 'Il habite près d\'ici.', 'Quoique fatigué…', 'Quoi que tu fasses…'],
          tip: 'Quoique ≈ « bien que » ; si vous pouvez le remplacer par « même si », c\'est « quoique ».',
        ),
      ],
      exercises: [
        gap('Je suis ___ à partir.', ['prêt', 'près'], 0, 'Prêt = disposé.'),
        gap('Il habite ___ de la gare.', ['prêt', 'près'], 1, 'Près = proche.'),
        gap('Il est arrivé ___ que prévu.', ['plutôt', 'plus tôt'], 1, 'Plus tôt = avant l\'heure prévue.'),
        gap('Il fait ___ froid ce matin.', ['plutôt', 'plus tôt'], 0, 'Plutôt = assez.'),
        gap('Elle est ___ réussir.', ['censée', 'sensée'], 0, 'Censée = supposée.'),
        gap('Ce garçon est très ___.', ['censé', 'sensé'], 1, 'Sensé = raisonnable.'),
        gap('___ le temps soit mauvais, nous sortirons.', ['Quoique', 'Quoi que'], 0, '« Bien que » : quoique.'),
        gap('___ tu fasses, je t\'aiderai.', ['Quoique', 'Quoi que'], 1, 'Quelle que soit la chose : quoi que.'),
        gap('Il a ___ de problèmes.', ['tant', 'temps'], 0, 'Quantité : tant.'),
        gap('C\'est une ___ difficile.', ['tâche', 'tache'], 0, 'Un travail : tâche avec accent circonflexe.'),
        gap('Il est ___ de lui.', ['sur', 'sûr'], 1, 'Sûr = certain.'),
        err('Nous avons eu un différent hier.', 4, 'différend', 'Un différend est un désaccord.'),
        vf('« Malgré que » est à éviter à l\'écrit soigné : on préfère « bien que » ou « quoique ».', true,
            'Malgré que est critiqué par de nombreux grammairiens.'),
        gap('Il a ___ d\'amis que moi.', ['davantage', 'd\'avantage'], 0, 'Davantage = plus.'),
        gap('Ce chien est ___ calme.', ['plutôt', 'plus tôt'], 0, 'Plutôt = assez.'),
        spot('Nous sommes partis {plutôt|plus tôt} que prévu.', 'Avant l\'heure prévue : plus tôt.'),
      ],
    ),
    Lesson(
      id: 'm10l2',
      title: 'Pléonasmes et fautes courantes',
      subtitle: 'monter en haut, pallier à, voire même…',
      rules: const [
        RuleCard(
          'Les pléonasmes à éviter',
          'On répète inutilement la même idée : monter en haut, descendre en bas, sortir dehors, entrer dedans, '
              'au jour d\'aujourd\'hui, se réunir ensemble, collaborer ensemble, puis ensuite, prévoir d\'avance.',
        ),
        RuleCard(
          'Constructions fautives fréquentes',
          'pallier un problème (pas « à »). se rappeler quelque chose (ou se souvenir de). '
              'voire (sans « même » dans un style soigné). de suite (= à la suite) ≠ tout de suite (= immédiatement). '
              'quelque soit ✗ → quel que soit ✓. après que + indicatif.',
          examples: ['Il faut pallier ce problème.', 'Je me rappelle ce jour.', 'Venez tout de suite.', 'trois jours de suite'],
        ),
      ],
      exercises: [
        qcm('Quelle phrase est correcte ?', ['Il faut pallier à ce problème.', 'Il faut pallier ce problème.'], 1, 'Pallier est transitif direct.'),
        qcm('Quelle phrase est correcte ?',
            ['Je me rappelle de ce jour.', 'Je me rappelle ce jour.', 'Je me rappelle à ce jour.'], 1, 'Se rappeler + COD direct.'),
        err('Il est sorti dehors sans manteau.', 3, '(supprimer ce mot)', 'Sortir implique déjà « dehors » : pléonasme.'),
        qcm('« Venez ___ ! »', ['tout de suite', 'de suite'], 0, '« De suite » signifie « à la suite » : trois jours de suite.'),
        gap('Il est fatigué, ___ épuisé.', ['voire', 'voir'], 0, 'Voire = et même.'),
        qcm('Quelle est la bonne orthographe ?', ['infractus', 'infarctus'], 1, 'infarctus du myocarde.'),
        qcm('Quelle est la bonne orthographe ?', ['préventatif', 'préventif'], 1, 'préventif (de prévenir).'),
        qcm('Quelle phrase est correcte ?', [
          'Quelque soit ton choix, je t\'aiderai.',
          'Quel que soit ton choix, je t\'aiderai.'
        ], 1, 'Quel que soit : deux mots, quel s\'accorde.'),
        vf('« Au jour d\'aujourd\'hui » est un pléonasme.', true, 'Aujourd\'hui signifie déjà « au jour d\'hui ».'),
        assoc('Associez le pléonasme à sa forme corrigée.',
            ['monter en haut|monter', 'descendre en bas|descendre', 'au jour d\'aujourd\'hui|aujourd\'hui', 'se réunir ensemble|se réunir', 'puis ensuite|puis'],
            'Supprimez la répétition.'),
        qcm('Quelle phrase évite le pléonasme ?', ['Il est descendu en bas.', 'Il est descendu.'], 1, 'Descendre contient déjà l\'idée du bas.'),
        qcm('Quelle est la bonne orthographe ?', ['un aéroport', 'un aréoport'], 0, 'aéro- (air) : aéroport.'),
        spot('Nous allons collaborer {ensemble|(supprimer)} sur ce projet.', 'Collaborer implique déjà d\'être ensemble.'),
        spot('Je me {rappelle|souviens} de cette journée.', 'Se souvenir DE ; ou bien : je me rappelle cette journée.'),
      ],
    ),
    Lesson(
      id: 'm10l3',
      title: 'Négation et tournures fautives',
      subtitle: 'on n\'a pas, ce qu\'il fait, chez le médecin…',
      rules: const [
        RuleCard(
          'Ne pas oublier « ne »',
          'À l\'écrit, la négation a deux parties : ne… pas, ne… jamais, ne… rien. '
              'Avec « on » devant une voyelle, le « n\' » ne s\'entend presque pas : on n\'a pas, on n\'est jamais.',
          examples: ['Je ne sais pas.', 'On n\'a rien vu.', 'Il n\'a que dix euros.'],
          tip: 'Remplacez « on » par « il » : il n\'a pas → on n\'a pas.',
        ),
        RuleCard(
          'L\'interrogation indirecte',
          'Après « je me demande », « dis-moi », « je ne sais pas » : pas d\'inversion ni de « est-ce que ».',
          examples: ['Je me demande ce qu\'il fait.', 'Dis-moi où tu vas.'],
        ),
        RuleCard(
          'Autres fautes fréquentes',
          'chez + personne, à + lieu (chez le médecin, à la pharmacie) ; « quand même » (pas « comme même ») ; '
              'ils croient (pas « ils croivent ») ; je m\'en souviens / je me le rappelle (pas « je m\'en rappelle »).',
        ),
      ],
      exercises: [
        gap('On ___ pas fini.', ['a', 'n\'a'], 1, 'Il n\'a pas → on n\'a pas.'),
        gap('On ___ jamais trop prudent.', ['est', 'n\'est'], 1, 'Négation : ne… jamais.'),
        gap('Je ___ pas où il est.', ['sais', 'ne sais'], 1, 'À l\'écrit : ne… pas.'),
        gap('Il ___ que dix euros.', ['a', 'n\'a'], 1, '« ne… que » = seulement.'),
        qcm('Quelle phrase est correcte ?', ['Je me demande qu\'est-ce qu\'il fait.', 'Je me demande ce qu\'il fait.', 'Je me demande qu\'il fait.'], 1,
            'Interrogation indirecte : « ce que ».'),
        qcm('Quelle phrase est correcte ?', ['Dis-moi où vas-tu.', 'Dis-moi où tu vas.'], 1, 'Interrogation indirecte : pas d\'inversion.'),
        gap('Je vais ___ le médecin.', ['au', 'chez'], 1, 'Une personne : chez.'),
        gap('Je vais ___ boulangerie.', ['à la', 'chez la'], 0, 'Un lieu : à la.'),
        gap('Il fait froid, mais nous sortons ___.', ['comme même', 'quand même'], 1, 'Locution : quand même.'),
        typed('Ils (croire) ___ en toi.', ['croient'], 'Présent de croire : ils croient.'),
        qcm('Quelle phrase est correcte ?', ['Je m\'en rappelle.', 'Je m\'en souviens.'], 1, 'Se souvenir DE (en = de cela) ; se rappeler quelque chose.'),
        spot('On {a|n\'a} rien compris.', '« rien » est une négation : on n\'a rien compris.'),
        spot('Je {sais|ne sais} pas quoi dire.', 'À l\'écrit : ne… pas.'),
        spot('Il est allé {au|chez le} coiffeur.', 'Une personne : chez.'),
        vf('« On a pas » est correct à l\'écrit.', false, 'On écrit « on n\'a pas ».'),
        assoc('Associez la forme fautive à la forme correcte.',
            ['comme même|quand même', 'ils croivent|ils croient', 'je m\'en rappelle|je m\'en souviens', 'aller au docteur|aller chez le docteur'],
            'Fautes fréquentes à l\'oral qui se voient à l\'écrit.'),
      ],
    ),
  ],
);
