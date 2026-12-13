import '../models/dictation_template.dart';

// Modèles de dictées : chaque modèle donne de nombreuses variantes, car le
// sujet change (genre et nombre) et chaque emplacement propose plusieurs
// phrases. Les accords suivent le sujet et chaque mot piège reçoit une
// explication exacte.
//
// Règles de rédaction (voir aussi dictations.dart) :
// - le genre et le nombre du sujet doivent s'entendre ou se déduire
//   (« la voisine », « les cousines », « les factures »), jamais « les employées » ;
// - pas de « à {A} » ni « de {A} » (« à les voisins » serait faux) ;
// - pas de possessif pluriel ambigu (« leur bureau » / « leurs bureaux ») ;
// - pas d'accord qui dépend du sexe de « je » ou de « nous » ;
// - ne jamais réordonner : ajouter les phrases et les sujets à la fin.

final List<DictSubject> _voisins = subjects4('le voisin', 'la voisine', 'les voisins', 'les voisines');
final List<DictSubject> _cousins = subjects4('mon cousin', 'ma cousine', 'mes cousins', 'mes cousines');
final List<DictSubject> _famille = subjects4('mon frère', 'ma sœur', 'mes frères', 'mes sœurs');
final List<DictSubject> _oncles = subjects4('mon oncle', 'ma tante', 'mes oncles', 'mes tantes');
final List<DictSubject> _cuisiniers = subjects4('le cuisinier', 'la cuisinière', 'les cuisiniers', 'les cuisinières');
final List<DictSubject> _nosVoisins = subjects4('notre voisin', 'notre voisine', 'nos voisins', 'nos voisines');
final List<DictSubject> _directeurs = subjects4('le directeur', 'la directrice', 'les directeurs', 'les directrices');
final List<DictSubject> _avocats = subjects4('notre avocat', 'notre avocate', 'nos avocats', 'nos avocates');
final List<DictSubject> _musiciens = subjects4('le musicien', 'la musicienne', 'les musiciens', 'les musiciennes');
final List<DictSubject> _clients = subjects4('notre client', 'notre cliente', 'nos clients', 'nos clientes');
final List<DictSubject> _techniciens =
    subjects4('le technicien', 'la technicienne', 'les techniciens', 'les techniciennes');
final List<DictSubject> _vendeurs = subjects4('notre vendeur', 'notre vendeuse', 'nos vendeurs', 'nos vendeuses');
final List<DictSubject> _navigateurs =
    subjects4('le navigateur', 'la navigatrice', 'les navigateurs', 'les navigatrices');
final List<DictSubject> _pecheurs = subjects4('le pêcheur', 'la pêcheuse', 'les pêcheurs', 'les pêcheuses');
final List<DictSubject> _cousinsNotre = subjects4('notre cousin', 'notre cousine', 'nos cousins', 'nos cousines');
final List<DictSubject> _conseillers =
    subjects4('votre conseiller', 'votre conseillère', 'vos conseillers', 'vos conseillères');
final List<DictSubject> _vosDirecteurs = subjects4('votre directeur', 'votre directrice', 'vos directeurs', 'vos directrices');
final List<DictSubject> _documents = [
  ...subjects4('le rapport', 'la note', 'les rapports', 'les notes'),
  ...subjects4('le contrat', 'la facture', 'les contrats', 'les factures'),
];

