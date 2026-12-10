import 'package:flutter_test/flutter_test.dart';
import 'package:zero_faute/services/text_checker.dart';

List<String> suggestions(String text) => checkText(text).map((i) => i.suggestion).toList();

void main() {
  test('un texte correct ne déclenche rien', () {
    const ok = 'Bonjour Madame, je vous écris pour confirmer notre rendez-vous de demain à midi. Cordialement.';
    expect(checkText(ok), isEmpty);
  });

  test('locutions fautives', () {
    expect(suggestions('Je voulais dire sa va bien.'), contains('ça va'));
    expect(suggestions('Il faut pallier à ce problème.'), contains('pallier'));
    expect(suggestions('Il est monté en haut.'), contains('monté'));
    expect(suggestions('Il faut monter en haut.'), contains('monter'));
    expect(suggestions('Ils sortent dehors.'), contains('sortent'));
    expect(suggestions('Quelque soit ton choix.'), contains('Quel que soit'));
    expect(suggestions('Peu importe, quelque soit ton choix.'), contains('quel que soit'));
    expect(suggestions('Il est tout a fait prêt.'), contains('tout à fait'));
    expect(suggestions('Quand à moi, je reste.'), contains('Quant à'));
    expect(suggestions('Tous le monde est là.'), contains('Tout le monde'));
  });

  test('la casse initiale est conservée', () {
    expect(suggestions('Sa va bien ?'), contains('Ça va'));
  });

  test('accents oubliés', () {
    expect(suggestions('Il est deja tres tard.'), containsAll(['déjà', 'très']));
    expect(suggestions('Apres la pluie, le beau temps.'), contains('Après'));
    expect(suggestions('Ca marche !'), contains('Ça'));
  });

  test('ils / elles avec un verbe au singulier', () {
    expect(suggestions('Ils est partis.'), contains('Ils sont'));
    expect(suggestions('Elles a mangé.'), contains('Elles ont'));
    expect(suggestions('Ils on faim.'), contains('Ils ont'));
    expect(suggestions('Elles son là.'), contains('Elles sont'));
  });

  test('infinitif et participe confondus', () {
    expect(suggestions('Il a manger une pomme.'), contains('a mangé'));
    expect(suggestions('Il faut mangé des légumes.'), contains('faut manger'));
    expect(checkText('Il est premier de la classe.'), isEmpty);
    expect(checkText('Le café est prêt pour l\'été.'), isEmpty);
  });

  test('typographie', () {
    expect(suggestions('Bonjour  tout le monde.'), contains(' '));
    expect(checkText('Bonjour , ça va ?').any((i) => i.message.contains('espace avant une virgule')), isTrue);
    expect(checkText('Vraiment?').any((i) => i.suggestion == ' ?'), isTrue);
    expect(checkText('Il arrive,puis il part.').any((i) => i.message.contains('après la virgule')), isTrue);
    expect(checkText('Il pleut. il reste.').any((i) => i.message.contains('majuscule')), isTrue);
    // Heures et adresses ne sont pas des erreurs.
    expect(checkText('Rendez-vous à 10:30 sur https://exemple.fr/page?x=1.'), isEmpty);
  });

  test('mots répétés', () {
    expect(checkText('Je vais vais au marché.').any((i) => i.message.contains('répété')), isTrue);
    expect(checkText('Nous nous aimons bien.'), isEmpty);
  });

  test('application des corrections', () {
    const text = 'Il faut pallier à ce probleme, sa va de soi.';
    final fixed = applyAllCertain(text, checkText(text));
    expect(fixed, contains('pallier ce problème'));
    expect(fixed, contains('ça va'));
    expect(checkText(fixed).where((i) => i.certain), isEmpty);
  });

  test('statistiques', () {
    final s = computeStats('Un deux trois. Quatre cinq ?');
    expect(s.words, 5);
    expect(s.sentences, 2);
    expect(s.longestSentence, 3);
  });

  test('phrase trop longue signalée', () {
    final long = '${List.filled(45, 'mot').join(' ')}.';
    expect(checkText(long).any((i) => i.kind == IssueKind.style && i.message.contains('Phrase de 45 mots')), isTrue);
  });
}
