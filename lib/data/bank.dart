import '../models/exercise.dart';
import '../models/lesson.dart';
import 'helpers.dart';

// Banque d'entraînement : phrases « 0 à 3 fautes » (format examen), dictées, copies et textes longs.
// Elle alimente l'examen blanc, le diagnostic et le défi du jour.
// Les fautes s'écrivent {faute|correction} ; une phrase sans accolades est correcte.

final List<Exercise> bankSpots = [
  spot('Mes amis {son|sont} arrivés {a|à} midi.', 'Mes amis étaient arrivés (sont) ; à midi (préposition).'),
  spot('Les {fleur|fleurs} que j\'ai {acheté|achetées} sont magnifiques.',
      'Pluriel de fleurs ; COD « que » (= les fleurs) placé avant : achetées.'),
  spot('Elle s\'est {lavé|lavée} avant de {sortit|sortir}.', '« se » est COD : lavée ; après « de » : infinitif.'),
  spot('Dès que tu seras prêt, nous partirons.', 'Phrase correcte : « dès que » (= aussitôt que) prend un accent grave.'),
  spot('Il y a {dès|des} années que je ne l\'ai pas vu.', '« des années » : article indéfini pluriel.'),
  spot('Quelle que soit ta décision, je la respecterai.', 'Phrase correcte : « quelle que » en deux mots, « quelle » accordé avec décision.'),
  spot('Les enfants {a|ont} mangé {leur|leurs} gâteaux.', 'Ils avaient (ont) ; leurs + nom pluriel.'),
  spot('Il faut que tu {fais|fasses} attention {a|à} la route.', 'Il faut que + subjonctif ; à + nom.'),
  spot('Nous avons {finit|fini} notre travail hier.', 'Passé composé : participe passé « fini ».'),
  spot('La plupart des {élève|élèves} {a|ont} réussi l\'examen.', 'Pluriel de élèves ; « la plupart des » : verbe pluriel.'),
  spot('Je crois {quelle|qu\'elle} viendra demain.', 'Je crois qu\'il viendra → qu\'elle.'),
  spot('Ils sont très {content|contents} de leur voyage.', 'Accord de l\'adjectif attribut avec « ils ».'),
  spot('Il est tout à fait capable de {réussit|réussir}.', 'Après « de » : infinitif.'),
  spot('{Sa|Ça} {c\'est|s\'est} passé très vite.', 'Cela s\'est passé : « ça » et « s\'est ».'),
  spot('Les élèves que le professeur a {puni|punis} étaient absents.', 'COD « que » = les élèves, placé avant : punis.'),
  spot('Elles se sont {parlées|parlé} longtemps.', '« se » est COI (parler à) : participe invariable.'),
  spot('Il a {prit|pris} le train de huit heures.', 'Participe passé de prendre : pris.'),
  spot('{Ou|Où} habitez-vous ?', 'Question de lieu : où avec accent grave.'),
  spot('Tu {peut|peux} venir {quant|quand} tu veux.', 'Tu peux ; quand = à quel moment.'),
  spot('Nous {mangons|mangeons} ensemble ce soir.', 'Verbe en -ger : mangeons.'),
  spot('Je vous prie d\'agréer, Madame, mes salutations distinguées.', 'Phrase correcte.'),
  spot('Ces {chevals|chevaux} {son|sont} très rapides.', 'Pluriel en -aux ; verbe être (sont).'),
  spot('Elle a {oublier|oublié} ses clés à la maison.', 'Après l\'auxiliaire avoir : participe passé.'),
  spot('{Quand|Quant} à moi, je reste.', '« Quant à » = en ce qui concerne.'),
  spot('Il faut {mangé|manger} des légumes pour rester en bonne santé.', 'Après « il faut » : infinitif.'),
  spot('Les {voisin|voisins} de mon oncle {habite|habitent} à Lyon.', 'Pluriel de voisins ; sujet « les voisins » : habitent.'),
  spot('Si j\'{aurais|avais} su, je serais venu.', 'Après « si » : jamais de conditionnel.'),
  spot('Bien qu\'il {est|soit} fatigué, il travaille.', '« Bien que » + subjonctif.'),
  spot('Elle est {tout|toute} petite.', 'Devant un adjectif féminin à initiale consonne : toute.'),
  spot('Ils se sont {rendus|rendu} compte de leur erreur.', 'Le COD « compte » est placé après : participe invariable.'),
  spot('Nous nous sommes {levé|levés} très tôt.', '« se » est COD : accord avec nous (masculin pluriel).'),
  spot('Les {bijous|bijoux} sont tombés sous la table.', 'Bijou fait partie des sept noms en -ou qui prennent un x.'),
  spot('Elles sont arrivées hier soir et se sont couchées tôt.', 'Phrase correcte : accords avec être et « se » COD.'),
  spot('Les pommes que j\'ai mangées étaient délicieuses.', 'Phrase correcte : COD « que » placé avant.'),
  spot('Il a {beaucoups|beaucoup} de chance.', '« Beaucoup » est invariable : jamais de s.'),
];

