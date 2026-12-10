import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/main.dart';
import 'package:zero_faute/models/exercise.dart';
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
}
