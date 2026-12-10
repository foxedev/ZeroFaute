import 'package:flutter_test/flutter_test.dart';
import 'package:zero_faute/services/conjugator.dart';

void main() {
  test('verbe en -er régulier', () {
    final t = conjugate('chanter')!;
    expect(t.tenses['Présent'], ['je chante', 'tu chantes', 'il chante', 'nous chantons', 'vous chantez', 'ils chantent']);
    expect(t.tenses['Imparfait']![3], 'nous chantions');
    expect(t.tenses['Futur simple']![0], 'je chanterai');
    expect(t.tenses['Conditionnel présent']![2], 'il chanterait');
    expect(t.tenses['Passé composé']![0], "j'ai chanté");
    expect(t.tenses['Subjonctif présent']![0], 'que je chante');
    expect(t.tenses['Impératif (tu · nous · vous)'], ['chante', 'chantons', 'chantez']);
  });

  test('élision devant voyelle', () {
    final t = conjugate('aimer')!;
    expect(t.tenses['Présent']![0], "j'aime");
    expect(t.tenses['Subjonctif présent']![0], "que j'aime");
  });

  test('verbes en -ger et -cer', () {
    final m = conjugate('manger')!;
    expect(m.tenses['Présent']![3], 'nous mangeons');
    expect(m.tenses['Imparfait']![0], 'je mangeais');
    expect(m.tenses['Imparfait']![3], 'nous mangions');
    final c = conjugate('commencer')!;
    expect(c.tenses['Présent']![3], 'nous commençons');
    expect(c.tenses['Imparfait']![0], 'je commençais');
    expect(c.tenses['Imparfait']![4], 'vous commenciez');
  });

  test('verbes en -ier : double i', () {
    expect(conjugate('étudier')!.tenses['Imparfait']![3], 'nous étudiions');
  });

  test('verbe en -ir du 2e groupe', () {
    final t = conjugate('finir')!;
    expect(t.tenses['Présent']![3], 'nous finissons');
    expect(t.tenses['Imparfait']![5], 'ils finissaient');
    expect(t.tenses['Futur simple']![1], 'tu finiras');
    expect(t.tenses['Passé composé']![2], 'il a fini');
  });

  test('irréguliers', () {
    final e = conjugate('être')!;
    expect(e.tenses['Présent']![4], 'vous êtes');
    expect(e.tenses['Imparfait']![0], "j'étais");
    expect(e.tenses['Futur simple']![0], 'je serai');
    expect(e.tenses['Subjonctif présent']![2], "qu'il soit");
    expect(e.tenses['Impératif (tu · nous · vous)'], ['sois', 'soyons', 'soyez']);

    final a = conjugate('aller')!;
    expect(a.tenses['Futur simple']![0], "j'irai");
    expect(a.tenses['Conditionnel présent']![0], "j'irais");
    expect(a.tenses['Passé composé']![0], 'je suis allé');
    expect(a.tenses['Impératif (tu · nous · vous)']![0], 'va');

    expect(conjugate('pouvoir')!.tenses['Futur simple']![5], 'ils pourront');
    expect(conjugate('voir')!.tenses['Futur simple']![0], 'je verrai');
    expect(conjugate('prendre')!.tenses['Futur simple']![3], 'nous prendrons');
    expect(conjugate('faire')!.tenses['Présent']![4], 'vous faites');
    expect(conjugate('faire')!.tenses['Imparfait']![0], 'je faisais');
  });

  test('verbe inconnu ou invalide', () {
    expect(conjugate('xyz'), isNull);
    expect(conjugate(''), isNull);
    expect(conjugate('partir'), isNull);
  });

  test('avertissement pour les verbes à particularités', () {
    expect(conjugate('appeler')!.warning, isNotNull);
    expect(conjugate('chanter')!.warning, isNull);
  });
}
