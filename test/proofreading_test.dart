import 'package:flutter_test/flutter_test.dart';
import 'package:zero_faute/data/curriculum.dart';
import 'package:zero_faute/services/proofreading.dart';

List<String> marked(String pass, String text) {
  final p = proofPasses.firstWhere((p) => p.id == pass);
  return [for (final (s, e) in p.highlights(text)) text.substring(s, e)];
}

void main() {
  test('toutes les passes ont un titre, un réflexe et des leçons existantes', () {
    final ids = allLessons.map((l) => l.id).toSet();
    for (final p in proofPasses) {
      expect(p.title, isNotEmpty);
      expect(p.reflex, isNotEmpty);
      expect(ids.containsAll(p.lessons), isTrue, reason: p.id);
      expect(() => p.highlights('Texte de test : il a été là, à midi.'), returnsNormally);
    }
  });

  test('chaque leçon du parcours (hors rédaction) est couverte par une passe', () {
    final covered = {for (final p in proofPasses) ...p.lessons};
    for (final l in allLessons.where((l) => !l.id.startsWith('m11') || l.id == 'm11l3')) {
      expect(covered, contains(l.id), reason: l.id);
    }
  });

  test('surlignages', () {
    expect(marked('a', 'Il a rendez-vous à midi, à la gare.'), ['a', 'à', 'à']);
    expect(marked('a', 'La table a été déplacée.'), ['a'], reason: 'pas les « a » dans les mots');
    expect(marked('er', 'Il faut manger. Vous mangez. J\'ai mangé.'), ['manger', 'mangez', 'mangé']);
    expect(marked('participes', 'Elles sont parties. Il a déjà fini.'), ['sont parties', 'a déjà fini']);
    expect(marked('pluriels', 'Les robes rouges sont là.'), ['Les robes rouges']);
    expect(marked('petits-mots', 'C\'est ce qu\'elle veut.'), ['C\'est', 'ce', 'qu\'elle']);
    expect(marked('ponctuation', 'Bonjour. comment vas-tu ?'), ['c', '?']);
    expect(marked('ant', 'Des journées fatigantes, en négligeant le reste. Avant tout.'), ['fatigantes', 'négligeant']);
    expect(marked('negation', 'On a pas compris.'), ['On', 'pas']);
    expect(marked('majuscules', 'Le 3 Mai, M. Dupont lit la 2ème page, etc.'), ['Le', '3', 'Mai', 'M', 'Dupont', '2ème', 'etc.']);
    expect(marked('majuscules', 'Prix : 1 250,50 € à la SNCF.'), ['Prix', '1 250,50', 'SNCF']);
    expect(marked('majuscules', 'rien à signaler'), isEmpty);
    expect(proofPasses.firstWhere((p) => p.id == 'rebours').highlights('Texte.'), isEmpty);
  });

  test('ordre : pièges d\'abord, lecture à rebours en dernier', () {
    final passes = orderedPasses(['m7l2', 'm2l1']);
    expect(passes.first.id, 'participes');
    expect(passes[1].id, 'a');
    expect(passes.last.id, 'rebours');
    expect(passes.length, proofPasses.length);
    expect(orderedPasses(const []).map((p) => p.id), proofPasses.map((p) => p.id));
  });

  test('découpage en phrases', () {
    expect(sentencesOf('Bonjour. Comment vas-tu ? Très bien !\nMerci'),
        ['Bonjour.', 'Comment vas-tu ?', 'Très bien !', 'Merci']);
  });
}
