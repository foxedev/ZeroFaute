import 'package:flutter_test/flutter_test.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/data/bank.dart';
import 'package:zero_faute/models/exercise.dart';
import 'package:zero_faute/services/rectifications.dart';

void main() {
  group('variantes d\'un mot', () {
    test('accent circonflexe facultatif sur i et u', () {
      expect(rectifiedVariants('connaître'), contains('connaitre'));
      expect(rectifiedVariants('maîtresse'), contains('maitresse'));
      expect(rectifiedVariants('goût'), contains('gout'));
      expect(rectifiedVariants('paraît'), contains('parait'));
      expect(rectifiedVariants('Île'), contains('Ile'));
      expect(rectifiedVariants('boîtes'), contains('boites'));
    });

    test('accent circonflexe conservé quand il distingue ou marque une terminaison', () {
      for (final w in ['dû', 'sûr', 'sûre', 'mûr', 'jeûne', 'croît', 'crû', 'fût', 'vînt', 'fîmes', 'vîtes', 'eûmes']) {
        expect(rectifiedVariants(w), isEmpty, reason: w);
      }
      // a, e, o gardent leur circonflexe.
      expect(rectifiedVariants('forêt'), isEmpty);
      expect(rectifiedVariants('tâche'), isEmpty);
      expect(rectifiedVariants('hôpital'), isEmpty);
    });

    test('futur et conditionnel des verbes comme céder', () {
      expect(rectifiedVariants('cédera'), contains('cèdera'));
      expect(rectifiedVariants('préférerais'), contains('préfèrerais'));
      expect(rectifiedVariants('célébrerons'), contains('célèbrerons'));
      expect(rectifiedVariants('protégeront'), contains('protègeront'));
      expect(rectifiedVariants('créerai'), isEmpty);
      expect(rectifiedVariants('opéra'), isEmpty);
    });

    test('liste de mots, élision, majuscule et mots composés', () {
      expect(rectifiedVariants('événement'), contains('évènement'));
      expect(rectifiedVariants("l'événement"), contains("l'évènement"));
      expect(rectifiedVariants('Oignon'), contains('Ognon'));
      expect(rectifiedVariants('week-end'), contains('weekend'));
      expect(rectifiedVariants('connaît-il'), contains('connait-il'));
      expect(rectifiedVariants('aiguë'), contains('aigüe'));
    });

    test('pas de variante inventée', () {
      for (final w in ['maison', 'chanter', 'sur', 'du', 'mur', 'jeune', 'croit']) {
        expect(rectifiedVariants(w), isEmpty, reason: w);
      }
    });
  });

  group('nombres', () {
    test('traits d\'union partout', () {
      expect(hyphenateNumerals('Il a vingt et un ans.'), 'Il a vingt-et-un ans.');
      expect(hyphenateNumerals('deux cents élèves'), 'deux-cents élèves');
      expect(hyphenateNumerals('trois mille deux cent vingt-deux euros'), 'trois-mille-deux-cent-vingt-deux euros');
      expect(hyphenateNumerals('soixante et onze'), 'soixante-et-onze');
      expect(hyphenateNumerals('un et un font deux'), 'un et un font deux');
      expect(hyphenateNumerals('six heures'), 'six heures');
    });
  });

  group('comparaison de réponses', () {
    test('graphies rectifiées acceptées', () {
      expect(isRectifiedSpelling('Il connaît la maîtresse.', 'Il connait la maitresse.'), isTrue);
      expect(isRectifiedSpelling("C'est un événement !", "C'est un évènement !"), isTrue);
      expect(isRectifiedSpelling('Elle a vingt et un ans.', 'Elle a vingt-et-un ans.'), isTrue);
      expect(isRectifiedSpelling('Il a mangé deux cents grammes.', 'Il a mangé deux-cents grammes.'), isTrue);
      // Mélange des deux graphies : admis aussi.
      expect(isRectifiedSpelling('Il connaît la maîtresse.', 'Il connait la maîtresse.'), isTrue);
    });

    test('fautes refusées', () {
      expect(isRectifiedSpelling('Il connaît la maîtresse.', 'Il connaît la maîtresse.'), isFalse);
      expect(isRectifiedSpelling('Il est sûr de lui.', 'Il est sur de lui.'), isFalse);
      expect(isRectifiedSpelling('Elle a vingt-deux ans.', 'Elle a vingt deux ans.'), isFalse);
      expect(isRectifiedSpelling('Il connaît la maîtresse.', 'Il connait la maitresse'), isFalse);
      expect(isRectifiedSpelling('Il connaît la maîtresse.', 'il connait la maitresse.'), isFalse);
      expect(isRectifiedSpelling('la forêt', 'la foret'), isFalse);
    });

    test('Exercise.matchText distingue exact, rectifié et faux', () {
      final ex = Exercise.dictation('Il connaît bien la forêt.', 'x');
      expect(ex.matchText('Il connaît bien la forêt.'), AnswerMatch.exact);
      expect(ex.matchText('Il connait bien la forêt.'), AnswerMatch.rectified);
      expect(ex.matchText('Il connait bien la foret.'), AnswerMatch.wrong);
      expect(ex.checkText('Il connait bien la forêt.'), isTrue);
      final typed = Exercise.typed('Le futur de céder : il ___', ['cédera'], 'x');
      expect(typed.matchText('cèdera'), AnswerMatch.rectified);
    });

    test('toutes les réponses écrites du contenu restent exactes', () {
      final all = [
        for (final m in curriculum)
          for (final l in m.lessons) ...l.exercises,
        ...bankAll,
      ].where((e) => e.type == ExerciseType.typed || e.type == ExerciseType.dictation || e.type == ExerciseType.copy);
      for (final e in all) {
        for (final a in e.answers) {
          expect(e.matchText(a), AnswerMatch.exact, reason: a);
        }
      }
    });
  });
}
