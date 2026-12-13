import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_faute/data/bank.dart';
import 'package:zero_faute/data/dictation_templates.dart';
import 'package:zero_faute/data/dictations.dart';
import 'package:zero_faute/main.dart';
import 'package:zero_faute/models/dictation.dart';
import 'package:zero_faute/models/dictation_template.dart';
import 'package:zero_faute/models/exercise.dart';
import 'package:zero_faute/screens/dictation_hub_screen.dart';
import 'package:zero_faute/screens/dictation_stats_screen.dart';
import 'package:zero_faute/screens/dictation_screen.dart';
import 'package:zero_faute/services/coach.dart';
import 'package:zero_faute/services/dictation.dart';
import 'package:zero_faute/services/dictation_player.dart';
import 'package:zero_faute/services/dictation_stats.dart';
import 'package:zero_faute/services/items.dart';
import 'package:zero_faute/services/progress.dart';
import 'package:zero_faute/services/settings.dart';
import 'package:zero_faute/services/speech.dart';

/// Synthèse vocale factice : note ce qui est lu, sans délai.
class FakeEngine implements SpeechEngine {
  FakeEngine({this.works = true});
  final bool works;
  final List<String> spoken = [];
  int stops = 0;

  @override
  Future<bool> speak(String text, {bool slow = false}) async {
    spoken.add(text);
    return works;
  }

  @override
  Future<void> stop() async => stops++;
}

int tokenIndex(Dictation d, String word, {int occurrence = 0}) {
  final tokens = tokenizeDictation(d.text);
  var seen = 0;
  for (var i = 0; i < tokens.length; i++) {
    if (tokens[i].text == word && seen++ == occurrence) return i;
  }
  throw StateError('$word absent de ${d.id}');
}