final List<DictationTemplate> dictationTemplates = [
  // ——— Niveau 1 : Fondations ———
  DictationTemplate(
    id: 'colis',
    level: 1,
    title: 'Le colis tant attendu',
    roles: {'A': [..._voisins, ..._cousins]},
    slots: [
      [
        "Depuis ce matin, {A} [attend|attendent@A#m5l2] un colis.",
        "Depuis lundi, {A} [guette|guettent@A#m5l2] le passage du facteur.",
      ],
      [
        "[Il|Elle|Ils|Elles@A] [a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[commandé#m7l1:a ou ont + participe passé : commandé (remplacez par « vendu »).] des livres et une lampe pour le salon.",
        "[Il|Elle|Ils|Elles@A] [espère|espère|espèrent|espèrent@A#m5l2] recevoir enfin les chaises "
            "[commandées#m4l2:Accord avec « les chaises » : féminin pluriel.] le mois dernier.",
      ],
      [
        "Vers midi, le livreur sonne enfin à la porte.",
        "[À#m9l4:Les majuscules gardent leur accent : À midi.] midi, une camionnette blanche s'arrête devant l'immeuble.",
      ],
      [
        "[Il|Elle|Ils|Elles@A] [descend|descend|descendent|descendent@A#m5l2] l'escalier et "
            "[signe|signe|signent|signent@A#m5l2] le bon de livraison.",
        "[Il|Elle|Ils|Elles@A] [est|est|sont|sont@A#m5l2] [ravi|ravie|ravis|ravies@A#m4l2] de découvrir enfin le contenu du carton.",
      ],
    ],
  ),
  DictationTemplate(
    id: 'randonnee',
    level: 1,
    title: 'La randonnée',
    roles: {'A': [..._famille, ..._oncles]},
    slots: [
      [
        "[Chaque#m5l2:chaque + nom au singulier.] dimanche, {A} [part|partent@A#m5l2] marcher dans la forêt.",
        "Le [samedi#m9l2:Jours de la semaine : minuscule.], {A} [aime|aiment@A#m5l2] marcher le long de la rivière.",
      ],
      [
        "[Il|Elle|Ils|Elles@A] [emporte|emporte|emportent|emportent@A#m5l2] une gourde, des fruits et une carte.",
        "[Il|Elle|Ils|Elles@A] [prend|prend|prennent|prennent@A#m5l2] toujours un sac léger et des chaussures solides.",
      ],
      [
        "Le sentier monte entre les rochers, puis il [longe#m5l1:Le sujet est « il » (le sentier) : longe.] un petit lac.",
        "Les chemins sont [étroits#m4l2:Accord avec « les chemins » : masculin pluriel.] et les pentes, "
            "[raides#m4l2:Accord avec « les pentes » : féminin pluriel.].",
      ],
      [
        "Le soir, [il|elle|ils|elles@A] [rentre|rentre|rentrent|rentrent@A#m5l2] "
            "[fatigué|fatiguée|fatigués|fatiguées@A#m4l2] mais [heureux|heureuse|heureux|heureuses@A#m4l2].",
        "[Il|Elle|Ils|Elles@A] [est|est|sont|sont@A#m5l2] [rentré|rentrée|rentrés|rentrées@A#m7l2] avant la nuit, "
            "les jambes un peu lourdes.",
      ],
    ],
  ),
  DictationTemplate(
    id: 'repas',
    level: 1,
    title: 'Le repas de fête',
    roles: {'A': [..._cuisiniers, ..._nosVoisins]},
    slots: [
      [
        "Pour la fête du village, {A} [prépare|préparent@A#m5l2] un grand repas.",
        "Ce soir, {A} [reçoit|reçoivent@A#m5l2:Le sujet désigne « {S} » ({n}) : « {w} » (il reçoit, ils reçoivent).] "
            "une trentaine d'invités.",
      ],
      [
        "Sur la table, on voit des tartes aux pommes et des [gâteaux#m4l1:Les noms en -eau prennent un x au pluriel.] au chocolat.",
        "Dans la cuisine, les casseroles et les plats "
            "[s'entassent#m5l1:Deux sujets (les casseroles et les plats) : verbe au pluriel.] sur le comptoir.",
      ],
      [
        "[Il|Elle|Ils|Elles@A] [goûte|goûte|goûtent|goûtent@A#m5l2] chaque sauce avec attention.",
        "[Il|Elle|Ils|Elles@A] [a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[choisi#m7l1:a ou ont + participe passé : choisi.] des légumes frais au marché.",
      ],
      [
        "À la fin du repas, tout le monde [applaudit#m5l2:« tout le monde » est singulier : applaudit.] le travail "
            "[accompli#m4l2:Accord avec « le travail » : masculin singulier.].",
        "Les invités, [ravis#m4l2:Accord avec « les invités » : masculin pluriel.], "
            "[félicitent#m5l1:Le sujet « les invités » est séparé du verbe : félicitent.] {A} pour ce festin.",
      ],
    ],
  ),

  // ——— Niveau 2 : Intermédiaire ———
  DictationTemplate(
    id: 'vacances',
    level: 2,
    title: 'Le départ en vacances',
    roles: {'A': [..._voisins, ..._cousins]},
    slots: [
      [
        "L'été dernier, {A} [est|sont@A#m5l2] [parti|partie|partis|parties@A#m7l2] en Bretagne.",
        "Au début du mois [d'août#m1l1:Accent circonflexe sur le u : août.], {A} [est|sont@A#m5l2] "
            "[allé|allée|allés|allées@A#m7l2] au bord de la mer.",
      ],
      [
        "[Chaque#m5l2:chaque + nom au singulier.] matin, [il|elle|ils|elles@A] se "
            "[baignait|baignait|baignaient|baignaient@A#m6l2] dans une eau un peu [fraîche#m1l1:frais → fraîche (« fraiche » admis).].",
        "Tous les jours, [il|elle|ils|elles@A] [marchait|marchait|marchaient|marchaient@A#m6l2] longtemps sur la plage.",
      ],
      [
        "Le soir, les pêcheurs [rentraient#m5l1:Le sujet est « les pêcheurs » : rentraient.] au port et "
            "[vendaient#m5l1:Même sujet, « les pêcheurs » : vendaient.] des sardines encore "
            "[fraîches#m4l2:Accord avec « sardines » : féminin pluriel.].",
        "Les soirées [étaient#m5l1:Le sujet est « les soirées » : étaient.] "
            "[douces#m4l2:Accord avec « les soirées » : féminin pluriel.] et le ciel, souvent magnifique.",
      ],
      [
        "L'an prochain, [il|elle|ils|elles@A] [reviendra|reviendra|reviendront|reviendront@A#m6l3] sans hésiter.",
        "Avant de partir, [il|elle|ils|elles@A] [a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[promis#m7l3:Le COD (« de revenir ») est placé après : promis reste invariable.] de revenir.",
      ],
    ],
  ),
  DictationTemplate(
    id: 'bureau',
    level: 2,
    title: 'Le nouveau bureau',
    roles: {'A': [..._directeurs, ..._avocats]},
    slots: [
      [
        "Lundi dernier, {A} [a|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[emménagé#m7l1:a ou ont + participe passé : emménagé (deux m).] dans des locaux plus spacieux.",
        "Depuis la semaine dernière, {A} [occupe|occupent@A#m5l2] un bureau au dernier étage.",
      ],
      [
        "Les fenêtres [donnent#m5l1:Le sujet est « les fenêtres » : donnent.] sur un jardin "
            "[fleuri#m4l2:Accord avec « jardin » : masculin singulier.].",
        "Les murs, [repeints#m4l2:Accord avec « les murs » : masculin pluriel.] en blanc, "
            "[rendent#m5l1:Le sujet « les murs » est séparé du verbe : rendent.] la pièce lumineuse.",
      ],
      [
        "Autrefois, [il|elle|ils|elles@A] [travaillait|travaillait|travaillaient|travaillaient@A#m6l2] "
            "dans une pièce sombre et bruyante.",
        "Avant, [il|elle|ils|elles@A] [partageait|partageait|partageaient|partageaient@A#m6l2:"
            "Imparfait ; e après g devant a ; le sujet désigne « {S} » ({n}) : « {w} ».] un petit bureau avec trois collègues.",
      ],
      [
        "Désormais, [il|elle|ils|elles@A] [pourra|pourra|pourront|pourront@A#m6l3] recevoir les clients "
            "dans de meilleures conditions.",
        "[Il|Elle|Ils|Elles@A] [semble|semble|semblent|semblent@A#m5l2] déjà plus "
            "[détendu|détendue|détendus|détendues@A#m4l2] et plus [efficace|efficace|efficaces|efficaces@A#m4l2].",
      ],
    ],
  ),
  DictationTemplate(
    id: 'concours',
    level: 2,
    title: 'Le concours de musique',
    roles: {'A': [..._musiciens, ..._cousins]},
    slots: [
      [
        "Pendant des mois, {A} [a|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[répété#m7l1:a ou ont + participe passé : répété.] chaque soir.",
        "Tout l'hiver, {A} [s'entraînait|s'entraînaient@A#m6l2] après le travail.",
      ],
      [
        "Le jour du concours, [il|elle|ils|elles@A] [est|est|sont|sont@A#m5l2] "
            "[arrivé|arrivée|arrivés|arrivées@A#m7l2] très tôt.",
        "Le matin du concours, [il|elle|ils|elles@A] [était|était|étaient|étaient@A#m6l2] "
            "[nerveux|nerveuse|nerveux|nerveuses@A#m4l2] mais [prêt|prête|prêts|prêtes@A#m4l2].",
      ],
      [
        "Le jury, [composé#m4l2:Accord avec « le jury » : masculin singulier.] de cinq professeurs, écoutait sans rien dire.",
        "Dans la salle, on [n'entendait#m10l3:Négation : n' devant une voyelle, même après « on ».] pas un bruit.",
      ],
      [
        "[À#m9l4:Les majuscules gardent leur accent : À la fin.] la fin, [il|elle|ils|elles@A] "
            "[a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[reçu#m1l1:Cédille devant u : reçu.] le premier prix.",
        "Le soir même, [il|elle|ils|elles@A] [a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[fêté#m7l1:a ou ont + participe passé : fêté.] cette victoire avec des amis.",
      ],
    ],
  ),

  // ——— Niveau 3 : Avancé ———
  DictationTemplate(
    id: 'dossier',
    level: 3,
    title: 'Le dossier incomplet',
    roles: {'A': _documents, 'B': _clients},
    slots: [
      [
        "{A^} que vous nous avez [envoyé|envoyée|envoyés|envoyées@A#m7l3:COD « que » (= {S}) placé avant avoir : {gn}.] "
            "hier [contient|contiennent@A#m5l1:Le sujet est « {S} », loin du verbe : « {w} ».] plusieurs erreurs.",
        "{A^} que nous avons [reçu|reçue|reçus|reçues@A#m7l3:COD « que » (= {S}) placé avant avoir : {gn}.] "
            "ce matin [est|sont@A#m5l1:Le sujet est « {S} », loin du verbe : « {w} ».] "
            "[incomplet|incomplète|incomplets|incomplètes@A#m4l2].",
      ],
      [
        "Nous [l'avons|l'avons|les avons|les avons@A] "
            "[relu|relue|relus|relues@A#m7l3:Le COD placé avant reprend {S} : {gn}.] avec soin.",
        "[Il|Elle|Ils|Elles@A] [a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] été "
            "[transmis|transmise|transmis|transmises@A#m7l2:Avec être (a été), accord avec le sujet, qui désigne {S} : {gn}.] "
            "trop tard au service.",
      ],
      [
        "Il faut que {B} [vérifie|vérifient@B#m6l4:Il faut que + subjonctif ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "les montants avant [vendredi#m9l2:Jours de la semaine : minuscule.].",
        "Bien que {B} [soit|soient@B#m6l4:Bien que + subjonctif ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[pressé|pressée|pressés|pressées@B#m4l2], nous attendons une réponse précise.",
      ],
      [
        "Les corrections que nous avons [demandées#m7l3:COD « que » (= les corrections) placé avant avoir : féminin pluriel.] "
            "devront être [faites#m7l2:Avec être : accord avec « les corrections ».] rapidement.",
        "Les chiffres que vous avez [cités#m7l3:COD « que » (= les chiffres) placé avant avoir : masculin pluriel.] ne "
            "[correspondent#m5l1:Le sujet est « les chiffres » : correspondent.] pas aux "
            "[nôtres#m1l1:Le pronom « les nôtres » prend un accent circonflexe.].",
      ],
    ],
  ),
  DictationTemplate(
    id: 'reunion-annulee',
    level: 3,
    title: 'La réunion reportée',
    roles: {'A': [..._directeurs, ..._clients]},
    slots: [
      [
        "{A^} [s'est|s'est|se sont|se sont@A] [excusé|excusée|excusés|excusées@A#m7l3:"
            "Verbe pronominal (s'excuser) : accord avec le sujet, {S} ({gn}).] de ne pas pouvoir venir.",
        "{A^}, que nous avions [invité|invitée|invités|invitées@A#m7l3:COD « que » (= {S}) placé avant avoir : {gn}.] "
            "à la réunion, [a|ont@A#m5l1:Le sujet « {S} » est loin du verbe : « {w} ».] finalement "
            "[annulé#m7l1:a ou ont + participe passé : annulé.] le rendez-vous.",
      ],
      [
        "Nous l'avons [appris#m7l3:« l' » reprend toute l'information (= cela) : participe invariable.] ce matin par un courriel.",
        "Personne n'avait [prévu#m7l1:avait + participe passé : prévu.] un tel changement.",
      ],
      [
        "Quoique la date [soit#m6l4:Quoique + subjonctif : soit.] déjà [fixée#m4l2:Accord avec « la date » : féminin singulier.], "
            "il faudra en choisir une autre.",
        "Il est indispensable que [chacun#m5l2:chacun est toujours singulier.] "
            "[puisse#m6l4:Il est indispensable que + subjonctif : puisse.] donner son avis.",
      ],
      [
        "Dès [qu'il|qu'elle|qu'ils|qu'elles@A] [sera|sera|seront|seront@A#m6l3] "
            "[disponible|disponible|disponibles|disponibles@A#m4l2], nous [fixerons#m6l3:Futur : nous fixerons.] une nouvelle date.",
        "Les nouvelles propositions [seront#m6l3:Futur ; le sujet est « les nouvelles propositions » : seront.] "
            "[envoyées#m7l2:Avec être : accord avec « les propositions ».] dès demain.",
      ],
    ],
  ),
  DictationTemplate(
    id: 'equipe',
    level: 3,
    title: 'Une belle année',
    roles: {'A': [..._techniciens, ..._vendeurs]},
    slots: [
      [
        "Cette année, {A} [a|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[dépassé#m7l1:a ou ont + participe passé : dépassé.] tous les objectifs "
            "[fixés#m4l2:Accord avec « les objectifs » : masculin pluriel.].",
        "Malgré les difficultés, {A} [a|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[atteint#m7l1:a ou ont + participe passé : atteint.] les résultats "
            "[espérés#m4l2:Accord avec « les résultats » : masculin pluriel.].",
      ],
      [
        "Les efforts [qu'il|qu'elle|qu'ils|qu'elles@A] [a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[fournis#m7l3:COD « que » (= les efforts) placé avant avoir : masculin pluriel.] "
            "[méritent#m5l1:Le sujet est « les efforts » : méritent.] d'être [salués#m7l2:Accord avec « les efforts ».].",
        "Les primes [qu'il|qu'elle|qu'ils|qu'elles@A] [a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[reçues#m7l3:COD « que » (= les primes) placé avant avoir : féminin pluriel.] sont bien "
            "[méritées#m4l2:Accord avec « les primes » : féminin pluriel.].",
      ],
      [
        "La direction [s'est#m3l1:s'est = se + être (verbe pronominal) ; c'est = cela est.] "
            "[montrée#m7l3:se montrer : accord avec le sujet « la direction » (féminin singulier).] très "
            "[satisfaite#m4l2:Accord avec « la direction ».].",
        "Les clients se sont [déclarés#m7l3:se déclarer : accord avec le sujet « les clients ».] "
            "[satisfaits#m4l2:Accord avec « les clients ».] du service.",
      ],
      [
        "Il faut que {A} [continue|continuent@A#m6l4:Il faut que + subjonctif ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "sur cette voie.",
        "Pourvu [qu'il|qu'elle|qu'ils|qu'elles@A] [garde|garde|gardent|gardent@A#m6l4:"
            "Pourvu que + subjonctif ; le sujet désigne « {S} » ({n}) : « {w} ».] le même enthousiasme l'an prochain !",
      ],
    ],
  ),

  // ——— Niveau 4 : Expert ———
  DictationTemplate(
    id: 'tempete',
    level: 4,
    title: 'La tempête',
    roles: {'A': [..._navigateurs, ..._pecheurs]},
    slots: [
      [
        "Ce [jour-là#m9l3:Trait d'union devant -là.], {A} [quitta|quittèrent@A#m6l5] le port à l'aube.",
        "Au petit matin, {A} [hissa|hissèrent@A#m6l5] les voiles malgré le ciel menaçant.",
      ],
      [
        "Vers midi, le vent se [leva#m6l5:Passé simple d'un verbe en -er : il leva, sans t.] et les vagues "
            "[devinrent#m6l5:Passé simple de devenir : elles devinrent.] énormes.",
        "Bientôt, des nuages noirs [envahirent#m6l5:Passé simple ; le sujet est « des nuages noirs » : envahirent.] "
            "le ciel et la pluie se [mit#m6l5:Passé simple de mettre : elle se mit.] à tomber.",
      ],
      [
        "[Il|Elle|Ils|Elles@A] [lutta|lutta|luttèrent|luttèrent@A#m6l5] pendant des heures contre les rafales.",
        "[Trempé|Trempée|Trempés|Trempées@A#m4l2:Accord avec le sujet, qui désigne {S} : {gn}.] jusqu'aux os, "
            "[il|elle|ils|elles@A] [tint|tint|tinrent|tinrent@A#m6l5:Passé simple de tenir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "bon jusqu'au soir.",
      ],
      [
        "Quand [il|elle|ils|elles@A] [revint|revint|revinrent|revinrent@A#m6l5] enfin au port, la foule "
            "[l'acclama|l'acclama|les acclama|les acclama@A] longuement.",
        "Les habitants, qui [l'avaient|l'avaient|les avaient|les avaient@A] "
            "[cru|crue|crus|crues@A#m7l3:COD placé avant avoir (il reprend {S}) : {gn}.] "
            "[perdu|perdue|perdus|perdues@A#m4l2], [l'accueillirent|l'accueillirent|les accueillirent|les accueillirent@A] avec émotion.",
      ],
    ],
  ),
  DictationTemplate(
    id: 'maison',
    level: 4,
    title: 'La maison de famille',
    roles: {'A': [..._oncles, ..._cousinsNotre]},
    slots: [
      [
        "La maison que {A} nous [a|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[laissée#m7l3:COD « que » (= la maison) placé avant avoir : féminin singulier.] se dresse au bout d'un chemin "
            "[bordé#m4l2:Accord avec « chemin » : masculin singulier.] de tilleuls.",
        "Les terres que {A} nous [a|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[léguées#m7l3:COD « que » (= les terres) placé avant avoir : féminin pluriel.] s'étendent jusqu'à la rivière.",
      ],
      [
        "Les volets, [délavés#m4l2:Accord avec « les volets » : masculin pluriel.] par les pluies, "
            "[laissaient#m5l1:Le sujet est « les volets » : laissaient.] passer une lumière grise.",
        "Les pièces, [restées#m7l2:Accord avec « les pièces » : féminin pluriel.] "
            "[fermées#m4l2:Accord avec « les pièces ».] pendant des années, "
            "[sentaient#m5l1:Le sujet est « les pièces » : sentaient.] la poussière et le bois ciré.",
      ],
      [
        "Dans le salon, des fauteuils [bleu-vert#m4l2:Couleur composée : invariable, avec un trait d'union.] "
            "[faisaient#m5l1:Le sujet est « des fauteuils » : faisaient.] face à la cheminée.",
        "Sur les murs, des tapisseries [orange#m4l2:orange (nom d'un fruit) reste invariable comme couleur.] "
            "[s'effilochaient#m5l1:Le sujet est « des tapisseries » : s'effilochaient.] doucement.",
      ],
      [
        "[Il|Elle|Ils|Elles@A] y [avait|avait|avaient|avaient@A#m6l2] [vécu#m7l1:avait + participe passé : vécu.] "
            "plus de quarante ans, et chaque objet [semblait#m5l2:chaque + singulier : semblait.] encore "
            "[l'attendre|l'attendre|les attendre|les attendre@A].",
        "Les souvenirs [qu'il|qu'elle|qu'ils|qu'elles@A] nous [a|a|ont|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[racontés#m7l3:COD « que » (= les souvenirs) placé avant avoir : masculin pluriel.] "
            "[revenaient#m5l1:Le sujet est « les souvenirs » : revenaient.] à chaque pas.",
      ],
    ],
  ),
  DictationTemplate(
    id: 'courrier',
    level: 4,
    title: 'Le courrier officiel',
    roles: {'A': [..._conseillers, ..._vosDirecteurs]},
    slots: [
      [
        "Nous avons bien reçu la lettre que {A} nous [a|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[adressée#m7l3:COD « que » (= la lettre) placé avant avoir : féminin singulier.] le mois dernier.",
        "Les documents que {A} nous [a|ont@A#m5l2:Verbe avoir ; le sujet désigne « {S} » ({n}) : « {w} ».] "
            "[fait#m7l3:fait suivi d'un infinitif reste invariable (fait parvenir).] parvenir "
            "[étaient#m5l1:Le sujet est « les documents » : étaient.] "
            "[incomplets#m4l2:Accord avec « les documents » : masculin pluriel.].",
      ],
      [
        "[Quelles#m3l2:Quelles que (en deux mots), accordé avec « les raisons ».] que "
            "[soient#m6l4:quel que + subjonctif : soient.] les raisons de ce retard, nous ne pouvons l'accepter.",
        "[Quoi#m10l1:Quoi que (deux mots) = quelle que soit la chose que.] [qu'en#m3l2:qu'en = que + en ; quand = lorsque.] "
            "[disent#m6l4:Subjonctif après « quoi que » : disent.] vos services, les délais n'ont pas été "
            "[respectés#m7l2:Avec être (ont été) : accord avec « les délais ».].",
      ],
      [
        "Nous vous [saurions#m6l3:Conditionnel de politesse : nous vous saurions gré.] gré de bien vouloir nous transmettre "
            "les pièces [manquantes#m4l2:Accord avec « les pièces » : féminin pluriel.] dans les plus "
            "[brefs#m4l2:Accord avec « délais » : masculin pluriel.] délais.",
        "Nous vous prions de bien vouloir régulariser cette situation au plus "
            "[tôt#m10l1:au plus tôt (accent circonflexe) ; plutôt = de préférence.].",
      ],
      [
        "Dans l'attente de votre réponse, nous vous prions d'agréer nos salutations "
            "[distinguées#m4l2:Accord avec « salutations » : féminin pluriel.].",
        "Nous restons à votre disposition pour [toute#m3l2:toute s'accorde avec « information ».] information "
            "[complémentaire#m4l2:Accord avec « information » : féminin singulier.].",
      ],
    ],
  ),
];

/// Nombre total de variantes générées.
int get generatedDictationCount => dictationTemplates.fold<int>(0, (a, t) => a + t.variantCount);

DictationTemplate? templateById(String id) {
  for (final t in dictationTemplates) {
    if (t.id == id) return t;
  }
  return null;
}

List<DictationTemplate> templatesOfLevel(int level) => [for (final t in dictationTemplates) if (t.level == level) t];
