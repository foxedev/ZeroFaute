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
      ],
    ),
  ],
);