Future<DictationOutcome> record(ProgressStore s, String id, int fautes, {DateTime? now}) {
  final d = dictationById(id)!;
  return s.recordDictation(
    id: id,
    dictationLevelOfText: d.level,
    fautes: fautes,
    words: d.wordCount,
    passMark: passMarkFor(d.level),
    struggle: struggleFautes,
    passesToLevelUp: passesToLevelUp,
    strugglesToLevelDown: strugglesToLevelDown,
    startLevel: currentDictationLevel(s),
    maxLevel: dictationLevels.length,
    now: now,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('contenu des dictées', () {
    test('identifiants uniques, quatre niveaux remplis, du plus court au plus long', () {
      final ids = allDictations.map((d) => d.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(allDictations.length, greaterThanOrEqualTo(26));
      for (final l in dictationLevels) {
        expect(dictationsOfLevel(l.number).length, greaterThanOrEqualTo(5), reason: 'niveau ${l.number}');
      }
      double avg(int level) {
        final list = dictationsOfLevel(level);
        return list.map((d) => d.wordCount).reduce((a, b) => a + b) / list.length;
      }

      expect(avg(4), greaterThan(avg(1)));
      for (final d in dictationsOfLevel(4)) {
        expect(d.wordCount, greaterThanOrEqualTo(55), reason: d.id);
      }
    });

    test('chaque mot annoté existe dans le texte et renvoie à une leçon existante', () {
      for (final d in allDictations) {
        final words = tokenizeDictation(d.text).map((t) => t.text).toSet();
        expect(d.notes, isNotEmpty, reason: d.id);
        for (final e in d.notes.entries) {
          expect(words.contains(e.key), isTrue, reason: '${d.id} : « ${e.key} » absent du texte');
          expect(lessonById(e.value.lesson), isNotNull, reason: '${d.id} : leçon ${e.value.lesson}');
          expect(e.value.why, isNotEmpty);
        }
      }
    });

    test('textes propres : pas de chiffres, pas d\'espace double, ponctuation finale', () {
      for (final d in allDictations) {
        expect(RegExp(r'\d').hasMatch(d.text), isFalse, reason: d.id);
        expect(d.text.contains('  '), isFalse, reason: d.id);
        expect(RegExp(r'[.!?…]$').hasMatch(d.text), isTrue, reason: d.id);
        expect(correctDictation(d, d.text).fautes, 0, reason: d.id);
      }
    });

    test('les dictées longues de la banque reprennent les dix premières dictées', () {
      expect(bankLongDictations.length, classicDictations.length);
      for (var i = 0; i < classicDictations.length; i++) {
        expect(bankLongDictations[i].answers.first, classicDictations[i].text);
        expect(bankLongDictations[i].type, ExerciseType.dictation);
      }
    });
  });

  group('découpage et lecture', () {
    test('les espaces autour de la ponctuation sont ignorés', () {
      expect(dictationWords('Il vient .'), dictationWords('Il vient.'));
      expect(dictationWords('l’eau'), ['l\'eau']);
      expect(dictationWords(normalizeTyped('Bon... alors')), ['Bon', '…', 'alors']);
    });

    test('les groupes couvrent tout le texte, sans couper après un petit mot', () {
      for (final d in allDictations) {
        final segments = dictationSegments(d.text);
        final tokens = tokenizeDictation(d.text);
        expect(segments.first.firstToken, 0);
        expect(segments.last.lastToken, tokens.length - 1);
        for (var i = 0; i < segments.length; i++) {
          final s = segments[i];
          if (i > 0) expect(s.firstToken, segments[i - 1].lastToken + 1, reason: d.id);
          final words = tokenizeDictation(s.text).where((t) => !t.isPunctuation).toList();
          expect(words.length, inInclusiveRange(1, 8), reason: '${d.id} : ${s.text}');
          final last = tokens[s.lastToken];
          if (!last.isPunctuation) {
            expect(['le', 'la', 'les', 'de', 'des', 'que', 'avions', 'une'], isNot(contains(last.text.toLowerCase())),
                reason: '${d.id} : « ${s.text} »');
          }
        }
      }
      final voisins = dictationSegments(dictationById('voisins')!.text).map((s) => s.text);
      expect(voisins, contains('les voisins que nous avions invités'));
      expect(voisins.first, 'Hier soir,');
    });

    test('la ponctuation est dite à voix haute', () {
      expect(spokenForm('Hier soir,'), 'Hier soir virgule,');
      expect(spokenForm('Tu viens ?'), 'Tu viens point d\'interrogation,');
      expect(spokenForm('une violence inouïe :'), 'une violence inouïe deux-points,');
      expect(spokenForm('fin ;'), 'fin point-virgule,');
      expect(spokenForm('Hier soir,', punctuation: false), 'Hier soir,');
    });
  });

  group('correction', () {
    final voisins = dictationById('voisins')!;

    test('texte exact : zéro faute, texte corrigé identique', () {
      final c = correctDictation(voisins, voisins.text);
      expect(c.fautes, 0);
      expect(c.perfect, isTrue);
      expect(c.pieces.map((p) => '${p.space}${p.text}').join(), voisins.text);
      expect(c.mastered, isNotEmpty);
      expect(c.reviewKeys, isEmpty);
    });

    test('chaque faute est classée et expliquée', () {
      const typed = 'hier soir les voisin que nous avions invité sont arrivé en retard. Ils setaient trompé de rue et avaient du '
          'faire demi tour. Nous les avons acceuillis avec plaisir et la soirée s\'est prolongée jusqu\'a minuit';
      final c = correctDictation(voisins, typed);
      DictationError at(String word) => c.errors.firstWhere((e) => e.expected == word);
      expect(at('Hier').kind, DictationErrorKind.capital);
      expect(at('voisins').kind, DictationErrorKind.agreement);
      expect(at('invités').kind, DictationErrorKind.agreement);
      expect(at('invités').lesson, 'm7l3'); // note de la dictée
      expect(at('arrivés').lesson, 'm7l2');
      expect(at('dû').kind, DictationErrorKind.homophone);
      expect(at('demi-tour').kind, DictationErrorKind.hyphen);
      expect(at('jusqu\'à').kind, DictationErrorKind.accent);
      expect(at('accueillis').kind, DictationErrorKind.spelling);
      // La note parle d'accord, la faute est d'orthographe : leçon d'orthographe.
      expect(at('accueillis').lesson, 'm8l1');
      expect(at('accueillis').explanation, contains('ueil'));
      expect(c.errors.where((e) => e.kind == DictationErrorKind.punctuation).length, 3);
      expect(c.fautes, 13);
      expect(c.errorLessons, contains('m7l3'));
      expect(c.reviewKeys.length, lessThanOrEqualTo(maxReviewPerDictation));
      expect(c.reviewKeys.first, startsWith('dict:voisins#'));
    });

    test('mots oubliés et mots en trop', () {
      final text = voisins.text.replaceFirst('avec plaisir', 'avec grand plaisir').replaceFirst('en retard', 'retard');
      final c = correctDictation(voisins, text);
      expect(c.fautes, 2);
      expect(c.errors.map((e) => e.kind), containsAll([DictationErrorKind.missing, DictationErrorKind.extra]));
      expect(c.errors.firstWhere((e) => e.kind == DictationErrorKind.missing).expected, 'en');
      expect(c.pieces.where((p) => p.extra).single.text, 'grand');
    });

    test('ponctuation non dictée : signalée mais non comptée', () {
      final c = correctDictation(voisins, voisins.text.replaceAll(',', ''), countPunctuation: false);
      expect(c.errors, isNotEmpty);
      expect(c.fautes, 0);
    });

    test('graphies rectifiées acceptées (nombres, accents)', () {
      final phare = dictationById('phare')!;
      final c = correctDictation(phare, phare.text.replaceAll('cent vingt', 'cent-vingt'));
      expect(c.fautes, 0);
      expect(c.rectified, 1);
      final rentree = dictationById('rentree')!;
      final r = correctDictation(rentree, rentree.text.replaceAll('maîtresse', 'maitresse'));
      expect(r.fautes, 0);
      expect(r.rectified, 1);
    });

    test('homophones, accords et terminaisons reconnus sans note', () {
      final marche = dictationById('marche')!;
      final c = correctDictation(marche, marche.text.replaceFirst('va au marché', 'va au marcher').replaceFirst('porte', 'portes'));
      final m = c.errors.firstWhere((e) => e.expected == 'marché');
      expect(m.kind, DictationErrorKind.verbEnding);
      expect(m.lesson, 'm7l1');
      expect(c.errors.firstWhere((e) => e.expected == 'porte').kind, DictationErrorKind.agreement);
      final chat = dictationById('chat')!;
      final h = correctDictation(chat, chat.text.replaceFirst('notre balcon', 'notre balcons'));
      expect(h.errors.single.lesson, 'm4l1');
    });

    test('nombres écrits en chiffres : expliqué', () {
      final noel = dictationById('noel')!;
      final c = correctDictation(noel, noel.text.replaceFirst('quarante', '40'));
      expect(c.errors.single.explanation, contains('en lettres'));
    });
  });

  group('niveau adaptatif', () {
    test('niveau de départ conseillé par l\'examen blanc ou le diagnostic', () {
      final s = ProgressStore();
      expect(currentDictationLevel(s), 1);
      s.diagnostic = {'m1': 70, 'm2': 60};
      expect(suggestedDictationLevel(s), 2);
      s.examBest = 900;
      expect(suggestedDictationLevel(s), 3);
    });

    test('deux dictées réussies d\'affilée : niveau suivant', () async {
      final s = ProgressStore();
      final a = await record(s, 'marche', 1);
      expect(a.passed, isTrue);
      expect(a.levelUp, isFalse);
      expect(s.dictationLevel, 1);
      final b = await record(s, 'chat', 0);
      expect(b.levelUp, isTrue);
      expect(s.dictationLevel, 2);
      expect(s.dictationRecords['chat']!.best, 0);
      expect(s.lastDictationDay, isNotNull);
      expect(s.xp, greaterThan(0));
    });

    test('un échec remet la série à zéro ; deux dictées très difficiles font redescendre', () async {
      final s = ProgressStore()..dictationLevel = 2;
      await record(s, 'automne', 0);
      await record(s, 'relire', 3);
      expect(s.dictationPassStreak, 0);
      await record(s, 'ville', 7);
      expect(s.dictationLevel, 2);
      final o = await record(s, 'metro', 9);
      expect(o.levelDown, isTrue);
      expect(s.dictationLevel, 1);
    });

    test('réussir un texte plus difficile fait passer directement à son niveau', () async {
      final s = ProgressStore();
      final o = await record(s, 'orage', 2);
      expect(o.levelAfter, 4);
      expect(s.dictationLevel, 4);
    });

    test('pièges, carnet d\'erreurs, historique limité et sauvegarde', () async {
      final s = ProgressStore();
      final voisins = dictationById('voisins')!;
      final c = correctDictation(voisins, voisins.text.replaceFirst('invités', 'invité').replaceFirst('dû', 'du'));
      final o = await recordDictationResult(s, c);
      expect(o.reviewAdded, 2);
      expect(s.trapScores['m7l3'], greaterThanOrEqualTo(1));
      expect(s.trapScores['m8l3'], greaterThanOrEqualTo(1));
      final key = dictationReviewKey('voisins', tokenIndex(voisins, 'invités'));
      expect(s.mistakes.containsKey(key), isTrue);
      expect(s.dueKeys(), contains(key));
      for (var i = 0; i < dictationHistorySize + 5; i++) {
        await record(s, 'marche', 3);
      }
      expect(s.dictationHistory.length, dictationHistorySize);
      final copy = ProgressStore();
      expect(await copy.importCode(s.exportCode()), isTrue);
      expect(copy.dictationLevel, s.dictationLevel);
      expect(copy.dictationRecords['voisins']!.attempts, 1);
      expect(copy.dictationHistory.length, dictationHistorySize);
      await copy.reset();
      expect(copy.dictationHistory, isEmpty);
      expect(copy.dictationLevel, isNull);
    });

    test('dictée suivante : jamais faite d\'abord, jamais deux fois la même de suite', () async {
      final s = ProgressStore();
      final rng = Random(1);
      final first = nextDictation(s, rng: rng);
      expect(first.level, 1);
      await record(s, first.id, 3);
      final second = nextDictation(s, rng: rng);
      expect(second.id, isNot(first.id));
      expect(s.dictationRecords.containsKey(second.id), isFalse);
    });

    test('dictée ciblée : celle qui travaille le plus les pièges', () {
      final s = ProgressStore()..dictationLevel = 4;
      s.trapScores['m6l5'] = 5; // passé simple
      final d = nextDictation(s, targetTraps: true, rng: Random(2));
      final weight = d.notes.values.where((n) => n.lesson == 'm6l5').length;
      expect(weight, greaterThanOrEqualTo(3), reason: d.id);
    });

    test('message de progression', () async {
      final s = ProgressStore();
      expect(levelProgressMessage(s), contains('Niveau conseillé'));
      await record(s, 'marche', 0);
      expect(levelProgressMessage(s), contains('Encore 1 dictée réussie'));
    });
  });


  group('dictées générées', () {
    test('plus de 1 000 variantes, toutes valides et différentes', () {
      expect(generatedDictationCount, greaterThanOrEqualTo(1000));
      final texts = <String>{};
      for (final t in dictationTemplates) {
        for (var v = 0; v < t.variantCount; v++) {
          final d = t.build(v);
          texts.add(d.text);
          expect(d.id, t.variantId(v));
          expect(d.level, t.level);
          expect(RegExp(r'[\[\]{}@#|]').hasMatch(d.text), isFalse, reason: d.id);
          expect(d.text.contains('  '), isFalse, reason: d.id);
          expect(RegExp(r'\d').hasMatch(d.text), isFalse, reason: d.id);
          expect(d.text[0], d.text[0].toUpperCase(), reason: d.id);
          expect(RegExp(r'[.!?…]$').hasMatch(d.text), isTrue, reason: d.id);
          final words = tokenizeDictation(d.text).map((x) => x.text).toSet();
          for (final e in d.notes.entries) {
            expect(words.contains(e.key), isTrue, reason: '${d.id} : « ${e.key} »');
            expect(lessonById(e.value.lesson), isNotNull, reason: '${d.id} : ${e.value.lesson}');
            expect(e.value.why.contains('{'), isFalse, reason: '${d.id} : ${e.value.why}');
          }
          expect(d.notes.length, greaterThanOrEqualTo(5), reason: d.id);
        }
      }
      expect(texts.length, generatedDictationCount);
      for (final l in dictationLevels) {
        expect(templatesOfLevel(l.number), isNotEmpty, reason: 'niveau ${l.number}');
      }
      expect(dictationTemplates.map((t) => t.id).toSet().length, dictationTemplates.length);
    });

    test('les accords suivent le sujet et sont expliqués', () {
      final t = templateById('vacances')!;
      // Variante 0 : « le voisin » ; on cherche celle avec « mes cousines ».
      final fem = [for (var v = 0; v < t.variantCount; v++) t.build(v)].firstWhere((d) => d.text.contains('mes cousines'));
      final masc = t.build(0);
      expect(masc.text, contains('le voisin est parti'));
      expect(masc.noteFor('parti')!.why, contains('masculin singulier'));
      expect(fem.text, anyOf(contains('mes cousines sont parties'), contains('mes cousines sont allées')));
      final fautes = correctDictation(fem, fem.text.replaceFirst('sont parties', 'sont partis').replaceFirst('sont allées', 'sont allés'));
      expect(fautes.fautes, 1);
      expect(fautes.errors.single.lesson, 'm7l2');
      expect(fautes.errors.single.explanation, contains('féminin pluriel'));
    });

    test('identifiants : retrouvés, et refusés s\'ils sont invalides', () {
      final t = dictationTemplates.first;
      expect(dictationById(t.variantId(5))!.text, t.build(5).text);
      expect(dictationById('g:inconnu:1'), isNull);
      expect(dictationById('g:${t.id}:${t.variantCount}'), isNull);
      expect(dictationById('g:${t.id}:x'), isNull);
      expect(templateOf(t.variantId(3)), same(t));
      expect(templateOf('voisins'), isNull);
    });

    test('une variante ratée revient en révision', () {
      final d = dictationTemplates.first.build(0);
      final c = correctDictation(d, d.text.replaceFirst('attend', 'attends'));
      final key = c.reviewKeys.single;
      expect(itemForKey(key)!.exercise.answers.first, contains('attend'));
      expect(labelForKey(key), contains(d.title));
    });

    test('une fois les textes rédigés faits, place aux variantes du même niveau', () async {
      final s = ProgressStore();
      for (final d in dictationsOfLevel(1)) {
        await record(s, d.id, 3);
      }
      final next = nextDictation(s, rng: Random(3));
      expect(next.id, startsWith(generatedPrefix));
      expect(next.level, 1);
      await record(s, next.id, 3);
      final again = nextDictation(s, rng: Random(4));
      expect(templateOf(again.id), isNot(same(templateOf(next.id))));
    });
  });

  group('mes progrès', () {
    Future<void> addAttempt(ProgressStore s, String id, int fautes, {Map<String, int> kinds = const {}, List<String> lessons = const []}) async {
      final d = dictationById(id)!;
      await s.recordDictation(
        id: id,
        dictationLevelOfText: d.level,
        fautes: fautes,
        words: 50,
        passMark: passMarkFor(d.level),
        struggle: struggleFautes,
        passesToLevelUp: passesToLevelUp,
        strugglesToLevelDown: strugglesToLevelDown,
        startLevel: currentDictationLevel(s),
        maxLevel: dictationLevels.length,
        errorKinds: kinds,
        errorLessons: lessons,
      );
    }

    test('évolution, types de fautes et règles à revoir', () async {
      final s = ProgressStore();
      for (var i = 0; i < 5; i++) {
        await addAttempt(s, 'marche', 4, kinds: {'agreement': 3, 'accent': 1}, lessons: ['m4l2', 'm4l2', 'm7l2', 'm1l1']);
      }
      for (var i = 0; i < 5; i++) {
        await addAttempt(s, 'chat', i.isEven ? 1 : 0, kinds: i.isEven ? {'agreement': 1} : {}, lessons: i.isEven ? ['m4l2'] : []);
      }
      final st = DictationStats(s);
      expect(st.total, 10);
      expect(st.perfectCount, 2);
      expect(st.recentRate(), closeTo(1.2, 0.001)); // 3 fautes sur 5 × 50 mots
      expect(st.previousRate(), closeTo(8, 0.001));
      expect(st.trendPercent(), -85);
      final trends = st.kindTrends();
      expect(trends.first.kind, DictationErrorKind.agreement);
      expect(trends.first.before, 3);
      expect(trends.first.now, closeTo(0.6, 0.001));
      expect(st.topLessons().first.key, 'm4l2');
      // Sauvegarde : le détail survit au code de sauvegarde.
      final copy = ProgressStore();
      expect(await copy.importCode(s.exportCode()), isTrue);
      expect(copy.dictationHistory.first.kinds, {'agreement': 3, 'accent': 1});
      expect(copy.dictationHistory.first.lessons['m4l2'], 2);
    });

    test('peu de dictées : pas encore d\'évolution', () async {
      final s = ProgressStore();
      await addAttempt(s, 'marche', 2, kinds: {'agreement': 2});
      final st = DictationStats(s);
      expect(st.trendPercent(), isNull);
      expect(st.kindTrends(), isEmpty);
      expect(st.kindTotals()[DictationErrorKind.agreement], 2);
    });

    testWidgets('écran des progrès', (tester) async {
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final s = ProgressStore();
      for (var i = 0; i < 12; i++) {
        await addAttempt(s, 'marche', i < 6 ? 3 : 0, kinds: i < 6 ? {'agreement': 3} : {}, lessons: i < 6 ? ['m7l3'] : []);
      }
      await tester.pumpWidget(SettingsScope(
        settings: AppSettings(),
        child: ProgressScope(store: s, child: const MaterialApp(home: DictationStatsScreen())),
      ));
      expect(find.text('12'), findsWidgets);
      expect(find.textContaining('En progrès'), findsOneWidget);
      expect(find.text('Accord'), findsOneWidget);
      expect(find.text(lessonById('m7l3')!.title), findsOneWidget);
      expect(find.byType(Tooltip), findsNWidgets(12));
    });
  });

  group('révision des mots ratés', () {
    test('une clé de dictée redonne le groupe de mots à réécrire', () {
      final voisins = dictationById('voisins')!;
      final key = dictationReviewKey('voisins', tokenIndex(voisins, 'invités'));
      final item = itemForKey(key)!;
      expect(item.exercise.type, ExerciseType.dictation);
      expect(item.exercise.answers.first, contains('invités'));
      expect(item.exercise.answers.first, isNot(endsWith(',')));
      expect(item.exercise.explanation, contains('COD'));
      expect(topicForKey(key), 'm7l3');
      expect(labelForKey(key), contains('Les voisins en retard'));
      expect(ProgressStore.defaultTopic(key), isNull);
      expect(itemForKey('dict:inconnue#3'), isNull);
      expect(itemForKey('dict:voisins#999'), isNull);
    });
  });

  group('lecteur de dictée', () {
    test('première lecture, groupes lus deux fois avec la ponctuation, relecture', () async {
      final engine = FakeEngine();
      final d = dictationById('marche')!;
      final p = DictationPlayer(text: d.text, engine: engine, wait: (_) async {});
      p.start();
      await pumpEventQueue();
      expect(p.phase, DictationPhase.review);
      expect(engine.spoken.first, d.text);
      expect(engine.spoken.last, d.text);
      expect(engine.spoken.length, 2 + 2 * p.segments.length);
      expect(engine.spoken[1], 'Le samedi matin virgule,');
      expect(engine.spoken[2], engine.spoken[1]);
      p.dispose();
    });

    test('sans répétition ni ponctuation ; pause, reprise et saut', () async {
      final engine = FakeEngine();
      final d = dictationById('marche')!;
      final gate = Completer<void>();
      final p = DictationPlayer(
        text: d.text,
        engine: engine,
        repeat: false,
        punctuation: false,
        wait: (_) => gate.future,
      );
      p.start(intro: false);
      await pumpEventQueue();
      expect(p.phase, DictationPhase.dictating);
      expect(engine.spoken, ['Le samedi matin,']);
      p.pause();
      expect(p.paused, isTrue);
      p.next();
      await pumpEventQueue();
      expect(p.index, 1);
      expect(engine.spoken.last, p.segments[1].text);
      p.repeatSegment();
      await pumpEventQueue();
      expect(engine.spoken.last, p.segments[1].text);
      p.finish();
      expect(p.phase, DictationPhase.review);
      p.dispose();
    });

    test('la pause d\'écriture se prolonge tant que l\'on tape', () async {
      var clock = DateTime(2026);
      var waited = Duration.zero;
      var typed = false;
      late final DictationPlayer p;
      p = DictationPlayer(
        text: 'Le chat dort.',
        engine: FakeEngine(),
        repeat: false,
        wait: (d) async {
          clock = clock.add(d);
          waited += d;
          // L'utilisateur tape encore à la fin du temps prévu.
          if (!typed && d >= const Duration(seconds: 1)) {
            typed = true;
            p.noteTyping();
          }
        },
        now: () => clock,
      );
      p.start(intro: false);
      await pumpEventQueue();
      expect(p.phase, DictationPhase.review);
      final planned = p.writingTime(p.segments.first);
      expect(planned, greaterThan(const Duration(seconds: 1)));
      // Pause prévue + au moins 1,5 s sans frappe + pause avant la relecture.
      expect(waited, greaterThanOrEqualTo(planned + DictationPlayer.typingIdle));
      expect(waited, lessThan(planned + DictationPlayer.maxExtension + const Duration(seconds: 2)));
      p.dispose();
    });

    test('synthèse vocale indisponible : la dictée se met en pause', () async {
      final p = DictationPlayer(text: 'Le chat dort.', engine: FakeEngine(works: false), wait: (_) async {});
      p.start();
      await pumpEventQueue();
      expect(p.unavailable, isTrue);
      expect(p.paused, isTrue);
      p.dispose();
    });
  });

  group('coach', () {
    test('propose une dictée tous les deux jours', () async {
      final s = ProgressStore();
      final now = DateTime(2026, 12, 12, 10);
      expect(recommend(s, now: now).map((r) => r.kind), contains(RecKind.dictation));
      await record(s, 'marche', 0, now: now);
      expect(recommend(s, now: now).map((r) => r.kind), isNot(contains(RecKind.dictation)));
      expect(recommend(s, now: now.add(const Duration(days: 2))).map((r) => r.kind), contains(RecKind.dictation));
    });
  });

  group('écrans', () {
    Widget wrap(Widget child, {ProgressStore? store, AppSettings? settings}) => SettingsScope(
          settings: settings ?? AppSettings(),
          child: ProgressScope(store: store ?? ProgressStore(), child: MaterialApp(home: child)),
        );

    void tall(WidgetTester tester) {
      tester.view.physicalSize = const Size(900, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    // Les pauses ne se terminent jamais : la dictée reste à l'étape en cours.
    Future<void> never(Duration _) => Completer<void>().future;

    testWidgets('écrire la dictée puis obtenir la correction détaillée', (tester) async {
      tall(tester);
      final store = ProgressStore();
      final engine = FakeEngine();
      final d = dictationById('chat')!;
      await tester.pumpWidget(wrap(DictationScreen(dictation: d, engine: engine, wait: never), store: store));
      await tester.tap(find.text('Commencer la dictée'));
      await tester.pump();
      expect(engine.spoken.first, d.text);
      expect(find.textContaining('Première lecture'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('dictation-field')), d.text.replaceFirst('verts', 'vert'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('dictation-correct')));
      await tester.pumpAndSettle();
      expect(find.text('1 faute sur ${d.wordCount} mots'), findsOneWidget);
      expect(find.text('« vert » → « verts »'), findsOneWidget);
      expect(find.textContaining('Revoir :'), findsWidgets);
      expect(store.dictationRecords['chat']!.best, 1);
      await tester.tap(find.byKey(const Key('dictation-next')));
      await tester.pumpAndSettle();
      expect(find.text('Commencer la dictée'), findsOneWidget);
    });

    testWidgets('zéro faute', (tester) async {
      tall(tester);
      final d = dictationById('jardin')!;
      await tester.pumpWidget(wrap(DictationScreen(dictation: d, engine: FakeEngine(), wait: never)));
      await tester.enterText(find.byKey(const Key('dictation-field')), d.text);
      await tester.pump();
      await tester.tap(find.byKey(const Key('dictation-correct')));
      await tester.pumpAndSettle();
      expect(find.text('Zéro faute !'), findsOneWidget);
    });

    testWidgets('accueil : niveau, réglages et dictée adaptée', (tester) async {
      tall(tester);
      final settings = AppSettings();
      await tester.pumpWidget(wrap(DictationHubScreen(engine: FakeEngine(), wait: never), settings: settings));
      expect(find.text('Niveau 1 — Fondations'), findsWidgets);
      expect(find.byKey(const Key('dictation-stats')), findsNothing);
      expect(find.textContaining('variantes générées'), findsOneWidget);
      await tester.tap(find.text('Lent'));
      await tester.pump();
      expect(settings.dictationPace, DictationPace.slow);
      await tester.tap(find.text('Dicter la ponctuation'));
      await tester.pump();
      expect(settings.dictationPunctuation, isFalse);
      await tester.tap(find.byKey(const Key('dictation-adapted')));
      await tester.pumpAndSettle();
      expect(find.text('Commencer la dictée'), findsOneWidget);
      expect(find.textContaining('Niveau 1 · Fondations'), findsOneWidget);
    });
  });
}
