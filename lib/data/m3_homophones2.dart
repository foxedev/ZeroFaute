import '../models/lesson.dart';
import 'helpers.dart';

final module3 = CourseModule(
  id: 'm3',
  title: 'Homophones (2/2)',
  emoji: '🔎',
  goal: 'ce/se, ces/ses, c\'est/s\'est, ça/sa, la/l\'a/là, leur/leurs, quel/qu\'elle, peu/peut, quand/quant, tout/tous.',
  lessons: [
    Lesson(
      id: 'm3l1',
      title: 'ce / se  ·  ces / ses  ·  c\'est / s\'est  ·  ça / sa',
      subtitle: 'Quatre familles de confusions',
      rules: const [
        RuleCard(
          'ce ou se ?',
          '« ce » est un déterminant ou un pronom démonstratif (ce livre, ce que). '
              '« se » est un pronom réfléchi placé devant un verbe (il se lave).',
          examples: ['ce matin', 'Il se lave.'],
          tip: 'Test : mettez « me » à la place. « Il me lave » → c\'est « se ».',
        ),
        RuleCard(
          'ces ou ses ?',
          '« ces » désigne (ce, cet, cette → ces). « ses » indique la possession (son, sa → ses).',
          examples: ['ces oiseaux (cet oiseau)', 'ses clés (sa clé)'],
        ),
        RuleCard(
          'c\'est ou s\'est ?',
          '« c\'est » = « cela est » (cela était). « s\'est » = pronom + verbe être, devant un participe passé : '
              'il s\'est lavé (il s\'était lavé).',
          examples: ['C\'est une bonne idée.', 'Elle s\'est trompée.'],
        ),
        RuleCard(
          'ça, sa ou çà ?',
          '« ça » = « cela ». « sa » est un possessif féminin (« ma », « ta »). « çà » est un adverbe (çà et là).',
          examples: ['Ça va ?', 'sa chambre (ma chambre)'],
        ),
      ],
      exercises: [
        gap('Il ___ lave les mains.', ['ce', 'se'], 1, 'Il me lave ? Non, donc « se » devant le verbe.'),
        gap('___ matin, il fait froid.', ['Ce', 'Se'], 0, 'Déterminant : ce matin.'),
        gap('Marie a perdu ___ clés (ce sont les siennes).', ['ces', 'ses'], 1, 'Sa clé → ses clés.'),
        gap('Regarde ___ oiseaux, là-bas !', ['ces', 'ses'], 0, 'Cet oiseau → ces oiseaux.'),
        gap('Elle ___ trompée de route.', ['s\'est', 'c\'est'], 0, 'Elle s\'était trompée : verbe pronominal.'),
        gap('___ une bonne idée.', ['S\'est', 'C\'est'], 1, 'Cela est une bonne idée.'),
        gap('___ va très bien, merci.', ['Ça', 'Sa'], 0, 'Cela va très bien.'),
        gap('Elle range ___ chambre.', ['ça', 'sa'], 1, 'Ma chambre : possessif.'),
        err('Il c\'est blessé en jouant.', 1, 's\'est',
            'Il s\'était blessé : verbe pronominal.'),
        vf('Dans « Il s\'est réveillé tôt », on peut remplacer « s\'est » par « s\'était ».', true,
            'C\'est bien le verbe être précédé de « se ».'),
        qcm('Quelle phrase est correcte ?', [
          'Sa va ce passer très bien.',
          'Ça va se passer très bien.',
          'Ça va ce passer très bien.'
        ], 1, 'Cela va + me passer → « se passer ».'),
        gap('Il ___ demande pourquoi.', ['ce', 'se'], 1, 'Il me demande → « se » devant le verbe.'),
        gap('___ que tu dis est vrai.', ['Ce', 'Se'], 0, 'Pronom démonstratif : ce que.'),
        spot('{Ses|Ces} fleurs-là sont fanées.', '« -là » désigne : démonstratif « ces ».'),
        spot('Il {ce|se} prépare pour sa compétition.', 'Il me prépare → « se ».'),
        dictee('C\'est ainsi qu\'il s\'est blessé en rangeant ses outils.', 'C\'est (cela est) ; s\'est (verbe pronominal) ; ses outils (les siens).'),
      ],
    ),
    Lesson(
      id: 'm3l2',
      title: 'la / l\'a / là  ·  ma / m\'a  ·  leur / leurs  ·  quel / qu\'elle',
      subtitle: 'Les pièges des petits mots',
      rules: const [
        RuleCard(
          'la, l\'a ou là ?',
          '« la » est un article ou un pronom ; « l\'a » = l\' + a (verbe avoir, « l\'avait ») ; '
              '« là » = lieu, avec accent.',
          examples: ['La porte', 'Je la connais.', 'Il l\'a vu.', 'Pose-le là.'],
        ),
        RuleCard(
          'ma ou m\'a ?',
          '« ma » est possessif (« mon »). « m\'a » = me + a (« m\'avait »).',
          examples: ['ma trousse', 'Il m\'a prêté son vélo.'],
        ),
        RuleCard(
          'leur ou leurs ?',
          'Devant un nom, « leur » est un déterminant et prend un « s » si le nom est pluriel (leurs jouets). '
              'Devant un verbe, « leur » est un pronom : toujours invariable (je leur parle).',
          examples: ['leurs amis', 'Je leur parle.'],
        ),
        RuleCard(
          'quel(le)(s) ou qu\'elle(s) ?',
          '« quel(le)(s) » s\'accorde avec le nom (quelle heure ?). « qu\'elle(s) » = que + elle (il faut qu\'elle vienne). '
              'Test : remplacez « elle » par « il » ; « quel que soit » s\'écrit en deux mots.',
          examples: ['Quelle heure est-il ?', 'Je crois qu\'elle est partie.', 'Quel que soit ton choix'],
        ),
        RuleCard(
          'peu, peut, peux',
          '« peu » = pas beaucoup. « peut / peux » = verbe pouvoir (« pouvait »).',
          examples: ['peu de temps', 'Il peut venir.', 'Tu peux le faire.'],
        ),
        RuleCard(
          'quand, quant, qu\'en',
          '« quand » = à quel moment. « quant à » = en ce qui concerne. « qu\'en » = que + en.',
          examples: ['Quand viendras-tu ?', 'Quant à moi, je reste.', 'Qu\'en penses-tu ?'],
        ),
        RuleCard(
          'tout, tous, toute(s)',
          'Devant un adjectif, « tout » est invariable s\'il est masculin, ou féminin commençant par une voyelle ou un h muet (tout étonnée). '
              'Il s\'accorde devant un adjectif féminin commençant par une consonne : elle est toute seule. '
              'Comme pronom pluriel, « tous » se prononce [tous] : Ils sont tous là.',
          examples: ['tout content', 'toute contente', 'tous les jours'],
        ),
      ],
      exercises: [
        gap('Il ___ vu hier soir.', ['la', 'l\'a', 'là'], 1, 'Il l\'avait vu : l\' + a.'),
        gap('Pose ton sac ___, sur la chaise.', ['la', 'l\'a', 'là'], 2, 'Lieu : « là » avec accent.'),
        gap('Je ne ___ connais pas.', ['la', 'l\'a', 'là'], 0, 'Pronom devant le verbe : « la ».'),
        gap('Mon frère ___ prêté son vélo.', ['ma', 'm\'a'], 1, 'Il m\'avait prêté : m\' + a.'),
        gap('J\'ai oublié ___ trousse.', ['ma', 'm\'a'], 0, 'Mon : possessif.'),
        gap('Les enfants rangent ___ jouets.', ['leur', 'leurs'], 1, 'Nom pluriel : leurs jouets.'),
        gap('Je ___ parle souvent.', ['leur', 'leurs'], 0, 'Pronom devant un verbe : invariable.'),
        gap('___ que soit ton choix, je le respecterai.', ['Quel', 'Qu\'elle'], 0, '« Quel que soit » : deux mots.'),
        gap('Je crois ___ est partie.', ['quelle', 'qu\'elle'], 1, 'Je crois qu\'il est parti → qu\'elle.'),
        gap('Il ___ pleuvoir demain.', ['peu', 'peut'], 1, 'Il pouvait pleuvoir : verbe pouvoir.'),
        gap('___ il pleut, nous restons à la maison.', ['Quand', 'Quant', 'Qu\'en'], 0, 'Moment : « quand ».'),
        gap('___ à moi, je reste.', ['Quand', 'Quant', 'Qu\'en'], 1, '« Quant à » = en ce qui concerne.'),
        gap('Elle est ___ petite.', ['tout', 'toute', 'tous'], 1,
            'Devant un adjectif féminin qui commence par une consonne, « tout » s\'accorde : toute petite.'),
        gap('Elle est ___ étonnée.', ['tout', 'toute', 'tous'], 0,
            'Devant une voyelle ou un h muet, « tout » reste invariable : tout étonnée.'),
        err('Les enfants ont rangé leur jouets.', 4, 'leurs', 'Le nom « jouets » est pluriel.'),
        qcm('Quelle phrase est correcte ?', [
          'Il l\'a dit qu\'elle est partie là-bas.',
          'Il la dit quelle est partie là-bas.',
          'Il l\'a dit qu\'elle est partie la-bas.'
        ], 0, 'l\'a (avoir), qu\'elle (que + elle), là-bas (lieu).'),
      ],
    ),
    Lesson(
      id: 'm3l3',
      title: 'sans / s\'en · si / s\'y · ni / n\'y · dans / d\'en · mais / mes',
      subtitle: 'Les petits mots devant un verbe',
      rules: const [
        RuleCard(
          'Le réflexe « se / ne / de + en / y »',
          'Quand le petit mot est suivi d\'un verbe, pensez à une élision : s\'en (se + en), s\'y (se + y), '
              'n\'y (ne + y), d\'en (de + en), c\'en (cela en).',
          examples: ['Il s\'en va.', 'Il s\'y rend.', 'Je n\'y vais pas.', 'Il vient d\'en parler.', 'C\'en est trop !'],
          tip: 'Remplacez par une autre personne : « je m\'en vais » → donc « il s\'en va ».',
        ),
        RuleCard(
          'Les autres sens',
          'sans = le contraire de « avec » ; si = condition (ou « tellement ») ; ni = négation (ni… ni) ; '
              'dans = à l\'intérieur ; mais = opposition ; mes = possessif (mon, ma → mes) ; met(s) = verbe mettre ; mai = le mois.',
          examples: ['sans sucre', 'si tu veux', 'ni thé ni café', 'dans le tiroir', 'mes amis', 'il met la table'],
        ),
      ],
      exercises: [
        gap('Il est parti ___ dire au revoir.', ['sans', 's\'en', 'c\'en'], 0, 'Le contraire de « avec » : sans.'),
        gap('Elle ___ souvient très bien.', ['sans', 's\'en', 'c\'en'], 1, 'Se souvenir de cela : s\'en souvenir.'),
        gap('Arrêtez, ___ est trop !', ['sans', 's\'en', 'c\'en'], 2, 'Cela en est trop : c\'en.'),
        gap('Il ___ rend chaque été.', ['si', 's\'y'], 1, 'Il se rend là-bas : s\'y.'),
        gap('___ tu viens, préviens-moi.', ['Si', 'S\'y'], 0, 'Condition : si.'),
        gap('Je ___ suis jamais allé.', ['ni', 'n\'y'], 1, 'Je ne suis jamais allé là : n\'y.'),
        gap('Il n\'aime ni le thé ___ le café.', ['ni', 'n\'y'], 0, 'Négation double : ni… ni.'),
        gap('Il vient ___ parler à son chef.', ['dans', 'd\'en'], 1, 'Il vient de parler de cela : d\'en.'),
        gap('Les clés sont ___ le tiroir.', ['dans', 'd\'en'], 0, 'À l\'intérieur : dans.'),
        gap('J\'ai rangé ___ affaires.', ['mais', 'mes', 'met'], 1, 'Possessif : mes.'),
        gap('Il pleut, ___ nous sortons quand même.', ['mais', 'mes', 'met'], 0, 'Opposition : mais.'),
        gap('Elle ___ la table.', ['mais', 'mes', 'met'], 2, 'Verbe mettre : elle met.'),
        spot('Il est venu {s\'en|sans} son cahier.', 'Le contraire de « avec » : sans.'),
        spot('Je {ni|n\'y} crois pas.', 'Je ne crois pas à cela : n\'y.'),
        spot('Ils {si|s\'y} sont rendus en train.', 'Ils se sont rendus là-bas : s\'y.'),
        vf('Dans « Il s\'en va », on pourrait écrire « sans ».', false, 'C\'est le verbe « s\'en aller » : se + en.'),
        assoc('Associez chaque forme à sa décomposition.',
            ['s\'en|se + en', 'c\'en|cela + en', 's\'y|se + y', 'n\'y|ne + y', 'd\'en|de + en'], 'Chaque apostrophe cache un mot élidé.'),
      ],
    ),
    Lesson(
      id: 'm3l4',
      title: 'Homophones lexicaux',
      subtitle: 'verre / vert / vers, cour / cours / court, foi / fois / foie…',
      rules: const [
        RuleCard(
          'Le sens décide',
          'Ces mots se prononcent pareil mais n\'ont rien à voir : seul le sens de la phrase permet de choisir. '
              'La famille de mots aide souvent : court → courte ; cours → courir ; vert → verte.',
          examples: [
            'un verre d\'eau / le feu vert / vers la gare / un ver de terre',
            'la cour de récréation / le cours de français / un texte court',
            'la foi / une fois / le foie',
            'la voie ferrée / la voix / je vois',
            'un conte de fées / un compte bancaire / le comte (titre)',
          ],
          tip: 'En cas de doute, mettez le mot au féminin ou cherchez un mot de la même famille.',
        ),
      ],
      exercises: [
        gap('Il boit un ___ d\'eau.', ['verre', 'vert', 'vers', 'ver'], 0, 'Récipient : verre.'),
        gap('Le feu passe au ___.', ['verre', 'vert', 'vers', 'ver'], 1, 'Couleur : vert (verte).'),
        gap('Il marche ___ la gare.', ['verre', 'vert', 'vers', 'ver'], 2, 'Direction : vers.'),
        gap('Les enfants jouent dans la ___.', ['cour', 'cours', 'court'], 0, 'Espace extérieur : la cour.'),
        gap('Le ___ de français commence à neuf heures.', ['cour', 'cours', 'court'], 1, 'Leçon : le cours.'),
        gap('Ce texte est trop ___.', ['cour', 'cours', 'court'], 2, 'Adjectif : court (courte).'),
        gap('Je te l\'ai dit cent ___ !', ['foi', 'fois', 'foie'], 1, 'Nombre de répétitions : fois.'),
        gap('Il a mal au ___.', ['foi', 'fois', 'foie'], 2, 'Organe : le foie.'),
        gap('Elle chante d\'une ___ douce.', ['voie', 'voix', 'vois'], 1, 'Son de la parole : la voix.'),
        gap('Le train arrive ___ 3.', ['voie', 'voix', 'vois'], 0, 'Chemin, rails : la voie.'),
        gap('Il raconte un ___ de fées.', ['compte', 'comte', 'conte'], 2, 'Histoire : un conte.'),
        gap('Elle a ouvert un ___ en banque.', ['compte', 'comte', 'conte'], 0, 'Compte bancaire (de compter).'),
        gap('Une ___ de chaussures.', ['père', 'paire', 'pair'], 1, 'Deux objets : une paire.'),
        spot('Il a mangé du {pin|pain} frais.', 'Aliment : le pain ; le pin est un arbre.'),
        spot('La table mesure un {maître|mètre} de long.', 'Unité de longueur : le mètre.'),
        assoc('Associez chaque mot à son sens.',
            ['chêne|arbre', 'chaîne|suite d\'anneaux', 'sain|en bonne santé', 'saint|personnage religieux', 'sein|poitrine'],
            'Même son, sens différents.'),
      ],
    ),
  ],
);
