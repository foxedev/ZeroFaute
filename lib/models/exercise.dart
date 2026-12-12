import '../services/rectifications.dart';

/// Les 8 types d'exercices proposés par l'application.
enum ExerciseType {
  qcm('QCM'),
  gap('Texte à trous'),
  typed('Écrire la réponse'),
  findError('Trouver la faute'),
  order('Remettre dans l\'ordre'),
  trueFalse('Vrai ou faux'),
  match('Associer'),
  dictation('Dictée'),
  spot('Repérer les fautes'),
  copy('Copie de mémoire');

  const ExerciseType(this.label);
  final String label;
}

/// Résultat de la comparaison d'une réponse écrite.
enum AnswerMatch {
  /// Exactement la réponse attendue.
  exact,

  /// La réponse attendue, écrite avec une ou des graphies rectifiées (1990).
  rectified,

  /// Une autre réponse.
  wrong,
}

/// Normalise un texte pour comparer une réponse saisie.
/// Les accents et la casse des lettres sont conservés (ils font partie de
/// l'orthographe) ; seuls les espaces et les apostrophes sont harmonisés.
String normalizeAnswer(String s) {
  return s
      .replaceAll('’', "'")
      .replaceAll(' ', ' ')
      .replaceAll(' ', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

class Exercise {
  const Exercise._({
    required this.type,
    required this.prompt,
    required this.explanation,
    this.options = const [],
    this.answers = const [],
    this.correctIndex = 0,
    this.truth = true,
    this.wrongIndexes = const [],
  });

  final ExerciseType type;

  /// Consigne ou phrase de l'exercice (« ___ » marque le trou).
  final String prompt;
  final String explanation;

  /// Choix possibles (QCM, texte à trous) ou mots (ordre, trouver la faute).
  final List<String> options;

  /// Réponses acceptées (saisie), ou paires « gauche|droite » (associer).
  final List<String> answers;
  final int correctIndex;
  final bool truth;

  /// Positions des mots fautifs (type [spot]) ; vide = phrase correcte.
  final List<int> wrongIndexes;

  /// QCM : une question, plusieurs choix, un seul correct.
  factory Exercise.qcm(
          String question, List<String> options, int correct, String why) =>
      Exercise._(
          type: ExerciseType.qcm,
          prompt: question,
          options: options,
          correctIndex: correct,
          explanation: why);

  /// Texte à trous : choisir le mot qui complète « ___ ».
  factory Exercise.gap(
          String sentence, List<String> options, int correct, String why) =>
      Exercise._(
          type: ExerciseType.gap,
          prompt: sentence,
          options: options,
          correctIndex: correct,
          explanation: why);

  /// Saisie libre : écrire le mot ou la forme correcte.
  factory Exercise.typed(String sentence, List<String> accepted, String why) =>
      Exercise._(
          type: ExerciseType.typed,
          prompt: sentence,
          answers: accepted,
          explanation: why);

  /// Trouver la faute : toucher le mot erroné dans la phrase.
  /// [wrongIndex] est la position du mot fautif (les mots sont séparés par
  /// des espaces).
  factory Exercise.findError(
          String sentence, int wrongIndex, String correction, String why) =>
      Exercise._(
          type: ExerciseType.findError,
          prompt: sentence,
          options: sentence.split(' '),
          correctIndex: wrongIndex,
          answers: [correction],
          explanation: why);

  /// Remettre les mots dans l'ordre ; [words] est la bonne phrase.
  factory Exercise.order(List<String> words, String why) => Exercise._(
      type: ExerciseType.order,
      prompt: 'Remettez les mots dans l\'ordre.',
      options: words,
      explanation: why);

  /// Vrai ou faux : juger une affirmation.
  factory Exercise.trueFalse(String statement, bool isTrue, String why) =>
      Exercise._(
          type: ExerciseType.trueFalse,
          prompt: statement,
          truth: isTrue,
          explanation: why);

  /// Associer : paires « gauche|droite ».
  factory Exercise.match(String instruction, List<String> pairs, String why) =>
      Exercise._(
          type: ExerciseType.match,
          prompt: instruction,
          answers: pairs,
          explanation: why);

  /// Repérer 0 à 3 fautes dans une phrase (format des examens d'orthographe).
  /// Syntaxe : les mots fautifs s'écrivent `{faute|correction}` dans [marked].
  /// Exemple : `Les enfants {son|sont} partis.`
  factory Exercise.spotMarked(String marked, String why) {
    final wrongIdx = <int>[];
    final fixes = <String>[];
    final words = <String>[];
    final re = RegExp(r'\{([^|}]+)\|([^}]+)\}');
    final tokens = marked.split(' ');
    for (var i = 0; i < tokens.length; i++) {
      final m = re.firstMatch(tokens[i]);
      if (m == null) {
        words.add(tokens[i]);
        continue;
      }
      wrongIdx.add(i);
      fixes.add('${m[1]} → ${m[2]}');
      words.add(tokens[i].replaceAllMapped(re, (x) => x[1]!));
    }
    return Exercise._(
      type: ExerciseType.spot,
      prompt: 'Touchez les mots fautifs (il peut y en avoir 0, 1, 2 ou 3).',
      options: words,
      answers: fixes,
      wrongIndexes: wrongIdx,
      explanation: why,
    );
  }

  /// Copie de mémoire : lire la phrase, la masquer, puis la réécrire sans faute.
  factory Exercise.copy(String text, String why) => Exercise._(
      type: ExerciseType.copy,
      prompt: 'Lisez attentivement la phrase, puis réécrivez-la de mémoire.',
      answers: [text],
      explanation: why);

  /// Dictée : la phrase est lue à voix haute, il faut l'écrire sans faute.
  /// [long] : texte de plusieurs phrases, écouté phrase par phrase.
  factory Exercise.dictation(String text, String why, {bool long = false}) => Exercise._(
      type: ExerciseType.dictation,
      prompt: long
          ? 'Écoutez le texte phrase par phrase, puis écrivez-le sans faute.'
          : 'Écoutez la phrase puis écrivez-la sans faute.',
      answers: [text],
      explanation: why);

  /// Bonne réponse affichée à l'utilisateur après correction.
  String get correctAnswerText {
    switch (type) {
      case ExerciseType.qcm:
      case ExerciseType.gap:
        return options[correctIndex];
      case ExerciseType.typed:
      case ExerciseType.dictation:
      case ExerciseType.copy:
        return answers.first;
      case ExerciseType.spot:
        return wrongIndexes.isEmpty ? 'Aucune faute : la phrase est correcte.' : answers.join('\n');
      case ExerciseType.findError:
        return '${options[correctIndex]} → ${answers.first}';
      case ExerciseType.order:
        return options.join(' ');
      case ExerciseType.trueFalse:
        return truth ? 'Vrai' : 'Faux';
      case ExerciseType.match:
        return answers.map((p) => p.replaceFirst('|', ' → ')).join('\n');
    }
  }

  /// Vérifie une saisie texte (types [typed], [dictation] et [copy]).
  /// Les graphies rectifiées de 1990 sont acceptées.
  bool checkText(String input) => matchText(input) != AnswerMatch.wrong;

  /// Compare une saisie texte aux réponses attendues.
  AnswerMatch matchText(String input) {
    final n = normalizeAnswer(input);
    if (answers.any((a) => normalizeAnswer(a) == n)) return AnswerMatch.exact;
    if (answers.any((a) => isRectifiedSpelling(normalizeAnswer(a), n))) {
      return AnswerMatch.rectified;
    }
    return AnswerMatch.wrong;
  }
}
