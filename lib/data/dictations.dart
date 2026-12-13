import '../models/dictation.dart';
import '../models/dictation_template.dart';
import 'dictation_templates.dart';

// Dictées du mode oral, du niveau 1 (Fondations) au niveau 4 (Expert).
//
// Règle de rédaction : chaque accord doit s'entendre ou se déduire de la
// phrase (sujet exprimé, déterminant audible, liaison). On évite les
// formulations où deux graphies sont possibles à l'oreille (« leur chien » /
// « leurs chiens »), les nombres en chiffres, les noms propres d'orthographe
// incertaine et les accords qui dépendent du sexe de la personne qui dit « je ».
//
// Ne jamais changer l'identifiant d'une dictée : il sert de clé à la progression.

typedef _N = DictationNote;

/// Les dix premières dictées longues. Leur ordre sert aussi à la banque
/// d'entraînement (bank.dart) : ne pas réordonner.
const List<Dictation> classicDictations = [
  Dictation(
    id: 'voisins',
    level: 3,
    title: 'Les voisins en retard',
    text: 'Hier soir, les voisins que nous avions invités sont arrivés en retard. Ils s\'étaient trompés de rue et avaient dû faire demi-tour. '
        'Nous les avons accueillis avec plaisir, et la soirée s\'est prolongée jusqu\'à minuit.',
    summary: 'invités (COD « que » placé avant) ; sont arrivés ; s\'étaient trompés ; dû (accent circonflexe) ; demi-tour ; '
        'les avons accueillis (COD « les » placé avant) ; s\'est prolongée ; jusqu\'à.',
    notes: {
      'invités': _N('m7l3', 'COD « que » (= les voisins) placé avant « avions » : accord au masculin pluriel.'),
      'arrivés': _N('m7l2', 'Avec être, le participe s\'accorde avec le sujet (les voisins).'),
      'trompés': _N('m7l3', 'Verbe pronominal (se tromper) : accord avec le sujet « ils ».'),
      'dû': _N('m8l3', 'dû (participe de devoir) garde son accent circonflexe : du = de le.'),
      'demi-tour': _N('m4l3', 'demi placé devant le nom : invariable, avec un trait d\'union.'),
      'accueillis': _N('m7l3', 'COD « les » (= les voisins) placé avant : accord. Et « cueil » s\'écrit ueil après c.'),
      'prolongée': _N('m7l3', 'se prolonger : accord avec le sujet « la soirée ».'),
      'jusqu\'à': _N('m2l1', 'à préposition (on ne peut pas dire « avait ») : accent grave.'),
    },
  ),
  Dictation(
    id: 'lettre',
    level: 3,
    title: 'La lettre',
    text: 'Quand j\'ai reçu ta lettre, j\'ai tout de suite compris que quelque chose n\'allait pas. '
        'Tu nous avais pourtant promis de nous appeler dès ton arrivée. Ton frère s\'est inquiété toute la journée, puis ta sœur l\'a rassuré.',
    summary: 'Quand (moment) ; reçu (cédille) ; tout de suite ; quelque chose ; promis (COD « de nous appeler » placé après : invariable) ; '
        'dès (accent grave) ; l\'a rassuré (COD « l\' » = ton frère, placé avant).',
    notes: {
      'Quand': _N('m3l2', 'Quand = lorsque (moment) ; quant à = en ce qui concerne.'),
      'reçu': _N('m1l1', 'Cédille devant u pour garder le son « s » : reçu.'),
      'promis': _N('m7l3', 'Le COD (« de nous appeler ») est placé après : promis reste invariable.'),
      'appeler': _N('m7l1', 'Après « de », un infinitif : appeler (remplacez par « prendre »).'),
      'dès': _N('m2l3', 'dès (= à partir de) prend un accent grave.'),
      'inquiété': _N('m7l3', 's\'inquiéter : accord avec le sujet « ton frère ».'),
      'toute': _N('m3l2', 'toute la journée : tout s\'accorde avec « journée ».'),
      'sœur': _N('m1l1', 'o et e liés : sœur.'),
      'l\'a': _N('m3l2', 'l\'a = l\'avait (pronom + avoir) ; la = article ; là = lieu.'),
      'rassuré': _N('m7l3', 'COD « l\' » (= ton frère) placé avant : masculin singulier.'),
    },
  ),
  Dictation(
    id: 'automne',
    level: 2,
    title: 'Promenade d\'automne',
    text: 'Les feuilles mortes recouvraient le chemin, et le vent les faisait tourbillonner. '
        'Les promeneurs, emmitouflés dans de gros manteaux, marchaient lentement. Quelques enfants couraient en riant derrière un ballon.',
    summary: 'recouvraient (imparfait, sujet pluriel) ; les faisait tourbillonner ; emmitouflés (deux m, un f ; accord avec « promeneurs ») ; '
        'quelques enfants ; couraient (un seul r à l\'imparfait).',
    notes: {
      'mortes': _N('m4l2', 'Adjectif accordé avec « feuilles » : féminin pluriel.'),
      'recouvraient': _N('m5l1', 'Sujet « les feuilles mortes » : 3e personne du pluriel.'),
      'faisait': _N('m5l1', 'Le sujet est « le vent » (les = pronom COD) : faisait, au singulier.'),
      'tourbillonner': _N('m7l1', 'Après « faisait », un infinitif : tourbillonner.'),
      'emmitouflés': _N('m8l1', 'Deux m, un f ; accord avec « les promeneurs ».'),
      'manteaux': _N('m4l1', 'Les noms en -eau prennent un x au pluriel.'),
      'marchaient': _N('m5l1', 'Le sujet « les promeneurs » est éloigné du verbe : marchaient.'),
      'Quelques': _N('m5l2', 'quelques (= plusieurs) : s au pluriel.'),
      'couraient': _N('m6l6', 'courir : un seul r à l\'imparfait (deux au futur : ils courront).'),
      'riant': _N('m7l4', 'Participe présent (en riant) : invariable.'),
    },
  ),
  Dictation(
    id: 'relire',
    level: 2,
    title: 'Se relire',
    text: 'Il faut que vous preniez le temps de relire chaque phrase avant d\'envoyer un courriel. '
        'Une seule faute peut donner une mauvaise image de votre travail. C\'est pourquoi les professionnels se relisent toujours deux fois.',
    summary: 'Il faut que + subjonctif (preniez) ; chaque + singulier ; d\'envoyer (infinitif après une préposition) ; peut ; c\'est pourquoi ; se relisent.',
    notes: {
      'preniez': _N('m6l4', 'Il faut que + subjonctif : que vous preniez.'),
      'chaque': _N('m5l2', 'chaque + nom au singulier : chaque phrase.'),
      'd\'envoyer': _N('m7l1', 'Après « d\' » (de), un infinitif : envoyer.'),
      'seule': _N('m4l2', 'Accord avec « faute » : seule.'),
      'peut': _N('m3l2', 'peut (pouvoir, il) ; peu = pas beaucoup.'),
      'donner': _N('m7l1', 'Après « peut », un infinitif : donner.'),
      'C\'est': _N('m3l1', 'C\'est = cela est ; s\'est = verbe pronominal.'),
      'relisent': _N('m5l2', 'Sujet « les professionnels » : relisent.'),
    },
  ),
  Dictation(
    id: 'ville',
    level: 2,
    title: 'La ville change',
    text: 'Ces dernières années, la ville a beaucoup changé. On a construit de nouveaux immeubles, et l\'ancienne usine a été transformée en salle de concert. '
        'Certains habitants regrettent pourtant l\'époque où tout le monde se connaissait.',
    summary: 'Ces (démonstratif) ; a changé ; on a construit ; nouveaux immeubles ; a été transformée (accord avec « usine ») ; '
        'où (accent grave : relatif de temps) ; tout le monde + singulier.',
    notes: {
      'Ces': _N('m3l1', 'Ces (démonstratif : ces années-là) ; ses = les siennes.'),
      'dernières': _N('m4l2', 'Accord avec « années » : féminin pluriel.'),
      'changé': _N('m7l1', 'a + participe passé : changé (remplacez par « vendu »).'),
      'construit': _N('m6l2', 'Participe passé de construire : construit (une maison construite).'),
      'nouveaux': _N('m4l2', 'nouveau → nouveaux au pluriel.'),
      'transformée': _N('m7l2', 'Avec être (a été) : accord avec le sujet « l\'ancienne usine ».'),
      'Certains': _N('m5l2', 'certains habitants : pluriel (on entend la liaison).'),
      'regrettent': _N('m5l2', 'Sujet « certains habitants » : regrettent.'),
      'où': _N('m2l2', 'où (lieu ou temps) prend un accent grave ; ou = ou bien.'),
      'connaissait': _N('m5l1', '« tout le monde » est singulier : se connaissait.'),
    },
  ),
  Dictation(
    id: 'resultats',
    level: 3,
    title: 'Résultats du trimestre',
    text: 'Les résultats que nous avons obtenus ce trimestre sont encourageants. Nos ventes ont nettement augmenté, et les nouveaux clients se sont montrés satisfaits. '
        'Nous vous remercions de la confiance que vous nous avez accordée.',
    summary: 'obtenus (COD « que » = les résultats, placé avant) ; encourageants ; ont augmenté ; se sont montrés satisfaits ; '
        'accordée (COD « que » = la confiance, placé avant).',
    notes: {
      'obtenus': _N('m7l3', 'COD « que » (= les résultats) placé avant avoir : accord.'),
      'encourageants': _N('m7l4', 'Adjectif (encourageant) accordé avec « résultats ».'),
      'augmenté': _N('m7l1', 'ont + participe passé : augmenté.'),
      'montrés': _N('m7l3', 'se montrer : accord avec le sujet « les nouveaux clients ».'),
      'satisfaits': _N('m4l2', 'Accord avec « clients » : satisfaits.'),
      'remercions': _N('m6l1', 'remercier : nous remercions.'),
      'accordée': _N('m7l3', 'COD « que » (= la confiance) placé avant : accordée.'),
    },
  ),
  Dictation(
    id: 'reunion',
    level: 3,
    title: 'Réunion annulée',
    text: 'Si les participants avaient su que la réunion serait annulée, ils seraient restés chez eux. Personne ne les avait prévenus. '
        'La prochaine fois, ils consulteront le site avant de partir.',
    summary: 'Si + plus-que-parfait, puis conditionnel passé (seraient restés) ; serait annulée ; les avait prévenus (COD « les » placé avant) ; '
        'consulteront (futur).',
    notes: {
      'avaient': _N('m6l5', 'Si + plus-que-parfait (avaient su) ; jamais de conditionnel après si.'),
      'serait': _N('m6l3', 'Futur vu du passé : conditionnel (serait).'),
      'annulée': _N('m7l2', 'Avec être : accord avec « la réunion ».'),
      'seraient': _N('m6l3', 'Conditionnel passé : seraient restés.'),
      'restés': _N('m7l2', 'Avec être : accord avec le sujet « ils ».'),
      'prévenus': _N('m7l3', 'COD « les » placé avant : accord.'),
      'consulteront': _N('m6l3', 'Futur : consulteront.'),
    },
  ),
  Dictation(
    id: 'confitures',
    level: 2,
    title: 'Les confitures',
    text: 'Ma grand-mère m\'a appris à faire des confitures. Chaque été, nous cueillions les fruits du jardin, puis nous les faisions cuire longtemps. '
        'Ces moments passés ensemble sont restés gravés dans ma mémoire.',
    summary: 'grand-mère ; m\'a appris (COD « à faire » placé après : invariable) ; chaque été ; cueillions (imparfait : nous cueill-ions) ; '
        'les faisions cuire ; passés, restés, gravés (accord avec « moments »).',
    notes: {
      'grand-mère': _N('m4l3', 'Nom composé : grand-mère (grand reste invariable).'),
      'm\'a': _N('m3l2', 'm\'a = m\'avait ; ma = la mienne.'),
      'appris': _N('m7l3', 'Le COD (« à faire ») est placé après : appris invariable.'),
      'cueillions': _N('m6l6', 'Imparfait : nous cueill-ions (ue après c).'),
      'faisions': _N('m6l2', 'Imparfait : nous faisions.'),
      'Ces': _N('m3l1', 'Ces moments (ceux-là) ; ses = les siens.'),
      'passés': _N('m7l2', 'Participe employé seul : accord avec « moments ».'),
      'restés': _N('m7l2', 'Avec être : accord avec « ces moments ».'),
      'gravés': _N('m4l2', 'Accord avec « ces moments ».'),
    },
  ),
  Dictation(
    id: 'contrat',
    level: 2,
    title: 'Le contrat',
    text: 'Avant de signer le contrat, lisez attentivement toutes les conditions. Si certains points vous paraissent flous, '
        'n\'hésitez pas à nous poser vos questions. Nous y répondrons dans les plus brefs délais.',
    summary: 'attentivement ; toutes les conditions ; paraissent (accent circonflexe seulement devant t) ; flous (accord avec « points ») ; '
        'n\'hésitez pas ; y répondrons ; brefs délais.',
    notes: {
      'signer': _N('m7l1', 'Après « de », un infinitif : signer.'),
      'attentivement': _N('m8l2', 'attentif → attentive → attentivement.'),
      'toutes': _N('m3l2', 'toutes les conditions : accord avec le nom.'),
      'paraissent': _N('m6l6', 'paraître : accent circonflexe seulement devant t (il paraît, ils paraissent).'),
      'flous': _N('m4l2', 'Accord avec « points » : flous.'),
      'n\'hésitez': _N('m10l3', 'Négation complète : n\' … pas.'),
      'poser': _N('m7l1', 'Après « à », un infinitif : poser.'),
      'répondrons': _N('m6l3', 'Futur : nous répondrons.'),
      'brefs': _N('m4l2', 'Accord avec « délais » : brefs.'),
    },
  ),
  Dictation(
    id: 'course',
    level: 3,
    title: 'La course',
    text: 'Quelle que soit la météo, la course aura lieu dimanche. Les coureurs devront se présenter en début de matinée, '
        'munis d\'une pièce d\'identité. Ceux qui arriveront en retard ne pourront pas prendre le départ.',
    summary: 'Quelle que (en deux mots, accordé avec « météo ») ; aura lieu ; munis (accord avec « coureurs ») ; ceux qui ; arriveront, pourront (futur).',
    notes: {
      'Quelle': _N('m3l2', 'Quelle que (en deux mots) + être au subjonctif : accord avec « la météo ».'),
      'dimanche': _N('m9l2', 'Jours de la semaine : minuscule.'),
      'présenter': _N('m7l1', 'Après « devront se », un infinitif : présenter.'),
      'munis': _N('m4l2', 'Accord avec « les coureurs » : munis.'),
      'arriveront': _N('m6l3', 'Futur : ils arriveront.'),
      'pourront': _N('m6l3', 'pouvoir : deux r au futur.'),
    },
  ),
];

