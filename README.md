# Zéro Faute ✍️

Application mobile **Flutter** pour passer **de zéro à héros en français écrit** : orthographe, grammaire, conjugaison, ponctuation, typographie et rédaction. Tout fonctionne **hors ligne**, sans compte.

> Objectif : pouvoir rédiger un courriel, un rapport ou une lettre **sans faute**, et savoir *pourquoi* c'est juste.

## Ce que contient l'application

### 1. Un parcours en 11 modules (37 leçons, 96 fiches de cours, 559 exercices + banque de 49 dictées, copies et phrases d'examen)

| # | Module | Ce qu'on y apprend |
|---|--------|--------------------|
| 1 | 🌱 Les bases | accents, cédille, tréma, élision, lettres muettes |
| 2 | 👂 Homophones (1/2) | a/à, et/est, on/ont, son/sont, ou/où, des/dès (entraînement intensif) |
| 3 | 🔎 Homophones (2/2) | ce/se, ces/ses, c'est/s'est, ça/sa, la/l'a/là, leur/leurs, quel/qu'elle, peu/peut, quand/quant, tout/tous, sans/s'en, si/s'y, ni/n'y, dans/d'en, mais/mes, homophones lexicaux (voie/voix, censé/sensé…) |
| 4 | 🧩 Groupe nominal | pluriel des noms, féminin des adjectifs, couleurs, vingt/cent/mille, noms composés, demi, nu, même |
| 5 | 🔗 Sujet-verbe | sujet éloigné, inversé, collectif, « qui », accord en nombre (entraînement) |
| 6 | ⏳ Conjugaison | présent, imparfait, passé composé, futur, conditionnel, impératif, subjonctif, -ai/-ais, passé simple, plus-que-parfait, verbes pièges (résoudre, acquérir, appeler…) |
| 7 | ✍️ é / er / ez et participe passé | test « vendre / vendu », accord avec être, avoir, pronominaux, entraînement intensif, participe présent / adjectif verbal |
| 8 | 📚 Orthographe d'usage | doubles consonnes, mots piégeux, adverbes en -ment, accents qui changent le sens (du/dû, sur/sûr, à/a…) |
| 9 | ✒️ Ponctuation et typographie | virgule, espaces insécables, majuscules, nombres, abréviations, traits d'union, « -t- » euphonique, inversion |
| 10 | ⚠️ Pièges et style | paronymes, pléonasmes, barbarismes, constructions fautives, négation (« ne » oublié, ne… que) |
| 11 | 🏆 Rédiger sans faute | connecteurs, courriel professionnel, relecture en 6 passes, dictées finales, lettre de motivation |

Chaque leçon commence par une **fiche de cours** (règle, exemples, astuce mnémotechnique), puis enchaîne les exercices.

### 2. Dix types d'exercices

| Type | Principe |
|------|----------|
| **QCM** | une question, un seul bon choix |
| **Texte à trous** | choisir le mot qui complète la phrase |
| **Écrire la réponse** | saisie libre (accents et majuscules vérifiés) |
| **Trouver la faute** | toucher le mot erroné dans la phrase |
| **Remettre dans l'ordre** | reconstruire la phrase |
| **Vrai ou faux** | juger une affirmation |
| **Associer** | relier deux colonnes |
| **Dictée** | écouter (voix française du téléphone, vitesse normale ou lente) puis écrire ; comparaison mot à mot |
| **Repérer les fautes** | format examen : toucher les mots fautifs d'une phrase qui peut contenir 0, 1, 2 ou 3 erreurs |
| **Copie de mémoire** | lire une phrase, la masquer, la réécrire ; comparaison mot à mot |

Après chaque réponse : correction immédiate, bonne réponse et **explication de la règle**.

### 3. Des prochaines étapes à chaque séance

L'application ne vous laisse jamais sans suite :

