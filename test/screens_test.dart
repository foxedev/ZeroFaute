import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_faute/main.dart';
import 'package:zero_faute/models/exercise.dart';
import 'package:zero_faute/screens/assistant_screen.dart';
import 'package:zero_faute/screens/practice_screen.dart';
import 'package:zero_faute/screens/profile_screen.dart';
import 'package:zero_faute/screens/proofread_screen.dart';
import 'package:zero_faute/screens/session_screen.dart';
import 'package:zero_faute/screens/traps_screen.dart';
import 'package:zero_faute/services/online_checker.dart';
import 'package:zero_faute/services/progress.dart';
import 'package:zero_faute/services/proofreading.dart';
import 'package:zero_faute/services/reminders.dart';
import 'package:zero_faute/services/settings.dart';

import 'settings_test.dart' show FakeReminders;

Widget wrap(Widget child, {AppSettings? settings, ProgressStore? store}) => SettingsScope(
      settings: settings ?? AppSettings(),
      child: ProgressScope(store: store ?? ProgressStore(), child: MaterialApp(home: child)),
    );

/// Faux service LanguageTool : signale « manger » (participe passé attendu).
http.Client fakeLanguageTool({void Function()? onCall}) => MockClient((req) async {
      onCall?.call();
      final text = req.bodyFields['text']!;
      final at = text.indexOf('manger');
      return http.Response.bytes(
        utf8.encode(jsonEncode({
          'matches': [
            if (at >= 0)
              {
                'offset': at,
                'length': 6,
                'message': 'Un participe passé est attendu après l’auxiliaire avoir.',
                'replacements': [
                  {'value': 'mangé'},
                ],
                'rule': {
                  'issueType': 'grammar',
                  'category': {'id': 'CAT_GRAMMAIRE'},
                },
              },
          ],
        })),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

/// Écran de test plus haut : toute la page de l'assistant tient sans défilement.
void tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

String fieldText(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField).first).controller!.text;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('assistant de relecture', () {
    testWidgets('analyse en ligne, puis correction en un geste', (tester) async {
      tallScreen(tester);
      final settings = AppSettings(checker: OnlineChecker(client: fakeLanguageTool()));
      await tester.pumpWidget(wrap(const AssistantScreen(), settings: settings));
      await tester.enterText(find.byType(TextField), 'Il a manger à midi.');
      await tester.tap(find.text('Analyser'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Analyse en ligne (LanguageTool)'), findsOneWidget);
      expect(find.text('LanguageTool'), findsOneWidget);
      expect(find.textContaining('participe passé est attendu'), findsOneWidget);
      await tester.tap(find.text('Corriger'));
      await tester.pumpAndSettle();
      expect(fieldText(tester), 'Il a mangé à midi.');
      expect(find.text('Aucun problème détecté'), findsOneWidget);
    });

    testWidgets('service injoignable : les règles intégrées prennent le relais', (tester) async {
      tallScreen(tester);
      final settings = AppSettings(
        checker: OnlineChecker(client: MockClient((_) async => throw http.ClientException('hors ligne'))),
      );
      await tester.pumpWidget(wrap(const AssistantScreen(), settings: settings));
      await tester.enterText(find.byType(TextField), 'Il a manger à midi.');
      await tester.tap(find.text('Analyser'));
      await tester.pumpAndSettle();
      expect(find.text('Analyse limitée aux règles intégrées'), findsOneWidget);
      expect(find.text('Règle intégrée'), findsWidgets);
    });

    testWidgets('analyse en ligne désactivée : aucun envoi', (tester) async {
      var calls = 0;
      final settings = AppSettings(checker: OnlineChecker(client: fakeLanguageTool(onCall: () => calls++)))
        ..onlineCheck = false;
      await tester.pumpWidget(wrap(const AssistantScreen(), settings: settings));
      await tester.enterText(find.byType(TextField), 'Il a manger à midi.');
      await tester.tap(find.text('Analyser'));
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(find.text('LanguageTool'), findsNothing);
    });
  });

  testWidgets('relecture guidée : pièges d\'abord, toutes les passes, texte rendu', (tester) async {
    String? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await Navigator.of(context).push<String>(MaterialPageRoute(
              builder: (_) => const ProofreadScreen(text: 'Elles sont parti à midi.', trapLessons: ['m7l2']),
            ));
          },
          child: const Text('ouvrir'),
        ),
      ),
    ));
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    expect(find.text('Passe 1 / ${proofPasses.length}'), findsOneWidget);
    expect(find.text('Participes passés'), findsOneWidget);
    expect(find.text('Votre piège'), findsOneWidget);
    expect(find.textContaining('passage(s) surligné(s)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Elles sont parties à midi.');
    for (var i = 1; i < proofPasses.length; i++) {
      await tester.tap(find.text('Passe suivante'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Lecture à rebours'), findsOneWidget);
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(find.text('Relecture terminée'), findsOneWidget);
    await tester.tap(find.text('Revenir à l\'analyse'));
    await tester.pumpAndSettle();
    expect(result, 'Elles sont parties à midi.');
  });

  group('mes pièges', () {
    testWidgets('sans erreur : message d\'attente', (tester) async {
      await tester.pumpWidget(wrap(const TrapsScreen()));
      expect(find.textContaining('Pas encore de piège identifié'), findsOneWidget);
    });

    testWidgets('liste des pièges, puis séance ciblée', (tester) async {
      final store = ProgressStore();
      store.recordAnswer('m7l2#0', false);
      store.recordAnswer('m7l2#1', false);
      await tester.pumpWidget(wrap(const TrapsScreen(), store: store));
      expect(find.text('Accord du participe passé'), findsOneWidget);
      expect(find.textContaining('Avec être : accord avec le sujet'), findsOneWidget);
      await tester.tap(find.textContaining('S\'entraîner sur mes pièges'));
      await tester.pumpAndSettle();
      expect(find.byType(SessionScreen), findsOneWidget);
      expect(find.text('Mes pièges'), findsOneWidget);
    });
  });

  testWidgets('exercices à volonté : une séance générée démarre', (tester) async {
    await tester.pumpWidget(wrap(const PracticeScreen()));
    await tester.tap(find.text('Tout mélanger (10 exercices)'));
    await tester.pumpAndSettle();
    expect(find.byType(SessionScreen), findsOneWidget);
    expect(find.text('Exercices à volonté'), findsOneWidget);
  });

  testWidgets('une erreur sur un exercice généré compte pour la leçon liée', (tester) async {
    final store = ProgressStore();
    final item = SessionItem('gen:sv#1', Exercise.typed('Ils ___ (manger)', ['mangent'], 'Pluriel.'), topic: 'm5l1');
    await tester.pumpWidget(wrap(SessionScreen(title: 'Test', items: [item], mode: SessionMode.practice), store: store));
    await tester.enterText(find.byType(TextField), 'mange');
    await tester.pump();
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(store.trapScores['m5l1'], 1);
    expect(store.mistakes.keys, contains('gen:sv#1'));
  });

  testWidgets('séance « Mes pièges » terminée : enregistrée pour aujourd\'hui', (tester) async {
    final store = ProgressStore();
    final item = SessionItem('m2l1#0', Exercise.typed('Il ___ faim.', ['a'], 'Avoir.'));
    await tester.pumpWidget(wrap(SessionScreen(title: 'Mes pièges', items: [item], mode: SessionMode.traps), store: store));
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump();
    await tester.tap(find.text('Vérifier'));
    await tester.pump();
    await tester.tap(find.text('Terminer'));
    await tester.pumpAndSettle();
    expect(store.lastTrapsDay, dayKey(DateTime.now()));
  });

  group('réglages du profil', () {
    testWidgets('rappel indisponible sur cette plateforme', (tester) async {
      await tester.pumpWidget(wrap(const Scaffold(body: ProfileScreen())));
      await tester.scrollUntilVisible(find.text('Rappel quotidien'), 200);
      expect(find.text('Disponible dans l\'application Android et iOS.'), findsOneWidget);
    });

    testWidgets('activer le rappel affiche l\'heure', (tester) async {
      final fake = FakeReminders();
      final settings = AppSettings(reminders: fake);
      await tester.pumpWidget(wrap(const Scaffold(body: ProfileScreen()), settings: settings));
      await tester.scrollUntilVisible(find.text('Rappel quotidien'), 200);
      await tester.tap(find.text('Rappel quotidien'));
      await tester.pumpAndSettle();
      expect(settings.reminderOn, isTrue);
      expect(find.text('Heure du rappel'), findsOneWidget);
      expect(fake.calls, ['schedule 19:0']);
    });
  });

  testWidgets('taille du texte et lecture facilitée s\'appliquent à toute l\'application', (tester) async {
    final settings = AppSettings(reminders: const NoopReminders());
    await tester.pumpWidget(ZeroFauteApp(store: ProgressStore(), settings: settings));
    await tester.pumpAndSettle();
    BuildContext ctx() => tester.element(find.byType(NavigationBar));
    expect(MediaQuery.textScalerOf(ctx()).scale(10), 10);
    expect(Theme.of(ctx()).textTheme.bodyMedium!.letterSpacing, isNot(easyLetterSpacing));

    await settings.setTextScale(1.3);
    await settings.setEasyReading(true);
    await tester.pumpAndSettle();
    expect(MediaQuery.textScalerOf(ctx()).scale(10), closeTo(13, 0.001));
    final body = Theme.of(ctx()).textTheme.bodyMedium!;
    expect(body.letterSpacing, easyLetterSpacing);
    expect(body.wordSpacing, easyWordSpacing);
    expect(body.height, easyLineHeight);
  });

  testWidgets('restaurer une sauvegarde depuis le profil', (tester) async {
    final source = ProgressStore();
    await source.finishSession(lessonId: 'm1l1', total: 10, good: 10, now: DateTime(2026, 3, 1));
    final code = source.exportCode();
    final store = ProgressStore();
    await tester.pumpWidget(wrap(const Scaffold(body: ProfileScreen()), store: store));
    await tester.scrollUntilVisible(find.text('Restaurer une sauvegarde'), 200);
    await tester.ensureVisible(find.text('Restaurer une sauvegarde'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restaurer une sauvegarde'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), code);
    await tester.tap(find.text('Restaurer'));
    await tester.pumpAndSettle();
    expect(store.xp, 120);
    expect(find.textContaining('Progression restaurée : 120 XP'), findsOneWidget);
  });

  testWidgets('les nouveaux outils sont accessibles depuis l\'onglet Outils', (tester) async {
    await tester.pumpWidget(ZeroFauteApp(store: ProgressStore(), settings: AppSettings(reminders: const NoopReminders())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Outils'));
    await tester.pumpAndSettle();
    for (final title in ['Assistant de relecture', 'Mes pièges', 'Exercices à volonté']) {
      await tester.scrollUntilVisible(find.text(title), 200, scrollable: find.byType(Scrollable).last);
      expect(find.text(title), findsOneWidget);
    }
  });
}
