/// Une règle attachée à un mot piège d'une dictée.
class DictationNote {
  const DictationNote(this.lesson, this.why);

  /// Leçon du parcours (identifiant, ex. « m7l3 »).
  final String lesson;

  /// Explication courte, affichée à la correction.
  final String why;
}

/// Une dictée complète, lue groupe par groupe comme en classe.
class Dictation {
  const Dictation({
    required this.id,
    required this.level,
    required this.title,
    required this.text,
    this.notes = const {},
    this.summary,
  });

  /// Identifiant stable (sert de clé à la progression : ne pas le changer).
  final String id;

  /// 1 Fondations, 2 Intermédiaire, 3 Avancé, 4 Expert.
  final int level;
  final String title;
  final String text;

  /// Mot piège (tel qu'il est écrit dans le texte) → règle.
  final Map<String, DictationNote> notes;

  /// Résumé des difficultés (utilisé hors du mode dictée).
  final String? summary;

  int get wordCount => text.split(RegExp(r'\s+')).where((w) => RegExp(r'\p{L}', unicode: true).hasMatch(w)).length;

  /// Note attachée à [word] (sans ponctuation), en ignorant la majuscule initiale.
  DictationNote? noteFor(String word) {
    final n = notes[word];
    if (n != null || word.isEmpty) return n;
    return notes[word[0].toLowerCase() + word.substring(1)] ?? notes[word[0].toUpperCase() + word.substring(1)];
  }

  /// Leçons travaillées par cette dictée.
  Set<String> get lessons => {for (final n in notes.values) n.lesson};
}

/// Les niveaux de dictée.
class DictationLevel {
  const DictationLevel(this.number, this.name, this.description);
  final int number;
  final String name;
  final String description;
}

const List<DictationLevel> dictationLevels = [
  DictationLevel(1, 'Fondations', 'Phrases courtes au présent et au passé composé : homophones de base, pluriels, accents.'),
  DictationLevel(2, 'Intermédiaire', 'Imparfait, futur, participe passé avec être, accords dans le groupe nominal.'),
  DictationLevel(3, 'Avancé', 'Participe passé avec avoir et pronominaux, subjonctif, quel que, quoique, tout.'),
  DictationLevel(4, 'Expert', 'Passé simple, participe suivi d\'un infinitif, couleurs, nombres, demi, se succéder…'),
];

DictationLevel dictationLevel(int n) => dictationLevels[(n - 1).clamp(0, dictationLevels.length - 1)];