- **Plan du jour** sur l'écran d'accueil : les 3 étapes les plus utiles (≈ 20 minutes).
- **Bilan de fin de séance** avec les « prochaines étapes » recommandées.
- Priorités calculées : erreurs à réviser, défi du jour, modules faibles révélés par le diagnostic, leçons à refaire (< 80 %), leçon suivante, examen blanc (à partir de 12 leçons, puis chaque semaine).
- **Rattrapage** : les exercices ratés sont rejoués une fois en fin de séance.
- **Test de diagnostic** (20 questions, 2 par module) pour aller droit aux points faibles.
- **Examen blanc** : 15 phrases « 0 à 3 fautes » + 3 dictées, score indicatif sur 1000 et niveau (barème inspiré des certifications d'orthographe, **non officiel**).
- **Défi du jour** (5 min) : une dictée, trois phrases à corriger, une copie ; il change chaque jour.

### 4. Mémorisation durable

- **Carnet d'erreurs** avec **révision espacée (méthode de Leitner)** : une erreur revient aujourd'hui, puis à 1, 3, 7, 14 et 30 jours, jusqu'à être maîtrisée.
- XP, série de jours consécutifs, étoiles par leçon, 6 niveaux de « Curieux » à « Héros de la plume ».

### 5. Outils de rédaction

- **Assistant de relecture** : colle ton texte, il repère et explique les fautes fréquentes (accents oubliés, homophones évidents, `ils est`, `il a manger`, `il faut mangé`, pléonasmes, `pallier à`, `quelque soit`, espaces avant `? ! : ;`, majuscules, mots répétés, phrases trop longues…) et propose la correction en un geste.
- **Aide-mémoire** : toutes les règles du parcours, avec recherche insensible aux accents.
- **Conjugueur** : verbes réguliers en -er et -ir (type *finir*) et 12 verbes irréguliers courants, à 7 temps/modes.

> ⚠️ L'assistant est un détecteur de **fautes fréquentes basé sur des règles**, pas un correcteur grammatical complet. Il signale des suspects (« à vérifier ») et n'a pas vocation à remplacer une relecture ni un outil comme Antidote ou LanguageTool.

## Démarrer

Pré-requis : [Flutter](https://docs.flutter.dev/get-started/install) (canal stable, Dart ≥ 3.3).

```bash
git clone <ce dépôt> zero-faute && cd zero-faute

# Génère les dossiers android/ ios/ (non versionnés) à partir du code existant
flutter create . --org com.zerofaute --project-name zero_faute --platforms android,ios

flutter pub get
flutter run
```

Tests et analyse :

```bash
flutter analyze
flutter test
```

Les tests couvrent la cohérence de **chaque exercice** (index, trous, paires, fautes à repérer…), la révision espacée, la série de jours, le diagnostic, l'examen blanc, le défi du jour, les recommandations, le rattrapage, le correcteur, le conjugueur et les écrans principaux.

### Dictée (synthèse vocale)

La dictée utilise [`flutter_tts`](https://pub.dev/packages/flutter_tts) et la voix française installée sur l'appareil. Sur Android, vérifiez que la voix « Français » est installée (Paramètres → Langue → Synthèse vocale). Si la synthèse est indisponible, un bouton « Afficher le texte » permet de continuer.

## Structure du code

```
lib/
  main.dart                 point d'entrée, thème, accès à la progression
  models/                   Exercise (10 types), Lesson, RuleCard, CourseModule
  data/                     le contenu pédagogique, un fichier par module
    helpers.dart            raccourcis : qcm(), gap(), typed(), err(), order(), vf(), assoc(), dictee()
    curriculum.dart         ordre du parcours, index des exercices
    bank.dart               banque : phrases « 0 à 3 fautes », dictées, copies
  services/
    progress.dart           XP, série, Leitner, persistance (shared_preferences)
    coach.dart              recommandations et plan du jour
    practice.dart           diagnostic, examen blanc, défi du jour
    text_checker.dart       assistant de relecture (règles)
    conjugator.dart         conjugueur hors ligne
    speech.dart             lecture à voix haute
  screens/ widgets/         interface
test/
```

## Ajouter ou modifier du contenu

Tout le contenu est du code Dart lisible : ouvrez un fichier de `lib/data/` et ajoutez un exercice.

```dart
gap('Les enfants ___ faim.', ['on', 'ont'], 1, 'Ils avaient faim : verbe avoir.'),
err('Les élèves son partis.', 2, 'sont', 'Les élèves étaient partis : « sont ».'),
typed('Nous (manger) ___ ensemble.', ['mangeons'], 'Verbe en -ger : on garde le « e ».'),
```

- `spot('Les enfants {son|sont} partis.', explication)` : phrase à repérer ; les fautes s'écrivent `{faute|correction}`, une phrase sans accolades est correcte (à utiliser aussi, pour éviter de sur-signaler).
- `err(phrase, indexDuMotFautif, correction, explication)` : l'index compte les mots séparés par des espaces, à partir de 0.
- `gap` / `qcm` : `(énoncé, choix, indexBonneRéponse, explication)`. L'ordre des choix est mélangé à l'affichage.
- Ajoutez une nouvelle leçon dans le module voulu, puis lancez `flutter test` : le test de cohérence vérifie chaque exercice.
- Ne changez pas l'`id` d'une leçon existante, ni l'ordre des exercices (surtout dans `bank.dart`) : ils servent de clé au carnet d'erreurs.

## Choix de conception issus de la recherche

- **Fautes les plus fréquentes d'abord** : a/à, des/dès, accord en nombre, participe passé et accents ont des leçons d'entraînement dédiées.
- **Cours avant exercices, correction expliquée, rattrapage** : se tromper sans avoir vu la règle apprend peu.
- **Dictées courtes et fréquentes, copie** : recommandations des programmes officiels 2025.
- **Répétition espacée (Leitner)** : simple et robuste. FSRS annonce 20 à 30 % de révisions en moins, mais sans comparaison fiable avec Leitner : à reconsidérer plus tard.
- **Orthographe traditionnelle** (les rectifications de 1990 sont admises, mais la graphie traditionnelle reste la plus courante).
- **Pas de moteur grammatical embarqué** : Grammalecte est sous GPL v3 et LanguageTool est un outil Java ; l'assistant reste donc basé sur des règles maison.

## Feuille de route

- [ ] Rappel quotidien (notifications locales : `flutter_local_notifications` + fuseau horaire ; non disponible sur le web)
- [ ] Plus de verbes irréguliers et verbes en -re dans le conjugueur
- [ ] Modules : sigles et abréviations professionnelles, noms propres
- [ ] Export / import de la progression
- [ ] Accessibilité : taille de texte réglable, police adaptée à la dyslexie
- [ ] Relecture du contenu par un enseignant de français

## Licence

À définir par le propriétaire du dépôt.
