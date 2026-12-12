import '../models/lesson.dart';
import 'helpers.dart';

final module9 = CourseModule(
  id: 'm9',
  title: 'Ponctuation et typographie',
  emoji: '✒️',
  goal: 'Virgules, espaces, majuscules, noms propres, nombres, sigles et abréviations.',
  lessons: [
    Lesson(
      id: 'm9l1',
      title: 'La ponctuation',
      subtitle: 'Virgule, point-virgule, deux-points, suspension',
      rules: const [
        RuleCard(
          'La virgule',
          'On l\'emploie dans une énumération, avant et après une apposition, après un complément placé en tête de phrase, '
              'après une interjection. Jamais entre le sujet et son verbe, et pas avant « et » dans une énumération.',
          examples: ['Pierre, mon voisin, habite ici.', 'Demain, nous partons.', 'du pain, du lait et des œufs'],
          tip: 'Si vous pouvez supprimer le groupe sans casser la phrase, entourez-le de virgules.',
        ),
        RuleCard(
          'Point-virgule, deux-points, suspension',
          'Le point-virgule relie deux idées proches. Les deux-points introduisent une explication, une énumération, une citation. '
              'Les points de suspension sont toujours trois ; avec « etc. » on ne les ajoute pas.',
          examples: ['Il pleut ; nous restons.', 'Il y a trois choix : A, B ou C.', 'pommes, poires, etc.'],
        ),
      ],
      exercises: [
        vf('On met une virgule entre le sujet et le verbe.', false, 'Jamais de virgule entre le sujet et le verbe.'),
        vf('On écrit « etc... ».', false, 'On écrit « etc. » : le point abréviatif suffit.'),
        qcm('Où placer les virgules ?', [
          'Pierre, mon voisin habite ici.',
          'Pierre, mon voisin, habite ici.',
          'Pierre mon voisin, habite ici.'
        ], 1, 'L\'apposition « mon voisin » est entourée de virgules.'),
        qcm('Quelle phrase est correctement ponctuée ?', [
          'Demain, nous irons à la mer.',
          'Demain nous, irons à la mer.'
        ], 0, 'Virgule après le complément de temps en tête de phrase.'),
        err('Les élèves, applaudissent le professeur.', 1, 'élèves', 'Pas de virgule entre le sujet et le verbe.'),
        qcm('Après un point, on met :', ['une minuscule', 'une majuscule'], 1, 'Après un point, la phrase suivante commence par une majuscule.'),
        typed('Ajoutez la ponctuation : Pierre mon voisin habite ici', ['Pierre, mon voisin, habite ici.'],
            'Apposition entre virgules, point final.'),
        order(['Il', 'a', 'acheté', 'du', 'pain,', 'du', 'lait', 'et', 'des', 'œufs.'], 'Pas de virgule avant « et » dans une énumération.'),
        assoc('Associez chaque signe à son usage.',
            [',|énumération', ';|relier deux idées proches', ':|introduire une explication', '…|phrase inachevée', '« »|citation'],
            'Chaque signe a une fonction précise.'),
        qcm('Quelle phrase est correctement ponctuée ?', ['Il a dit : « Je viens. »', 'Il a dit, « je viens ».'], 0, 'Deux-points avant une citation, qui commence par une majuscule.'),
        qcm('Quelle phrase est correcte ?', ['Paul, viens ici !', 'Paul viens ici !'], 0, 'On sépare par une virgule le nom de la personne à qui l\'on parle.'),
        vf('Les points de suspension sont toujours au nombre de trois.', true, 'Trois points, ni plus ni moins.'),
        err('Mes amis, sont arrivés hier.', 1, 'amis', 'Pas de virgule entre le sujet et le verbe.'),
        err('Il a acheté des pommes, des poires, et des cerises.', 6, 'poires', 'Pas de virgule avant « et » dans une énumération simple.'),
        copie('Demain, si le temps le permet, nous irons à la mer.', 'Virgules autour de « si le temps le permet ».'),
      ],
    ),
    Lesson(
      id: 'm9l2',
      title: 'Typographie française',
      subtitle: 'Espaces, majuscules, nombres, abréviations',
      rules: const [
        RuleCard(
          'Les espaces',
          'En français, on met une espace (insécable de préférence) avant ; : ! ? et à l\'intérieur des guillemets « comme ceci ». '
              'Pas d\'espace avant la virgule et le point. Toujours une espace après.',
          examples: ['Que dis-tu ?', 'Attention : danger !', '« Bonjour », dit-il.'],
        ),
        RuleCard(
          'Majuscules et minuscules',
          'Majuscule : début de phrase, noms propres, habitants (un Français), titres d\'œuvres (Le Petit Prince). '
              'Minuscule : jours, mois, langues, adjectifs de nationalité, points cardinaux (le nord de la France).',
          examples: ['lundi 4 mars', 'Il parle français.', 'un Italien / un livre italien'],
        ),
        RuleCard(
          'Nombres, heures, abréviations',
          'Espace pour les milliers : 1 000, virgule pour les décimales : 3,5. '
              'On écrit 2e, 1er, 3es (pas 2ème). Heures : 14 h 30. '
              'Abréviations : M., Mme, Mlle, n°, etc.',
          examples: ['1 250,50 €', '2e étage', '14 h 30', 'Mme Dupont'],
        ),
      ],
      exercises: [
        vf('La forme correcte est « 2e » et non « 2ème ».', true, 'On écrit 2e, 3e, 4e…'),
        qcm('Quelle phrase est correcte ?', ['Nous partons le 3 Mai.', 'Nous partons le 3 mai.'], 1, 'Les mois s\'écrivent sans majuscule.'),
        qcm('Quelle phrase est correcte ?', ['Il parle Français.', 'Il parle français.'], 1, 'Les langues s\'écrivent en minuscule.'),
        qcm('Quelle écriture est correcte ?', ['Que dis-tu?', 'Que dis-tu ?'], 1, 'Espace avant le point d\'interrogation.'),
        err('Mon rendez-vous est Lundi matin.', 3, 'lundi', 'Les jours s\'écrivent en minuscule.'),
        typed('Abrégez « deuxième » : ___', ['2e'], 'On écrit 2e.'),
        typed('Écrivez en abrégé « quatorze heures trente » : ___', ['14 h 30'], 'Format : 14 h 30.'),
        qcm('Comment abrège-t-on « Madame » ?', ['Mme', 'Mme.', 'Md.'], 0, 'Pas de point : Mme.'),
        vf('En français, on met une espace avant « ; », « : », « ! » et « ? ».', true, 'Espace insécable avant les signes doubles.'),
        qcm('Quelle écriture est correcte ?', ['1000', '1 000', '1,000'], 1, 'Espace pour les milliers, virgule pour les décimales.'),
        qcm('Quelle phrase est correcte ?', ['Les Français aiment le pain.', 'Les français aiment le pain.'], 0, 'Nom d\'habitants : majuscule.'),
        qcm('Quelle phrase est correcte ?', ['C\'est un livre Anglais.', 'C\'est un livre anglais.'], 1, 'Adjectif de nationalité : minuscule.'),
        typed('Écrivez en abrégé « premier » : ___', ['1er'], 'On écrit 1er (et 1re au féminin).'),
        qcm('Quelle écriture est correcte ?', ['3,5 kg', '3.5 kg'], 0, 'Virgule décimale en français.'),
        spot('Nous partons {Mardi|mardi} prochain.', 'Les jours s\'écrivent en minuscule.'),
      ],
    ),
    Lesson(
      id: 'm9l3',
      title: 'Traits d\'union, -t- et inversion',
      subtitle: 'a-t-il, donne-le-moi, peut-être, vingt-deux',
      rules: const [
        RuleCard(
          'L\'inversion du sujet',
          'Dans une question, un trait d\'union relie le verbe et le pronom : viens-tu ? '
              'Si le verbe finit par une voyelle et le pronom commence par une voyelle, on ajoute -t- : a-t-il, va-t-on, chante-t-elle. '
              'Pas de -t- si le verbe finit déjà par t ou d : dit-il, prend-elle.',
          examples: ['Viens-tu ?', 'Que pense-t-il ?', 'Où va-t-on ?', 'Que dit-elle ?'],
        ),
        RuleCard(
          'Impératif et pronoms',
          'À l\'impératif, des traits d\'union relient le verbe et ses pronoms : donne-le-moi, rends-les-lui, prends-en, vas-y.',
          examples: ['Donne-le-moi.', 'Vas-y !', 'Prends-en deux.'],
        ),
        RuleCard(
          'Nombres et mots composés',
          'Traditionnellement, trait d\'union entre les éléments inférieurs à cent, sauf avec « et » : vingt-deux, quatre-vingt-dix, vingt et un. '
              'Les rectifications de 1990 admettent le trait d\'union partout (vingt-et-un, deux-cents). '
              'À retenir : peut-être (adverbe), c\'est-à-dire, là-bas, ci-dessous, au-dessus, celui-ci, quelques-uns.',
          examples: ['vingt-deux', 'vingt et un', 'peut-être', 'là-bas'],
          tip: '« Il peut être » (verbe) n\'a pas de trait d\'union : on peut dire « il pouvait être ».',
        ),
      ],
      exercises: [
        gap('Que ___ dit ?', ['a-t-il', 'a t-il', 'a-t\'il'], 0, 'Deux traits d\'union, pas d\'apostrophe.'),
        gap('Où ___ ce soir ?', ['va-t-on', 'va t\'on', 'va-t\'on'], 0, '-t- entre deux voyelles.'),
        gap('Que ___ ?', ['dit-il', 'dit-t-il'], 0, 'Le verbe finit déjà par t : pas de -t-.'),
        gap('___ la lettre, s\'il te plaît.', ['Donne-moi', 'Donne moi', 'Donnes-moi'], 0, 'Impératif + pronom : trait d\'union ; pas de s.'),
        gap('Tu veux du pain ? ___ !', ['Prends-en', 'Prend-en', 'Prends en'], 0, 'Prendre à l\'impératif : prends ; trait d\'union.'),
        gap('Il viendra ___ demain.', ['peut-être', 'peut être'], 0, 'Adverbe (= sans doute) : peut-être.'),
        gap('Il ___ en retard.', ['peut-être', 'peut être'], 1, 'Verbe pouvoir + être (il pouvait être).'),
        qcm('Comment écrit-on 92 (orthographe traditionnelle) ?', ['quatre-vingt-douze', 'quatre vingt douze', 'quatre-vingts-douze'], 0,
            'Traits d\'union entre les éléments ; « vingts » perd son s car il est suivi d\'un nombre.'),
        qcm('Comment écrit-on 21 (orthographe traditionnelle) ?', ['vingt-et-un', 'vingt et un', 'vingt-un'], 1,
            '« et » remplace le trait d\'union. Les rectifications de 1990 admettent aussi vingt-et-un.'),
        typed('Ajoutez les traits d\'union : « Rends les moi » → ___', ['Rends-les-moi'], 'Impératif + deux pronoms : deux traits d\'union.'),
        spot('Que {pense-il|pense-t-il} de cela ?', 'Deux voyelles se suivent : -t-.'),
        spot('Nous nous retrouverons {la-bas|là-bas} à midi.', 'là-bas : accent grave et trait d\'union.'),
        spot('Il a vingt-deux ans et sa sœur en a dix-huit.', 'Phrase correcte.'),
        vf('On écrit « dit-il » sans « -t- » car le verbe se termine déjà par un t.', true, 'Le t se prononce déjà.'),
        order(['Où', 'va-t-il', 'ce', 'soir', '?'], 'Inversion : va-t-il.'),
      ],
    ),
    Lesson(
      id: 'm9l4',
      title: 'Majuscules et noms propres',
      subtitle: 'Lieux, institutions, fêtes, titres, majuscules accentuées',
      rules: const [
        RuleCard(
          'Nom propre et nom commun',
          'La majuscule marque ce qui est unique : personnes, pays, villes, fleuves, montagnes, rues. '
              'Le nom commun qui accompagne le nom propre reste en minuscule : l\'océan Atlantique, la mer Méditerranée, le mont Blanc, la rue de la Paix, la tour Eiffel. '
              'Les noms de famille ne prennent pas de s au pluriel : les Martin.',
          examples: ['la Loire', 'l\'océan Atlantique', 'la tour Eiffel', 'les Dupont'],
        ),
        RuleCard(
          'Institutions, fêtes et événements',
          'Organisme unique : majuscule au premier nom, l\'adjectif qui suit reste en minuscule (l\'Assemblée nationale, la Sécurité sociale). '
              'On écrit le ministère de l\'Intérieur, l\'État (la nation) mais l\'état (la condition), la République. '
              'Fêtes : Noël, Pâques, la Toussaint, la Saint-Valentin (trait d\'union pour la fête, mais saint Valentin pour le saint). '
              'Événements : la Révolution française, la Seconde Guerre mondiale.',
          examples: ['l\'Assemblée nationale', 'l\'État / en bon état', 'la Saint-Jean', 'la Seconde Guerre mondiale'],
        ),
        RuleCard(
          'Points cardinaux, titres d\'œuvres, accents',
          'Point cardinal : minuscule pour une direction (le nord de la ville), majuscule pour une région (le Nord, le Midi, l\'Amérique du Sud). '
              'Titre d\'œuvre : majuscule au premier mot ; s\'il s\'agit d\'un article défini, aussi au nom qui suit et à l\'adjectif placé devant (Le Petit Prince, Les Misérables). '
              'Les majuscules gardent leurs accents : À bientôt, État, Ça va, Émile.',
          examples: ['le sud de Lyon / le Sud-Ouest', 'Le Petit Prince', 'À demain !', 'Écoles fermées'],
          tip: 'Sans accent, une majuscule peut tromper : « PECHEUR » = pêcheur ou pécheur ?',
        ),
      ],
      exercises: [
        qcm('Quelle phrase est correcte ?', ['Il habite dans le Sud de la ville.', 'Il habite dans le sud de la ville.'], 1,
            'Direction ou partie d\'un lieu : minuscule. La majuscule est pour la région : le Sud, le Midi.'),
        gap('Ils ont traversé l\'___ Atlantique à la voile.', ['océan', 'Océan'], 0,
            'Le nom commun géographique (océan, mer, mont, rue) reste en minuscule ; seul le nom propre prend la majuscule.'),
        qcm('Quelle écriture est correcte ?', ['la Seconde Guerre Mondiale', 'la Seconde Guerre mondiale', 'la seconde guerre mondiale'], 1,
            'Événement historique : majuscule au nom et à l\'adjectif placé avant ; l\'adjectif placé après reste en minuscule.'),
        qcm('Quelle écriture est correcte ?', ['l\'Assemblée Nationale', 'l\'Assemblée nationale', 'l\'assemblée nationale'], 1,
            'Institution unique : majuscule au premier nom ; l\'adjectif qui suit reste en minuscule.'),
        gap('Le ministère de l\'___ a publié un communiqué.', ['Intérieur', 'intérieur'], 0,
            'On écrit « le ministère de l\'Intérieur » : ministère en minuscule, le domaine en majuscule.'),
        qcm('Quelle phrase est correcte ?', ['L\'état a voté une nouvelle loi.', 'L\'État a voté une nouvelle loi.'], 1,
            'L\'État (la nation, les pouvoirs publics) prend une majuscule ; « l\'état » (la condition) n\'en prend pas : en bon état.'),
        typed('Écrivez en début de phrase, avec la bonne majuscule : « à bientôt » → ___', ['À bientôt'],
            'Les majuscules gardent leurs accents : À, É, È, Ç.'),
        vf('En français, les majuscules prennent les accents : on écrit « État » et « À demain ».', true,
            'L\'Académie française recommande l\'accent sur les majuscules : il évite des confusions (PECHEUR : pêcheur ou pécheur ?).'),
        gap('Nous fêterons la ___ en amoureux.', ['Saint-Valentin', 'saint Valentin', 'Saint Valentin'], 0,
            'La fête : majuscule et trait d\'union (la Saint-Valentin) ; le saint lui-même : saint Valentin.'),
        qcm('Comment écrire le titre du livre de Saint-Exupéry ?', ['le petit prince', 'Le petit prince', 'Le Petit Prince'], 2,
            'Titre commençant par un article défini : majuscule à l\'article, au nom qui suit et à l\'adjectif placé devant ce nom.'),
        spot('Nous partirons en {Juillet|juillet} vers le {Sud|sud} de l\'Espagne.',
            'Mois et direction : minuscules. L\'Espagne, nom de pays, garde sa majuscule.'),
        spot('Le président de la {république|République} recevra les {Maires|maires} de France.',
            'La République (l\'État) : majuscule. « président » et « maires » sont des noms communs : minuscule.'),
        err('Nous avons fêté Noël chez les Dupont, le 25 Décembre.', 9, 'décembre.',
            'Les mois s\'écrivent en minuscule. Noël (fête) prend une majuscule ; « les Dupont » : pas de s aux noms de famille.'),
        assoc('Associez chaque description à son écriture.', [
          'un habitant de Paris|un Parisien',
          'la langue de l\'Italie|l\'italien',
          'un produit d\'Espagne|un produit espagnol',
          'la fête du 25 décembre|Noël',
        ], 'Habitants et fêtes : majuscule ; langues et adjectifs : minuscule.'),
        dictee('À Pâques, nous irons voir la tour Eiffel avec les Martin.',
            'À : majuscule accentuée ; Pâques : fête ; la tour Eiffel : nom commun en minuscule, nom propre en majuscule ; les Martin : pas de s.'),
      ],
    ),
    Lesson(
      id: 'm9l5',
      title: 'Sigles, abréviations et symboles',
      subtitle: 'SNCF, M., Mme, etc., n°, 25 %, 12 €, 9 h 30',
      rules: const [
        RuleCard(
          'Les sigles',
          'Un sigle s\'écrit en capitales, sans points : la SNCF, la TVA, un PDG. Il est invariable : des PME, des CD. '
              'Un sigle qui se prononce comme un mot et qui est entré dans l\'usage peut s\'écrire comme un nom ordinaire : l\'Unesco, un ovni, le sida.',
          examples: ['la SNCF', 'des PME', 'l\'Unesco'],
        ),
        RuleCard(
          'Les abréviations',
          'On met un point quand la fin du mot est coupée : M. (Monsieur), MM. (Messieurs), p. (page), cf. '
              'Pas de point quand l\'abréviation garde la dernière lettre du mot : Mme, Mlle, Dr, Me (maître), n°. '
              '« etc. » prend un seul point, jamais de points de suspension, et une virgule avant.',
          examples: ['M. Durand', 'Mme Leroy', 'le Dr Martin', 'des pommes, des poires, etc.'],
          tip: 'Monsieur s\'abrège M. en français ; Mr est l\'abréviation anglaise.',
        ),
        RuleCard(
          'Symboles, unités, ordinaux',
          'Les symboles se placent après le nombre, avec une espace (insécable), sans point ni s : 25 %, 12 €, 10 km, 3 kg, 9 h 30. '
              'Ordinaux : 1er, 1re, 2e (pas 1ère, 2ème ni 2nd) ; siècles en chiffres romains : le XXIe siècle.',
          examples: ['25 %', '15 €', '12 km', '9 h 30', 'la 1re place', 'le XXIe siècle'],
        ),
      ],
      exercises: [
        qcm('Quelle écriture est correcte ?', ['la S.N.C.F.', 'la SNCF', 'la Sncf'], 1, 'Sigle : capitales sans points.'),
        gap('Les ___ embauchent de plus en plus.', ['PME', 'PMEs', 'PME\'s'], 0, 'Les sigles sont invariables : des PME.'),
        qcm('Comment abrège-t-on « Monsieur » en français ?', ['Mr', 'M.', 'Mr.'], 1, 'En français : M. (Mr est l\'abréviation anglaise).'),
        vf('On écrit « Mme » sans point, car l\'abréviation garde la dernière lettre du mot.', true,
            'Point seulement si la fin du mot est coupée (M. pour Monsieur) ; pas de point pour Mme, Dr, Me, n°.'),
        qcm('Quelle écriture est correcte ?', ['des pommes, des poires, etc.', 'des pommes, des poires, etc...', 'des pommes, des poires etc…'], 0,
            '« etc. » : une virgule avant, un seul point, jamais de points de suspension.'),
        typed('Abrégez « numéro » : la chambre ___ 12', ['n°'], 'On écrit n° (n minuscule suivi du signe °).'),
        qcm('Quelle écriture est correcte ?', ['25%', '25 %', '25 pour cents'], 1, 'Une espace (insécable) entre le nombre et le symbole : 25 %, 12 €, 10 km.'),
        qcm('Quelle écriture est correcte ?', ['€15', '15 €', '15€'], 1, 'Le symbole de l\'euro se place après le nombre, avec une espace.'),
        gap('La randonnée fait 12 ___.', ['km', 'kms', 'km.'], 0, 'Les symboles d\'unités sont invariables et sans point : 12 km, 3 kg.'),
        typed('Abrégez « première » : elle est arrivée ___ au concours.', ['1re'],
            'Abréviation recommandée : 1re (1er au masculin) ; « 1ère » est déconseillé.'),
        qcm('Quelle écriture est correcte ?', ['le XXIème siècle', 'le XXIe siècle', 'le 21ème siècle'], 1,
            'Siècle en chiffres romains (capitales) suivis de « e » : le XXIe siècle.'),
        spot('Le rendez-vous est fixé à {9h30|9 h 30} avec {Mr|M.} Durand.',
            'Heure : 9 h 30 (avec des espaces) ; Monsieur s\'abrège M. en français.'),
        err('Nous avons rencontré le Dr. Martin hier.', 4, 'Dr',
            'Docteur s\'abrège Dr, sans point : l\'abréviation garde la dernière lettre du mot (r).'),
        assoc('Associez chaque mot à son abréviation.', [
          'Madame|Mme',
          'Messieurs|MM.',
          'Maître (avocat)|Me',
          'Docteur|Dr',
          'numéro|n°',
        ], 'Point seulement si la fin du mot est coupée (MM. pour Messieurs).'),
        spot('Le prix affiché comprend la {t.v.a.|TVA} et les frais de port.',
            'Sigle : capitales sans points (la TVA, la SNCF).'),
        copie('Mme Leroy a réservé deux places dans le TGV de 9 h 30 : 45 € par personne.',
            'Mme sans point ; TGV en capitales sans point ; 9 h 30 et 45 € avec des espaces.'),
      ],
    ),
  ],
);