final List<Exercise> bankDictations = [
  dictee('Les enfants que j\'ai croisés ce matin s\'étaient perdus dans la forêt.',
      'Accord de « croisés » (COD « que » avant) ; « s\'étaient perdus » ; accent circonflexe sur forêt.'),
  dictee('Quoiqu\'il soit fatigué, il a terminé son travail ; c\'est pourquoi nous l\'avons félicité.',
      'Quoiqu\'il + subjonctif ; point-virgule ; c\'est pourquoi.'),
  dictee('Ma sœur m\'a dit qu\'elle viendrait à midi, à moins qu\'il ne pleuve.',
      'm\'a (m\' + a) ; qu\'elle ; à moins que + subjonctif.'),
  dictee('Elles se sont écrit plusieurs lettres, puis elles se sont rencontrées à Paris.',
      '« se sont écrit » (COI : invariable) ; « se sont rencontrées » (COD : accord).'),
  dictee('Quels que soient vos choix, nous les respecterons.', '« Quels que » en deux mots, accordé avec « choix ».'),
  dictee('Dès que les invités sont arrivés, nous avons commencé à manger.',
      'Dès que (accent grave) ; sont arrivés (accord avec être) ; commencé à + infinitif.'),
  dictee('Ils ont décidé de se rendre à Lyon, où ils auront un rendez-vous.', 'ont (avoir) ; où (lieu, accent grave).'),
  dictee('Nous espérons que vous passerez de bonnes vacances.', 'Nous espérons (verbe en -er) ; vous passerez (futur).'),
];

final List<Exercise> bankCopies = [
  copie('Les élèves que le professeur a félicités sont très contents.', 'Accord de « félicités » avec le COD « que ».'),
  copie('Quand il pleut, nous restons à la maison.', 'quand (moment) ; à la maison.'),
  copie('Elle s\'est levée tôt et s\'est rendu compte de son retard.', 'levée (accord) ; rendu compte (invariable).'),
  copie('Parmi ces livres, lesquels as-tu déjà lus ?', 'parmi ; lus (COD « lesquels » avant) ; espace avant « ? ».'),
  copie('Je suis désolé : je n\'ai pas pu venir hier soir.', 'deux-points précédés d\'une espace ; pas pu (invariable).'),
  copie('Mes parents m\'ont offert un appartement très agréable.', 'm\'ont ; appartement ; très, agréable.'),
];

