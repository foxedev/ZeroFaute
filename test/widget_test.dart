import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/main.dart';
import 'package:zero_faute/models/exercise.dart';
import 'package:zero_faute/screens/session_screen.dart';
import 'package:zero_faute/services/alignment.dart';
import 'package:zero_faute/services/progress.dart';
import 'package:zero_faute/widgets/exercise_view.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('l\'application démarre sur le parcours', (tester) async {
    final store = ProgressStore();
    await tester.pumpWidget(ZeroFauteApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('De zéro à héros'), findsOneWidget);
    expect(find.text('Les bases'), findsOneWidget);

    await tester.tap(find.text('Outils'));
    await tester.pumpAndSettle();
    expect(find.text('Assistant de relecture'), findsOneWidget);

    await tester.tap(find.text('Réviser'));
    await tester.pumpAndSettle();
    expect(find.text('Carnet d\'erreurs'), findsOneWidget);
  });

  Future<void> pumpExercise(WidgetTester tester, Exercise e, void Function(bool) onDone) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ExerciseView(key: UniqueKey(), exercise: e, onContinue: onDone))));
  }

  testWidgets('QCM : bonne réponse puis continuer', (tester) async {
    bool? result;
    await pumpExercise(tester, Exercise.qcm('Choisir', ['faux', 'juste'], 1, 'Parce que.'), (r) => result = r);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    await tester.tap(find.text('juste'));
    await tester.pump();
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    expect(find.text('Bravo !'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    expect(result, isTrue);
  });

  testWidgets('saisie : mauvaise réponse affiche la correction', (tester) async {
    bool? result;
    await pumpExercise(tester, Exercise.typed('Nous (manger) ___.', ['mangeons'], 'Garder le e.'), (r) => result = r);
    await tester.enterText(find.byType(TextField), 'mangons');
    await tester.pump();
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    expect(find.text('Pas tout à fait'), findsOneWidget);
    expect(find.text('mangeons'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    expect(result, isFalse);
  });

  testWidgets('remettre dans l\'ordre', (tester) async {
    bool? result;
    final e = Exercise.order(['Il', 'pleut', 'ce', 'soir.'], 'Ordre.');
    await pumpExercise(tester, e, (r) => result = r);
    for (final w in ['Il', 'pleut', 'ce', 'soir.']) {
      await tester.tap(find.widgetWithText(ActionChip, w));
      await tester.pump();
    }
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    expect(find.text('Bravo !'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    expect(result, isTrue);
  });

  testWidgets('associer : paires correctes', (tester) async {
    final e = Exercise.match('Associez.', ['a|1', 'b|2', 'c|3'], 'Ok.');
    bool? result;
    await pumpExercise(tester, e, (r) => result = r);
    for (final p in [('a', '1'), ('b', '2'), ('c', '3')]) {
      await tester.tap(find.text(p.$1));
      await tester.pump();
      await tester.tap(find.text(p.$2));
      await tester.pump();
    }
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    expect(find.text('Bravo !'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    expect(result, isTrue);
  });

  testWidgets('trouver la faute et vrai/faux', (tester) async {
    bool? result;
    await pumpExercise(tester, Exercise.findError('Ils son partis.', 1, 'sont', 'Être.'), (r) => result = r);
    await tester.tap(find.text('son'));
    await tester.pump();
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    expect(result, isTrue);

    await pumpExercise(tester, Exercise.trueFalse('Le ciel est bleu.', false, 'Pas toujours.'), (r) => result = r);
    await tester.tap(find.text('Faux'));
    await tester.pump();
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    expect(result, isTrue);
  });

  testWidgets('chaque leçon peut s\'ouvrir', (tester) async {
    final store = ProgressStore();
    await tester.pumpWidget(ZeroFauteApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text(allLessons.first.title));
    await tester.pumpAndSettle();
    expect(find.text('S\'entraîner (${allLessons.first.exercises.length} exercices)'), findsOneWidget);
  });

  testWidgets('repérer les fautes : bonne sélection, puis phrase correcte sans sélection', (tester) async {
    bool? result;
    await pumpExercise(tester, Exercise.spotMarked('Ils {son|sont} partis {a|à} midi.', 'Règle.'), (r) => result = r);
    await tester.tap(find.text('son'));
    await tester.pump();
    await tester.tap(find.text('a'));
    await tester.pump();
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    expect(find.text('Bravo !'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    expect(result, isTrue);

    await pumpExercise(tester, Exercise.spotMarked('Tout est correct ici.', 'Règle.'), (r) => result = r);
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    expect(result, isTrue);

    // Faute oubliée : incorrect.
    await pumpExercise(tester, Exercise.spotMarked('Ils {son|sont} partis.', 'Règle.'), (r) => result = r);
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    expect(find.text('Pas tout à fait'), findsOneWidget);
  });

  testWidgets('copie : lire, masquer, réécrire', (tester) async {
    bool? result;
    await pumpExercise(tester, Exercise.copy('Quand il pleut, nous restons.', 'Règle.'), (r) => result = r);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.textContaining('masquer'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Quand il pleut, nous restons.');
    await tester.pump();
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    expect(result, isTrue);
  });

  testWidgets('séance : les exercices ratés sont rejoués puis le bilan propose les prochaines étapes', (tester) async {
    final store = ProgressStore();
    await tester.pumpWidget(ProgressScope(
      store: store,
      child: MaterialApp(
        home: SessionScreen(title: 'Test', items: [
          SessionItem('m2l1#0', Exercise.trueFalse('Affirmation vraie.', true, 'Parce que.')),
          SessionItem('m2l1#1', Exercise.trueFalse('Affirmation fausse.', false, 'Parce que.')),
        ]),
      ),
    ));

    Future<void> answer(String choice) async {
      await tester.tap(find.text(choice));
      await tester.pump();
      await tester.tap(find.text('Vérifier'));
      await tester.pump();
    }

    // 1re question : réussie. 2e : ratée.
    await answer('Vrai');
    await tester.tap(find.text('Continuer'));
    await tester.pump();
    await answer('Vrai'); // mauvaise réponse
    expect(find.text('Pas tout à fait'), findsOneWidget);
    await tester.tap(find.text('Continuer'));
    await tester.pump();

    // Rattrapage de la question ratée.
    expect(find.textContaining('Rattrapage'), findsOneWidget);
    expect(find.text('Affirmation fausse.'), findsOneWidget);
    await answer('Faux');
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();

    // Bilan : score au premier essai = 1/2, et prochaines étapes.
    expect(find.text('Bilan'), findsOneWidget);
    expect(find.text('50 %'), findsOneWidget);
    expect(find.text('Prochaines étapes'), findsOneWidget);
    expect(find.textContaining('Faire le test de diagnostic'), findsOneWidget);
    // L'erreur reste dans le carnet (réussie au rattrapage : boîte suivante).
    expect(store.mistakes['m2l1#1']!.box, 1);
    expect(store.answered, 2, reason: 'le rattrapage ne compte pas deux fois');
  });

  testWidgets('diagnostic : le profil par module est affiché et enregistré', (tester) async {
    final store = ProgressStore();
    await tester.pumpWidget(ProgressScope(
      store: store,
      child: MaterialApp(
        home: SessionScreen(
          title: 'Diagnostic',
          mode: SessionMode.diagnostic,
          items: [
            SessionItem('m2l1#0', Exercise.trueFalse('Q1 vraie.', true, 'x')),
            SessionItem('m3l1#0', Exercise.trueFalse('Q2 vraie.', true, 'x')),
          ],
        ),
      ),
    ));
    Future<void> answer(String choice, String next) async {
      await tester.tap(find.text(choice));
      await tester.pump();
      await tester.tap(find.text('Vérifier'));
      await tester.pump();
      await tester.tap(find.text(next));
      await tester.pump();
    }

    await answer('Vrai', 'Continuer'); // module 2 : réussi
    await answer('Faux', 'Terminer'); // module 3 : raté (pas de rattrapage en diagnostic)
    await tester.pumpAndSettle();

    expect(find.text('Votre profil'), findsOneWidget);
    expect(store.diagnostic, {'m2': 100, 'm3': 0});
    expect(find.text('0 %'), findsOneWidget);
    // Le module faible devient la priorité proposée.
    expect(find.textContaining('Priorité'), findsOneWidget);
  });

  testWidgets('examen blanc : score sur 1000 et niveau indicatif', (tester) async {
    final store = ProgressStore();
    await tester.pumpWidget(ProgressScope(
      store: store,
      child: MaterialApp(
        home: SessionScreen(
          title: 'Examen blanc',
          mode: SessionMode.exam,
          items: [
            SessionItem('bank#0', Exercise.trueFalse('Q1.', true, 'x')),
            SessionItem('bank#1', Exercise.trueFalse('Q2.', true, 'x')),
          ],
        ),
      ),
    ));
    for (final (choice, next) in [('Vrai', 'Continuer'), ('Faux', 'Terminer')]) {
      await tester.tap(find.text(choice));
      await tester.pump();
      await tester.tap(find.text('Vérifier'));
      await tester.pump();
      await tester.tap(find.text(next));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('500 / 1000'), findsOneWidget);
    expect(find.text('Niveau indicatif : Professionnel'), findsOneWidget);
    expect(store.examBest, 500);
    expect(store.lastExamDay, isNotNull);
  });

  group('saisie avec graphies rectifiées et dictées longues', () {
    testWidgets('graphie rectifiée acceptée, orthographe traditionnelle rappelée', (tester) async {
      bool? result;
      await pumpExercise(tester, Exercise.typed('Il ___ la réponse.', ['connaît'], 'Accent circonflexe.'), (r) => result = r);
      await tester.enterText(find.byType(TextField), 'connait');
      await tester.pump();
      await tester.tap(find.text('Vérifier'));
      await tester.pump();
      expect(find.text('Bravo !'), findsOneWidget);
      expect(find.textContaining('Graphie rectifiée (1990) acceptée'), findsOneWidget);
      expect(find.text('connaît'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      expect(result, isTrue);
    });

    testWidgets('dictée longue : écoute phrase par phrase et correction alignée', (tester) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final e = Exercise.dictation('Il pleut. Nous restons à la maison. Demain, nous sortirons.', 'x', long: true);
      await pumpExercise(tester, e, (_) {});
      await tester.pump();
      expect(find.text('Tout écouter'), findsOneWidget);
      for (final p in ['Phrase 1', 'Phrase 2', 'Phrase 3']) {
        expect(find.text(p), findsOneWidget);
      }
      // Un mot oublié (« la ») : seule la suite n'est pas décalée.
      await tester.enterText(find.byType(TextField), 'Il pleut. Nous restons à maison. Demain, nous sortirons.');
      await tester.pump();
      await tester.tap(find.text('Vérifier'));
      await tester.pump();
      expect(find.text('Pas tout à fait'), findsOneWidget);
      Color colorOf(String word) => tester.widget<Text>(find.text(word).last).style!.color!;
      expect(colorOf('la'), isNot(colorOf('maison.')));
      expect(colorOf('sortirons.'), colorOf('maison.'));
    });
  });

  test('alignement des mots d\'une dictée', () {
    List<bool> align(String a, String b) => alignedMatches(a.split(' '), b.split(' '));
    expect(align('a b c d', 'a b c d'), [true, true, true, true]);
    expect(align('a b c d', 'a c d'), [true, false, true, true]);
    expect(align('a b c d', 'a x b c d'), [true, true, true, true]);
    expect(align('a b c', ''), [false, false, false]);
    expect(align('Il connaît la forêt.', 'Il connait la foret.'), [true, true, true, false]);
  });
}
