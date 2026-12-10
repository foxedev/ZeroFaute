import '../models/lesson.dart';
import 'helpers.dart';

final module11 = CourseModule(
  id: 'm11',
  title: 'Rédiger sans faute',
  emoji: '🏆',
  goal: 'Connecteurs, courriels professionnels, relecture méthodique et dictées finales.',
  lessons: [
    Lesson(
      id: 'm11l1',
      title: 'Connecteurs et structure',
      subtitle: 'Relier ses idées avec justesse',
      rules: const [
        RuleCard(
          'Les connecteurs logiques',
          '• Cause : car, parce que, puisque, en effet. • Conséquence : donc, par conséquent, c\'est pourquoi, ainsi. '
              '• Opposition : mais, pourtant, cependant, toutefois, en revanche. • Concession : bien que (+ subjonctif), même si. '
              '• Addition : de plus, en outre, par ailleurs. • Ordre : d\'abord, ensuite, puis, enfin. • Conclusion : en conclusion, pour conclure.',
          tip: 'Ne mettez pas deux connecteurs de même sens dans la même phrase (« mais pourtant » est lourd).',
        ),
        RuleCard(
          'Structurer un paragraphe',
          'Une idée par paragraphe : phrase d\'introduction, développement avec exemple, phrase de conclusion. '
              'Chaque phrase commence par une majuscule et se termine par un point.',
        ),
      ],
      exercises: [
        assoc('Associez chaque connecteur à sa valeur.',
            ['car|cause', 'donc|conséquence', 'cependant|opposition', 'en outre|addition', 'enfin|conclusion'],
            'Identifier la valeur du connecteur évite les contresens.'),
        gap('Il a raté son train, ___ il est arrivé en retard.', ['donc', 'car'], 0, 'Conséquence : donc.'),
        gap('Il est arrivé en retard ___ il a raté son train.', ['car', 'donc'], 0, 'Cause : car.'),
        gap('Il fait froid ; ___, nous sortons.', ['pourtant', 'donc'], 0, 'Opposition : pourtant.'),
        gap('___ il soit malade, il est venu.', ['Bien qu\'', 'Parce qu\''], 0, 'Concession : bien que + subjonctif.'),
        qcm('Quel connecteur introduit une opposition ?', ['en revanche', 'par conséquent', 'de plus'], 0, 'En revanche oppose deux idées.'),
        vf('« Puisque » introduit une cause connue de tous.', true, 'Parce que : cause nouvelle ; puisque : cause connue.'),
        order(['Je', 'rédige', 'd\'abord,', 'puis', 'je', 'relis.'], 'Ordre : d\'abord, puis.'),
      ],
    ),
    Lesson(
      id: 'm11l2',
      title: 'Écrire un courriel professionnel',
      subtitle: 'Formules d\'appel, de politesse et pièges',
      rules: const [
        RuleCard(
          'Appel et formules finales',
          'Interlocuteur inconnu : « Madame, Monsieur, ». Connu : « Bonjour Madame Dupont, ». '
              'Fin courante : « Cordialement, » ou « Bien cordialement, ». Lettre formelle : « Je vous prie d\'agréer, Madame, Monsieur, '
              'l\'expression de mes salutations distinguées. »',
        ),
        RuleCard(
          'Ci-joint, ci-inclus',
          '« ci-joint » est invariable placé avant le nom (ci-joint la facture), '
              'et s\'accorde s\'il est placé après (la facture ci-jointe).',
          examples: ['Veuillez trouver ci-joint les documents.', 'Les documents ci-joints.'],
        ),
        RuleCard(
          'Politesse',
          'Vouvoyez, évitez les abréviations SMS, relisez avant d\'envoyer. '
              'Remerciez simplement : « Je vous remercie de votre réponse. »',
          tip: 'Objet clair, texte court, un seul sujet par courriel.',
        ),
      ],
      exercises: [
        qcm('Quelle formule d\'appel convient à une destinataire inconnue ?', ['Salut Madame,', 'Madame,', 'Chère amie,'], 1, 'Neutre et formel.'),
        qcm('Quelle phrase est correcte ?', [
          'Veuillez trouver ci-joints les documents.',
          'Veuillez trouver ci-joint les documents.',
          'Veuillez trouver ci-jointe les documents.'
        ], 1, 'Avant le nom : invariable.'),
        gap('La facture ___ est à régler.', ['ci-joint', 'ci-jointe'], 1, 'Après le nom : accord.'),
        qcm('Quelle fin de courriel est la plus professionnelle ?', ['Bisous !', 'Cordialement,', 'À+'], 1, 'Cordialement est neutre.'),
        vf('Dans un courriel formel, on vouvoie son interlocuteur.', true, 'Le vouvoiement est la règle.'),
        err('Je vous remercie d\'avance de votre réponses.', 6, 'réponse.', 'Une seule réponse : singulier.'),
        typed('Je vous prie d\'___ (verbe agréer) mes salutations distinguées.', ['agréer'], 'Infinitif après « de » : agréer.'),
        dictee('Je reste à votre disposition pour tout renseignement complémentaire.',
            'renseignement : un seul n ; complémentaire : accent aigu.'),
      ],
    ),
    Lesson(
      id: 'm11l3',
      title: 'Relecture et dictées finales',
      subtitle: 'Épreuve du feu : tout ensemble',
      rules: const [
        RuleCard(
          'La méthode de relecture en 6 passes',
          '1. Ponctuation et majuscules. 2. Sujet-verbe : entourez chaque verbe, trouvez le sujet. '
              '3. Participes passés : repérez l\'auxiliaire et le COD. 4. Homophones : a/à, et/est, on/ont, ce/se, ses/ces, ça/sa… '
              '5. Accents et mots difficiles. 6. Lecture à voix haute puis à l\'envers (phrase par phrase).',
          tip: 'Changez la police ou imprimez : votre œil voit mieux ce qu\'il ne reconnaît plus.',
        ),
      ],
      exercises: [
        dictee('Les enfants que j\'ai croisés ce matin s\'étaient perdus dans la forêt.',
            'Accord de « croisés » (COD « que » avant) ; « s\'étaient perdus » ; accent circonflexe sur forêt.'),
        dictee('Quoiqu\'il soit fatigué, il a terminé son travail ; c\'est pourquoi nous l\'avons félicité.',
            'Quoiqu\'il + subjonctif ; point-virgule ; c\'est pourquoi.'),
        dictee('Ma sœur m\'a dit qu\'elle viendrait à midi, à moins qu\'il ne pleuve.',
            'm\'a (m\' + a) ; qu\'elle ; à moins que + subjonctif (« ne » explétif).'),
        dictee('Elles se sont écrit plusieurs lettres, puis elles se sont rencontrées à Paris.',
            '« se sont écrit » (COI : invariable) ; « se sont rencontrées » (COD : accord).'),
        dictee('Quels que soient vos choix, nous les respecterons.',
            '« Quels que » en deux mots, accordé avec « choix ».'),
        err('Les fleurs que j\'ai cueilli sont magnifiques.', 4, 'cueillies', 'COD « que » = les fleurs, placé avant.'),
        err('Ils s\'est trompé de chemin.', 1, 'se sont', 'Sujet « ils » : se sont trompés.'),
      ],
    ),
  ],
);