/// Textes longs (format courriel, compte rendu, récit) : 0 à 3 fautes cachées dans un paragraphe.
final List<Exercise> bankLongTexts = [
  spot('Bonjour Madame Martin, je vous {remerci|remercie} pour votre réponse rapide. Comme convenu, vous trouverez ci-joint '
      'les documents que vous m\'avez {demandé|demandés}. Je reste {a|à} votre disposition pour tout renseignement '
      'complémentaire. Bien cordialement.',
      'Je remercie (verbe remercier au présent) ; « que » (= les documents) est COD placé avant : demandés ; '
      '« à votre disposition » (préposition). « Ci-joint » placé devant le groupe nominal reste invariable.'),
  spot('Voici le compte rendu de la réunion d\'hier. Les points {abordées|abordés} ont tous été {validé|validés} par la '
      'direction. La prochaine réunion aura lieu le 12 mars {a|à} 10 heures.',
      '« Les points » est masculin pluriel : abordés, validés (avec être, accord avec le sujet) ; « à 10 heures » (préposition).'),
  spot('Hier soir, nous sommes {allé|allés} au cinéma avec des amis. Le film était long, mais les acteurs {était|étaient} '
      'excellents. Nous {somme|sommes} rentrés vers minuit.',
      'Avec être, accord avec « nous » : allés ; « les acteurs » → étaient ; nous sommes (avec un s).'),
  spot('Madame, Monsieur, titulaire d\'un diplôme de comptabilité, je {souhaiterai|souhaiterais} rejoindre votre entreprise. '
      'Mes expériences {passés|passées} m\'ont permis d\'acquérir une grande rigueur. Je vous prie d\'agréer, Madame, '
      'Monsieur, l\'expression de mes salutations {distinguée|distinguées}.',
      'Conditionnel de politesse : je souhaiterais (« nous souhaiterions ») ; « expériences » est féminin pluriel : passées ; '
      '« salutations distinguées » au pluriel.'),
  spot('Les enfants {jouait|jouaient} dans le jardin quand l\'orage a éclaté. Ils se sont {précipité|précipités} à '
      'l\'intérieur, trempés {jusqu\'au|jusqu\'aux} os.',
      '« Les enfants » → jouaient ; « se » est COD (précipiter quelqu\'un) : précipités ; « jusqu\'aux os » (les os, pluriel).'),
  spot('Quelle que soit la météo, la randonnée aura lieu dimanche. Les participants devront apporter leur pique-nique et de '
      'bonnes chaussures. Le départ est prévu à huit heures devant la mairie.',
      'Texte correct : « quelle que » en deux mots, accordé avec « météo » ; « leur pique-nique » (chacun le sien) ; '
      '« de bonnes chaussures » (de devant un adjectif au pluriel).'),
  spot('Je me suis {rendue|rendu} compte trop tard que j\'avais oublié mes clés. Heureusement, ma voisine en avait un '
      'double : elle me les a {apporté|apportées} en cinq minutes.',
      '« Se rendre compte » : le COD « compte » est placé après, donc « rendu » reste invariable ; « les » (= mes clés) est '
      'COD placé avant : apportées.'),
  spot('Nous vous informons que nos bureaux {serons|seront} fermés du 24 au 26 décembre. Pendant cette période, les demandes '
      '{reçu|reçues} par courriel seront traitées {dés|dès} notre retour.',
      '« Nos bureaux » → seront ; « les demandes » est féminin pluriel : reçues ; « dès » (= à partir de) prend un accent grave.'),
  spot('Ma grand-mère nous {à|a} raconté son enfance {a|à} la campagne. Chaque matin, ses frères et elle {allait|allaient} '
      'chercher le lait à la ferme.',
      'nous a raconté (« avait ») ; « à la campagne » (préposition) ; « ses frères et elle » (= ils) → allaient.'),
  spot('Les résultats que nous avons obtenus cette année sont encourageants. Toutefois, il nous faudra redoubler d\'efforts '
      'pour atteindre les objectifs fixés.',
      'Texte correct : « que » (= les résultats) est COD placé avant : obtenus ; « redoubler d\'efforts » ; « les objectifs fixés ».'),
  spot('Ce matin, le directeur a {réunit|réuni} toute l\'équipe. Il nous a {annoncer|annoncé} que les travaux '
      '{commencerait|commenceraient} en septembre.',
      'Participe passé de réunir : réuni ; après l\'auxiliaire avoir : annoncé ; « les travaux » → commenceraient '
      '(futur dans le passé).'),
  spot('Si vous avez des questions, n\'{hésiter|hésitez} pas {a|à} me contacter. Je vous {répondrez|répondrai} dans les '
      'plus brefs délais.',
      'Impératif avec « vous » : hésitez ; « hésiter à » (préposition) ; sujet « je » : répondrai.'),
  spot('Les fleurs que tu m\'as {offert|offertes} sont magnifiques. Je les ai {mise|mises} dans un vase, {prés|près} de la '
      'fenêtre.',
      '« que » (= les fleurs) et « les » sont des COD placés avant : offertes, mises ; « près » (= à côté) avec un accent grave.'),
  spot('Il faut que nous {prenons|prenions} une décision avant vendredi, car les délais {son|sont} très courts.',
      '« Il faut que » + subjonctif : que nous prenions ; « les délais sont » (« étaient »).'),
];