/// Dictées écrites pour le mode oral.
const List<Dictation> _moreDictations = [
  // ——— Niveau 1 : Fondations ———
  Dictation(
    id: 'marche',
    level: 1,
    title: 'Le marché',
    text: 'Le samedi matin, ma mère va au marché avec mon petit frère. Elle achète des légumes frais et des fruits bien mûrs. '
        'Mon frère porte le panier et il compte les pièces. À midi, nous préparons une grande soupe.',
    notes: {
      'samedi': _N('m9l2', 'Jours de la semaine : minuscule.'),
      'achète': _N('m6l6', 'acheter : accent grave devant une syllabe muette (j\'achète, nous achetons).'),
      'frais': _N('m4l2', 'frais garde son s au singulier comme au pluriel.'),
      'et': _N('m2l1', 'et = et puis ; est = était.'),
      'mûrs': _N('m8l3', 'mûr (fruit) garde son accent circonflexe ; un mur est une paroi.'),
      'compte': _N('m3l4', 'compter (les nombres) ; un conte est une histoire.'),
      'À': _N('m9l4', 'Les majuscules gardent leur accent : À midi.'),
      'préparons': _N('m6l1', 'Présent : nous préparons.'),
    },
  ),
  Dictation(
    id: 'rentree',
    level: 1,
    title: 'La rentrée',
    text: 'C\'est la rentrée. Les élèves ont un nouveau cartable et des cahiers neufs. Ils sont un peu inquiets, mais leur maîtresse est très gentille. '
        'Elle a écrit son nom au tableau et elle sourit.',
    notes: {
      'C\'est': _N('m3l1', 'C\'est = cela est.'),
      'élèves': _N('m1l1', 'é puis è : élève.'),
      'ont': _N('m2l2', 'ont = avaient ; on = il.'),
      'neufs': _N('m4l2', 'Accord avec « cahiers » : neufs.'),
      'sont': _N('m2l2', 'sont = étaient ; son = le sien.'),
      'inquiets': _N('m4l2', 'Accord avec « ils » : inquiets.'),
      'leur': _N('m3l2', 'leur maîtresse : une seule maîtresse (leurs devant un nom au pluriel).'),
      'maîtresse': _N('m1l1', 'Accent circonflexe sur le i (« maitresse » admis depuis 1990).'),
      'est': _N('m2l1', 'est = était ; et = et puis.'),
      'gentille': _N('m4l2', 'gentil → gentille au féminin.'),
      'a': _N('m2l1', 'a = avait ; à = préposition.'),
      'son': _N('m2l2', 'son nom (le sien) ; sont = étaient.'),
      'sourit': _N('m6l1', 'sourire : il sourit, avec un t.'),
    },
  ),
  Dictation(
    id: 'chat',
    level: 1,
    title: 'Le chat de la voisine',
    text: 'Le chat de la voisine grimpe souvent sur notre balcon. Il a des yeux verts et des moustaches très longues. '
        'Quand il a faim, il miaule devant la porte. Ma sœur lui apporte alors un bol d\'eau fraîche.',
    notes: {
      'grimpe': _N('m5l1', 'Le sujet est « le chat » (pas « la voisine ») : grimpe.'),
      'yeux': _N('m4l1', 'un œil, des yeux.'),
      'verts': _N('m4l2', 'Accord avec « yeux » : verts.'),
      'longues': _N('m4l2', 'Accord avec « moustaches » : longues.'),
      'Quand': _N('m3l2', 'Quand = lorsque.'),
      'a': _N('m2l1', 'a = avait.'),
      'sœur': _N('m1l1', 'o et e liés : sœur.'),
      'apporte': _N('m8l1', 'Deux p : apporter.'),
      'fraîche': _N('m1l1', 'frais → fraîche (« fraiche » admis depuis 1990).'),
    },
  ),
  Dictation(
    id: 'piscine',
    level: 1,
    title: 'À la piscine',
    text: 'Tous les mercredis, mes deux cousins vont à la piscine. Ils nagent pendant une heure, puis ils jouent dans l\'eau. '
        'Un surveillant observe les nageurs. Après la séance, ils rentrent chez eux à pied.',
    notes: {
      'Tous': _N('m3l2', 'Tous les mercredis : tout s\'accorde avec le nom.'),
      'mercredis': _N('m9l2', 'Jours : minuscule ; s au pluriel.'),
      'à': _N('m2l1', 'à (préposition) : on ne peut pas dire « avait ».'),
      'nagent': _N('m5l2', 'Sujet « ils » (les cousins) : -ent.'),
      'jouent': _N('m5l2', 'Sujet « ils » : jouent.'),
      'surveillant': _N('m8l1', 'surveiller : deux l après ei.'),
      'nageurs': _N('m4l1', 'Pluriel : nageurs.'),
      'rentrent': _N('m5l2', 'Sujet « ils » : rentrent.'),
      'pied': _N('m1l2', 'pied : d muet (piéton).'),
    },
  ),
  Dictation(
    id: 'mer',
    level: 1,
    title: 'Des nouvelles de la mer',
    text: 'Pendant les vacances, Paul écrit à sa grand-mère. Il lui raconte ses journées à la mer : il fait beau et l\'eau est chaude. '
        'Hier, il a ramassé des coquillages sur la plage. Il pense souvent à elle et lui envoie un dessin.',
    notes: {
      'écrit': _N('m6l1', 'écrire : il écrit.'),
      'grand-mère': _N('m4l3', 'Nom composé : grand-mère.'),
      'ses': _N('m3l1', 'ses journées (les siennes) ; ces = celles-là.'),
      'et': _N('m2l1', 'et = et puis.'),
      'est': _N('m2l1', 'est = était.'),
      'a': _N('m2l1', 'a = avait.'),
      'ramassé': _N('m7l1', 'a + participe passé : ramassé (remplacez par « vendu »).'),
      'coquillages': _N('m8l1', 'Deux l : coquillage.'),
      'envoie': _N('m6l6', 'envoyer : y devient i devant un e muet (il envoie).'),
    },
  ),
  Dictation(
    id: 'jardin',
    level: 1,
    title: 'Le jardin',
    text: 'Au printemps, mon grand-père plante des tomates et des salades dans son jardin. Il arrose les légumes chaque soir. '
        'Les oiseaux chantent dans le cerisier. En été, nous cueillons les fruits et nous les mangeons ensemble.',
    notes: {
      'grand-père': _N('m4l3', 'Nom composé : grand-père.'),
      'son': _N('m2l2', 'son jardin (le sien).'),
      'arrose': _N('m8l1', 'Deux r : arroser.'),
      'chaque': _N('m5l2', 'chaque + singulier : chaque soir.'),
      'oiseaux': _N('m4l1', 'oiseau → oiseaux.'),
      'chantent': _N('m5l2', 'Sujet « les oiseaux » : chantent.'),
      'cueillons': _N('m6l6', 'cueillir : nous cueillons (ue après c).'),
      'mangeons': _N('m6l1', 'manger : nous mangeons (e après g).'),
    },
  ),

  // ——— Niveau 2 : Intermédiaire ———
  Dictation(
    id: 'demenagement',
    level: 2,
    title: 'Le déménagement',
    text: 'Le jour du déménagement, toute la famille s\'était levée à l\'aube. Les cartons, empilés dans le salon, attendaient le camion. '
        'Mon père vérifiait que rien n\'était oublié, tandis que ma mère emballait la vaisselle avec soin. '
        'Quand le camion est enfin arrivé, nous avons poussé un soupir de soulagement.',
    notes: {
      'toute': _N('m3l2', 'toute la famille : tout s\'accorde avec le nom.'),
      'levée': _N('m7l3', 'se lever : accord avec le sujet « la famille ».'),
      'empilés': _N('m4l2', 'Accord avec « les cartons ».'),
      'attendaient': _N('m5l1', 'Sujet « les cartons », séparé du verbe : attendaient.'),
      'vérifiait': _N('m6l2', 'Imparfait : il vérifiait.'),
      'oublié': _N('m7l1', 'était + participe passé : oublié (« rien » est masculin singulier).'),
      'emballait': _N('m6l2', 'Imparfait : elle emballait.'),
      'vaisselle': _N('m8l1', 'Deux s, deux l : vaisselle.'),
      'Quand': _N('m3l2', 'Quand = lorsque.'),
      'arrivé': _N('m7l2', 'Avec être : accord avec « le camion ».'),
      'poussé': _N('m7l1', 'avons + participe passé : poussé.'),
    },
  ),
  Dictation(
    id: 'metro',
    level: 2,
    title: 'La panne',
    text: 'Ce matin, le métro est tombé en panne entre deux stations. Les voyageurs ont attendu une vingtaine de minutes dans la chaleur. '
        'Certains s\'impatientaient, d\'autres lisaient tranquillement. Lorsque la rame est repartie, tout le monde a applaudi le conducteur.',
    notes: {
      'Ce': _N('m3l1', 'ce matin (déterminant) ; se devant un verbe.'),
      'tombé': _N('m7l2', 'Avec être : accord avec « le métro ».'),
      'attendu': _N('m6l2', 'Passé composé : ont attendu.'),
      'vingtaine': _N('m4l2', 'vingt → vingtaine.'),
      's\'impatientaient': _N('m5l2', 'Sujet « certains » (pluriel) : -aient.'),
      'lisaient': _N('m5l2', 'Sujet « d\'autres » (pluriel) : lisaient.'),
      'tranquillement': _N('m8l2', 'tranquille → tranquillement.'),
      'repartie': _N('m7l2', 'Avec être : accord avec « la rame ».'),
      'tout': _N('m3l2', 'tout le monde : singulier.'),
      'applaudi': _N('m7l1', 'a + participe passé : applaudi.'),
    },
  ),

  // ——— Niveau 3 : Avancé ———
  Dictation(
    id: 'concert',
    level: 3,
    title: 'Le concert',
    text: 'La salle était comble bien avant l\'heure prévue. Les musiciens, que le public avait longuement applaudis, se sont installés sans un mot. '
        'Dès les premières notes, un silence profond s\'est imposé. À la fin, les spectateurs se sont levés et ont réclamé un dernier morceau.',
    notes: {
      'prévue': _N('m4l2', 'Participe employé comme adjectif : accord avec « l\'heure ».'),
      'applaudis': _N('m7l3', 'COD « que » (= les musiciens) placé avant « avait » : applaudis.'),
      'installés': _N('m7l3', 's\'installer : accord avec le sujet « les musiciens ».'),
      'sans': _N('m3l3', 'sans (préposition) ; s\'en devant un verbe.'),
      'Dès': _N('m2l3', 'Dès (= à partir de) : accent grave.'),
      'premières': _N('m4l2', 'Accord avec « notes ».'),
      's\'est': _N('m3l1', 's\'est : verbe pronominal (il s\'impose) ; c\'est = cela est.'),
      'imposé': _N('m7l3', 's\'imposer : accord avec le sujet « un silence ».'),
      'À': _N('m9l4', 'Les majuscules gardent leur accent : À la fin.'),
      'levés': _N('m7l3', 'se lever : accord avec « les spectateurs ».'),
      'réclamé': _N('m7l1', 'ont + participe passé : réclamé.'),
    },
  ),
  Dictation(
    id: 'rapport',
    level: 3,
    title: 'Le rapport',
    text: 'Il faut que le rapport soit envoyé avant vendredi. Les chiffres que vous nous avez transmis la semaine dernière contiennent quelques erreurs. '
        'La direction vous serait reconnaissante de les vérifier et de nous les renvoyer corrigés. '
        'Quoique le délai soit court, elle sait que vous y parviendrez.',
    notes: {
      'soit': _N('m6l4', 'Il faut que / quoique + subjonctif : soit.'),
      'envoyé': _N('m7l2', 'soit envoyé (forme passive) : accord avec « le rapport ».'),
      'vendredi': _N('m9l2', 'Jours de la semaine : minuscule.'),
      'transmis': _N('m7l3', 'COD « que » placé avant : transmis (déjà terminé par s au masculin).'),
      'contiennent': _N('m5l1', 'Le sujet « les chiffres » est loin du verbe : contiennent.'),
      'quelques': _N('m5l2', 'quelques erreurs : pluriel.'),
      'serait': _N('m6l3', 'Conditionnel de politesse : serait (et non « serai »).'),
      'reconnaissante': _N('m4l2', 'Accord avec « la direction » (féminin).'),
      'vérifier': _N('m7l1', 'Après « de », un infinitif : vérifier.'),
      'renvoyer': _N('m7l1', 'Après « de nous les », un infinitif : renvoyer.'),
      'corrigés': _N('m7l3', 'Accord avec « les » (= les chiffres).'),
      'Quoique': _N('m10l1', 'Quoique (= bien que) en un mot ; quoi que = quelle que soit la chose que.'),
      'parviendrez': _N('m6l3', 'Futur : vous parviendrez.'),
    },
  ),

  // ——— Niveau 4 : Expert ———
  Dictation(
    id: 'orage',
    level: 4,
    title: 'L\'orage',
    text: 'Vers la fin de l\'après-midi, le ciel se couvrit de nuages gris-bleu. Les promeneurs, surpris par les premières gouttes, '
        'se hâtèrent de regagner le village. Quelques minutes plus tard, l\'orage éclata avec une violence inouïe : '
        'des grêlons gros comme des noisettes s\'abattirent sur les toits. Les vieilles gens, qui en avaient pourtant vu d\'autres, '
        'avouèrent n\'avoir jamais rien connu de tel. Le lendemain, les champs offraient un spectacle désolant.',
    notes: {
      'l\'après-midi': _N('m4l3', 'Nom composé : après-midi, avec un trait d\'union.'),
      'couvrit': _N('m6l5', 'Passé simple de couvrir : il couvrit.'),
      'gris-bleu': _N('m4l2', 'Couleur composée : invariable, avec un trait d\'union.'),
      'surpris': _N('m4l2', 'Accord avec « les promeneurs ».'),
      'hâtèrent': _N('m6l5', 'Passé simple (-èrent) ; â comme dans « hâte ».'),
      'regagner': _N('m7l1', 'Après « de », un infinitif : regagner.'),
      'éclata': _N('m6l5', 'Passé simple d\'un verbe en -er : il éclata (sans t).'),
      'inouïe': _N('m1l1', 'Tréma sur le i, et e du féminin : inouïe.'),
      'grêlons': _N('m1l1', 'ê comme dans « grêle ».'),
      's\'abattirent': _N('m6l5', 'Passé simple, sujet pluriel : s\'abattirent.'),
      'vieilles': _N('m4l3', 'Adjectif placé juste devant « gens » : féminin (les vieilles gens).'),
      'vu': _N('m7l3', 'Avec « en », le participe reste invariable : ils en avaient vu.'),
      'avouèrent': _N('m6l5', 'Passé simple : ils avouèrent.'),
      'désolant': _N('m7l4', 'Adjectif verbal : un spectacle désolant.'),
    },
  ),
  Dictation(
    id: 'noel',
    level: 4,
    title: 'Le marché de Noël',
    text: 'Sur la place, quarante chalets avaient été dressés pour les fêtes. On y vendait des écharpes bleu marine, des bougies parfumées '
        'et des sablés à la cannelle. Pour quatre-vingts euros, mon oncle s\'offrit une lampe ancienne ; il la trouva si belle qu\'il en acheta '
        'une seconde le lendemain. Après une demi-heure de flânerie, nous nous sommes réchauffés autour d\'un vin chaud, tout heureux de cette soirée.',
    notes: {
      'quarante': _N('m4l2', 'Nombre écrit en lettres : quarante, invariable.'),
      'dressés': _N('m7l2', 'avaient été + participe : accord avec « chalets ».'),
      'vendait': _N('m5l1', 'Le sujet est « on » : vendait.'),
      'bleu': _N('m4l2', 'Couleur composée (bleu marine) : invariable.'),
      'marine': _N('m4l2', 'Couleur composée (bleu marine) : invariable.'),
      'parfumées': _N('m4l2', 'Accord avec « bougies ».'),
      'cannelle': _N('m8l1', 'Deux n, deux l : cannelle.'),
      'quatre-vingts': _N('m4l2', 'quatre-vingts prend un s quand il termine le nombre.'),
      's\'offrit': _N('m6l5', 'Passé simple d\'offrir : il s\'offrit.'),
      'trouva': _N('m6l5', 'Passé simple : il trouva.'),
      'acheta': _N('m6l5', 'Passé simple : il acheta.'),
      'demi-heure': _N('m4l3', 'demi devant le nom : invariable, avec un trait d\'union.'),
      'flânerie': _N('m1l1', 'â comme dans « flâner ».'),
      'réchauffés': _N('m7l3', 'se réchauffer : accord avec « nous » (masculin pluriel, l\'oncle compris).'),
      'tout': _N('m3l2', 'tout heureux : adverbe (= tout à fait), invariable devant un masculin.'),
    },
  ),
  Dictation(
    id: 'reclamation',
    level: 4,
    title: 'La réclamation',
    text: 'La commande que nous avions passée au début du mois ne nous est parvenue qu\'hier. Les pièces livrées, contrairement à ce que prévoyait '
        'le contrat, ne correspondent pas aux références convenues. Quelles qu\'aient été les difficultés rencontrées par votre service, '
        'un tel retard nous a causé un préjudice certain. Nous vous saurions gré de bien vouloir procéder à l\'échange dans les plus brefs délais.',
    notes: {
      'passée': _N('m7l3', 'COD « que » (= la commande) placé avant : passée.'),
      'parvenue': _N('m7l2', 'Avec être : accord avec « la commande ».'),
      'livrées': _N('m4l2', 'Accord avec « les pièces ».'),
      'contrairement': _N('m8l2', 'contraire → contrairement.'),
      'prévoyait': _N('m6l6', 'prévoir : imparfait prévoyait (y devant une voyelle).'),
      'correspondent': _N('m5l1', 'Sujet « les pièces », très loin du verbe : correspondent.'),
      'convenues': _N('m4l2', 'Accord avec « références ».'),
      'Quelles': _N('m3l2', 'Quelles que (en deux mots), accordé avec « les difficultés ».'),
      'qu\'aient': _N('m6l4', 'Subjonctif passé : qu\'aient été.'),
      'rencontrées': _N('m4l2', 'Accord avec « difficultés ».'),
      'causé': _N('m7l1', 'a + participe passé : causé.'),
      'saurions': _N('m6l3', 'Conditionnel : nous vous saurions gré (formule de politesse).'),
      'procéder': _N('m7l1', 'Après « vouloir », un infinitif : procéder.'),
      'brefs': _N('m4l2', 'Accord avec « délais ».'),
    },
  ),
  Dictation(
    id: 'phare',
    level: 4,
    title: 'Le gardien de phare',
    text: 'Le vieux gardien vécut près de quarante ans dans ce phare battu par les vents. Chaque soir, il gravissait les cent vingt marches '
        'de l\'escalier en colimaçon pour allumer la lanterne. Les marins qu\'il avait vus partir ne revenaient pas tous ; il les nommait parfois, '
        'à voix basse, comme on récite une prière. Lorsqu\'on le pria de quitter son poste, il refusa obstinément : la mer était devenue toute sa vie.',
    notes: {
      'vécut': _N('m6l5', 'Passé simple de vivre : il vécut.'),
      'près': _N('m10l1', 'près de (= presque) ; prêt à (= préparé).'),
      'battu': _N('m4l2', 'Accord avec « phare » (masculin singulier).'),
      'Chaque': _N('m5l2', 'chaque + singulier.'),
      'cent': _N('m4l2', 'cent ne prend pas de s quand il est suivi d\'un autre nombre.'),
      'vingt': _N('m4l2', 'vingt : pas de s (il n\'est pas multiplié).'),
      'colimaçon': _N('m1l1', 'Cédille devant o : colimaçon.'),
      'allumer': _N('m7l1', 'Après « pour », un infinitif : allumer.'),
      'vus': _N('m7l3', 'Les marins font l\'action de partir : le participe s\'accorde avec le COD placé avant (vus).'),
      'revenaient': _N('m5l2', 'Sujet « les marins » : revenaient.'),
      'tous': _N('m3l2', 'tous (pronom, on prononce le s) ; tout devant un singulier.'),
      'nommait': _N('m8l1', 'Deux m : nommer.'),
      'pria': _N('m6l5', 'Passé simple : on le pria.'),
      'refusa': _N('m6l5', 'Passé simple : il refusa.'),
      'obstinément': _N('m8l2', 'obstiné → obstinément.'),
      'devenue': _N('m7l2', 'Avec être : accord avec « la mer ».'),
      'toute': _N('m3l2', 'toute sa vie : accord avec « vie ».'),
    },
  ),
  Dictation(
    id: 'chantier',
    level: 4,
    title: 'Le chantier',
    text: 'Les travaux, qui auraient dû s\'achever fin juin, ont pris plusieurs semaines de retard. Les ouvriers se sont plaints du manque de matériel, '
        'et les livraisons se sont succédé sans la moindre coordination. Quoi qu\'en disent les responsables, il paraît indispensable de revoir '
        'l\'organisation du chantier. Une réunion se tiendra donc jeudi prochain ; toutes les personnes concernées y sont conviées.',
    notes: {
      'auraient': _N('m6l3', 'Conditionnel passé : auraient dû.'),
      'dû': _N('m8l3', 'dû (participe de devoir) : accent circonflexe.'),
      's\'achever': _N('m7l1', 'Après « dû », un infinitif : s\'achever.'),
      'juin': _N('m9l2', 'Mois : minuscule.'),
      'plusieurs': _N('m5l2', 'plusieurs : toujours avec un s.'),
      'plaints': _N('m7l3', 'se plaindre (toujours pronominal) : accord avec le sujet « les ouvriers ».'),
      'succédé': _N('m7l3', 'se succéder : « se » est COI (succéder à quelqu\'un) : participe invariable.'),
      'sans': _N('m3l3', 'sans (préposition) ; s\'en devant un verbe.'),
      'Quoi': _N('m10l1', 'Quoi que (deux mots) = quelle que soit la chose que.'),
      'qu\'en': _N('m3l2', 'qu\'en = que + en ; quand = lorsque.'),
      'disent': _N('m6l4', 'Subjonctif après « quoi que » : qu\'ils disent.'),
      'paraît': _N('m1l1', 'Accent circonflexe devant t : il paraît (« parait » admis depuis 1990).'),
      'tiendra': _N('m6l3', 'Futur de tenir : se tiendra.'),
      'jeudi': _N('m9l2', 'Jours de la semaine : minuscule.'),
      'toutes': _N('m3l2', 'toutes les personnes : accord avec le nom.'),
      'concernées': _N('m4l2', 'Accord avec « personnes ».'),
      'conviées': _N('m7l2', 'Avec être : accord avec « les personnes ».'),
    },
  ),
  Dictation(
    id: 'enfance',
    level: 4,
    title: 'Souvenirs d\'enfance',
    text: 'Les étés que j\'ai passés chez mes grands-parents restent les plus beaux de mon enfance. Nous partions à l\'aube avec des paniers d\'osier, '
        'et nous revenions à midi et demi, les bras chargés de mûres. Ma grand-mère, elle-même ancienne institutrice, nous faisait réciter des fables '
        'pendant qu\'elle préparait des tartes. Ces moments-là, je ne les ai jamais oubliés.',
    notes: {
      'passés': _N('m7l3', 'COD « que » (= les étés) placé avant avoir : passés.'),
      'grands-parents': _N('m4l3', 'Nom composé au pluriel : grands-parents.'),
      'restent': _N('m5l1', 'Sujet « les étés » éloigné du verbe : restent.'),
      'beaux': _N('m4l1', 'beau → beaux.'),
      'partions': _N('m6l2', 'Imparfait : nous partions.'),
      'revenions': _N('m6l2', 'Imparfait : nous revenions.'),
      'demi': _N('m4l3', 'midi et demi : demi placé après le nom s\'accorde en genre (midi est masculin).'),
      'chargés': _N('m4l2', 'Accord avec « les bras ».'),
      'mûres': _N('m8l3', 'mûres (fruits) : accent circonflexe ; des murs = des parois.'),
      'elle-même': _N('m4l3', 'même après un pronom : trait d\'union (elle-même).'),
      'faisait': _N('m5l1', 'Le sujet est « ma grand-mère » : faisait.'),
      'réciter': _N('m7l1', 'Après « faisait », un infinitif : réciter.'),
      'qu\'elle': _N('m3l2', 'qu\'elle = que + elle ; quel(le) devant un nom.'),
      'préparait': _N('m6l2', 'Imparfait : elle préparait.'),
      'Ces': _N('m3l1', 'Ces moments-là (démonstratif).'),
      'moments-là': _N('m9l3', 'Trait d\'union devant -là.'),
      'oubliés': _N('m7l3', 'COD « les » (= ces moments) placé avant : oubliés.'),
    },
  ),
];

/// Toutes les dictées, triées par niveau.
final List<Dictation> allDictations = [
  for (var level = 1; level <= dictationLevels.length; level++)
    for (final d in [...classicDictations, ..._moreDictations])
      if (d.level == level) d,
];

Dictation? dictationById(String id) {
  if (id.startsWith(generatedPrefix)) return generatedDictation(id);
  for (final d in allDictations) {
    if (d.id == id) return d;
  }
  return null;
}

List<Dictation> dictationsOfLevel(int level) => [for (final d in allDictations) if (d.level == level) d];

/// Dictée générée à partir de son identifiant « g:modèle:variante ».
Dictation? generatedDictation(String id) {
  final parts = id.split(':');
  if (parts.length != 3 || '${parts[0]}:' != generatedPrefix) return null;
  final t = templateById(parts[1]);
  final v = int.tryParse(parts[2]);
  if (t == null || v == null || v < 0 || v >= t.variantCount) return null;
  return t.build(v);
}

/// Modèle d'une dictée générée (null pour une dictée rédigée).
DictationTemplate? templateOf(String dictationId) {
  if (!dictationId.startsWith(generatedPrefix)) return null;
  final parts = dictationId.split(':');
  return parts.length == 3 ? templateById(parts[1]) : null;
}