/// Dictées longues (trois phrases), écoutées phrase par phrase.
/// Chaque accord est audible ou déductible du sens : pas de piège invérifiable à l'oreille.
final List<Exercise> bankLongDictations = [
  Exercise.dictation(
      'Hier soir, les voisins que nous avions invités sont arrivés en retard. Ils s\'étaient trompés de rue et avaient dû faire demi-tour. '
          'Nous les avons accueillis avec plaisir, et la soirée s\'est prolongée jusqu\'à minuit.',
      'invités (COD « que » placé avant) ; sont arrivés ; s\'étaient trompés ; dû (accent circonflexe) ; demi-tour ; '
          'les avons accueillis (COD « les » placé avant) ; s\'est prolongée ; jusqu\'à.',
      long: true),
  Exercise.dictation(
      'Quand j\'ai reçu ta lettre, j\'ai tout de suite compris que quelque chose n\'allait pas. '
          'Tu nous avais pourtant promis de nous appeler dès ton arrivée. Ton frère s\'est inquiété toute la journée, puis ta sœur l\'a rassuré.',
      'Quand (moment) ; reçu (cédille) ; tout de suite ; quelque chose ; promis (COD « de nous appeler » placé après : invariable) ; '
          'dès (accent grave) ; l\'a rassuré (COD « l\' » = ton frère, placé avant).',
      long: true),
  Exercise.dictation(
      'Les feuilles mortes recouvraient le chemin, et le vent les faisait tourbillonner. '
          'Les promeneurs, emmitouflés dans leurs manteaux, marchaient lentement. Quelques enfants couraient en riant derrière un ballon.',
      'recouvraient (imparfait, sujet pluriel) ; les faisait tourbillonner ; emmitouflés (deux m, un f ; accord avec « promeneurs ») ; '
          'quelques enfants ; couraient (un seul r à l\'imparfait).',
      long: true),
  Exercise.dictation(
      'Il faut que vous preniez le temps de relire chaque phrase avant d\'envoyer un courriel. '
          'Une seule faute peut donner une mauvaise image de votre travail. C\'est pourquoi les professionnels se relisent toujours deux fois.',
      'Il faut que + subjonctif (preniez) ; chaque + singulier ; d\'envoyer (infinitif après une préposition) ; peut ; c\'est pourquoi ; se relisent.',
      long: true),
  Exercise.dictation(
      'Ces dernières années, la ville a beaucoup changé. On a construit de nouveaux immeubles, et l\'ancienne usine a été transformée en salle de concert. '
          'Certains habitants regrettent pourtant l\'époque où tout le monde se connaissait.',
      'Ces (démonstratif) ; a changé ; on a construit ; nouveaux immeubles ; a été transformée (accord avec « usine ») ; '
          'où (accent grave : relatif de temps) ; tout le monde + singulier.',
      long: true),
  Exercise.dictation(
      'Les résultats que nous avons obtenus ce trimestre sont encourageants. Nos ventes ont nettement augmenté, et les nouveaux clients se sont montrés satisfaits. '
          'Nous vous remercions de la confiance que vous nous avez accordée.',
      'obtenus (COD « que » = les résultats, placé avant) ; encourageants ; ont augmenté ; se sont montrés satisfaits ; '
          'accordée (COD « que » = la confiance, placé avant).',
      long: true),
  Exercise.dictation(
      'Si les participants avaient su que la réunion serait annulée, ils seraient restés chez eux. Personne ne les avait prévenus. '
          'La prochaine fois, ils consulteront le site avant de partir.',
      'Si + plus-que-parfait, puis conditionnel passé (seraient restés) ; serait annulée ; les avait prévenus (COD « les » placé avant) ; '
          'consulteront (futur).',
      long: true),
  Exercise.dictation(
      'Ma grand-mère m\'a appris à faire des confitures. Chaque été, nous cueillions les fruits du jardin, puis nous les faisions cuire longtemps. '
          'Ces moments passés ensemble sont restés gravés dans ma mémoire.',
      'grand-mère ; m\'a appris (COD « à faire » placé après : invariable) ; chaque été ; cueillions (imparfait : nous cueill-ions) ; '
          'les faisions cuire ; passés, restés, gravés (accord avec « moments »).',
      long: true),
  Exercise.dictation(
      'Avant de signer le contrat, lisez attentivement toutes les conditions. Si certains points vous paraissent flous, '
          'n\'hésitez pas à nous poser vos questions. Nous y répondrons dans les plus brefs délais.',
      'attentivement ; toutes les conditions ; paraissent (accent circonflexe seulement devant t) ; flous (accord avec « points ») ; '
          'n\'hésitez pas ; y répondrons ; brefs délais.',
      long: true),
  Exercise.dictation(
      'Quelle que soit la météo, la course aura lieu dimanche. Les coureurs devront se présenter en début de matinée, '
          'munis d\'une pièce d\'identité. Ceux qui arriveront en retard ne pourront pas prendre le départ.',
      'Quelle que (en deux mots, accordé avec « météo ») ; aura lieu ; munis (accord avec « coureurs ») ; ceux qui ; arriveront, pourront (futur).',
      long: true),
];

/// Toute la banque, dans un ordre stable (les clés « bank#i » en dépendent : ne pas réordonner,
/// ajouter à la fin uniquement).
final List<Exercise> bankAll = [...bankSpots, ...bankDictations, ...bankCopies, ...bankLongTexts, ...bankLongDictations];

final Lesson bankLesson = Lesson(
  id: 'bank',
  title: 'Banque d\'entraînement',
  subtitle: 'Examen blanc, diagnostic et défi du jour',
  rules: const [],
  exercises: bankAll,
);

final CourseModule bankModule = CourseModule(
  id: 'bank',
  title: 'Banque d\'entraînement',
  emoji: '🎯',
  goal: 'Exercices réutilisés par l\'examen blanc, le diagnostic et le défi du jour.',
  lessons: [bankLesson],
);

int get bankSpotCount => bankSpots.length;
int get bankDictationStart => bankSpots.length;
int get bankCopyStart => bankSpots.length + bankDictations.length;
int get bankLongTextStart => bankCopyStart + bankCopies.length;
int get bankLongDictationStart => bankLongTextStart + bankLongTexts.length;
