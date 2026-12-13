import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Intervalles de révision (en jours) de la méthode de Leitner, par « boîte ».
const List<int> leitnerIntervals = [0, 1, 3, 7, 14, 30];

class LeitnerEntry {
  LeitnerEntry({required this.box, required this.due});
  int box;
  DateTime due;

  Map<String, dynamic> toJson() => {'b': box, 'd': due.toIso8601String()};
  factory LeitnerEntry.fromJson(Map<String, dynamic> j) =>
      LeitnerEntry(box: j['b'] as int, due: DateTime.parse(j['d'] as String));
}

class HeroLevel {
  const HeroLevel(this.title, this.minXp);
  final String title;
  final int minXp;
}

const List<HeroLevel> heroLevels = [
  HeroLevel('Curieux', 0),
  HeroLevel('Apprenti', 100),
  HeroLevel('Autonome', 300),
  HeroLevel('Confirmé', 700),
  HeroLevel('Expert', 1200),
  HeroLevel('Héros de la plume', 2000),
];

HeroLevel levelFor(int xp) {
  var current = heroLevels.first;
  for (final l in heroLevels) {
    if (xp >= l.minXp) current = l;
  }
  return current;
}

HeroLevel? nextLevel(int xp) {
  for (final l in heroLevels) {
    if (l.minXp > xp) return l;
  }
  return null;
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Calcule la nouvelle série de jours consécutifs.
int nextStreak({required String? lastDay, required String today, required int streak}) {
  if (lastDay == null) return 1;
  if (lastDay == today) return streak == 0 ? 1 : streak;
  final diff = DateTime.parse(today).difference(DateTime.parse(lastDay)).inDays;
  return diff == 1 ? streak + 1 : 1;
}

/// Résultats d'une dictée (mode oral).
class DictationRecord {
  DictationRecord({required this.best, required this.last, required this.attempts, required this.lastDay});

  /// Moins de fautes obtenues.
  int best;
  int last;
  int attempts;
  String lastDay;

  Map<String, dynamic> toJson() => {'b': best, 'l': last, 'n': attempts, 'd': lastDay};
  factory DictationRecord.fromJson(Map<String, dynamic> j) => DictationRecord(
        best: j['b'] as int,
        last: j['l'] as int,
        attempts: j['n'] as int,
        lastDay: j['d'] as String,
      );
}

/// Une dictée passée (historique).
class DictationAttempt {
  const DictationAttempt({
    required this.id,
    required this.day,
    required this.fautes,
    required this.words,
    required this.level,
    this.kinds = const {},
    this.lessons = const {},
  });
  final String id;
  final String day;
  final int fautes;
  final int words;

  /// Niveau de l'utilisateur après cette dictée.
  final int level;

  /// Fautes par catégorie (nom de la catégorie → nombre).
  final Map<String, int> kinds;

  /// Fautes par leçon (identifiant → nombre).
  final Map<String, int> lessons;

  Map<String, dynamic> toJson() => {
        'i': id,
        'd': day,
        'f': fautes,
        'w': words,
        'l': level,
        if (kinds.isNotEmpty) 'k': kinds,
        if (lessons.isNotEmpty) 'e': lessons,
      };
  factory DictationAttempt.fromJson(Map<String, dynamic> j) => DictationAttempt(
        id: j['i'] as String,
        day: j['d'] as String,
        fautes: j['f'] as int,
        words: j['w'] as int,
        level: j['l'] as int,
        kinds: (j['k'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, v as int)),
        lessons: (j['e'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, v as int)),
      );
}

/// Ce qu'une dictée a changé.
class DictationOutcome {
  const DictationOutcome({
    required this.passed,
    required this.levelBefore,
    required this.levelAfter,
    required this.xpGained,
    required this.newBest,
    required this.reviewAdded,
  });
  final bool passed;
  final int levelBefore;
  final int levelAfter;
  final int xpGained;
  final bool newBest;
  final int reviewAdded;

  bool get levelUp => levelAfter > levelBefore;
  bool get levelDown => levelAfter < levelBefore;
}

/// Taille de l'historique des dictées.
const int dictationHistorySize = 100;

/// Progression de l'utilisateur, persistée localement.
class ProgressStore extends ChangeNotifier {
  ProgressStore([SharedPreferences? prefs]) : _prefs = prefs;

  static const _key = 'progress_v1';
  SharedPreferences? _prefs;

  int xp = 0;
  int streak = 0;
  String? lastDay;
  int answered = 0;
  int correct = 0;
  int mastered = 0;

  /// Diagnostic : score (en %) par module, null tant qu'il n'est pas passé.
  Map<String, int>? diagnostic;

  /// Meilleur score de l'examen blanc (sur 1000) et date du dernier passage.
  int? examBest;
  String? lastExamDay;

  /// Jour du dernier défi quotidien terminé.
  String? lastChallengeDay;

  /// Jour de la dernière séance « Mes pièges ».
  String? lastTrapsDay;

  /// « Mes pièges » : leçon → score d'erreurs récentes.
  /// +1 à chaque erreur, puis le score fond à chaque bonne réponse sur la leçon.
  final Map<String, double> trapScores = {};

  /// Meilleur score (en %) par leçon.
  final Map<String, int> lessonBest = {};

  /// Carnet d'erreurs : clé d'exercice → état Leitner.
  final Map<String, LeitnerEntry> mistakes = {};

  /// Dictées (mode oral) : niveau atteint (null tant qu'aucune n'est faite).
  int? dictationLevel;

  /// Dictées réussies d'affilée au niveau actuel (ou au-dessus).
  int dictationPassStreak = 0;

  /// Dictées très difficiles d'affilée.
  int dictationStruggleStreak = 0;

  /// Résultats par dictée.
  final Map<String, DictationRecord> dictationRecords = {};

  /// Les dernières dictées, de la plus ancienne à la plus récente.
  final List<DictationAttempt> dictationHistory = [];

  String? get lastDictationDay => dictationHistory.isEmpty ? null : dictationHistory.last.day;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw == null) return;
    try {
      _apply(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Données corrompues : on repart de zéro plutôt que de planter.
    }
    notifyListeners();
  }

  Future<void> _save() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_key, jsonEncode(_toJson()));
  }

  Map<String, dynamic> _toJson() => {
        'xp': xp,
        'streak': streak,
        'lastDay': lastDay,
        'answered': answered,
        'correct': correct,
        'mastered': mastered,
        'diagnostic': diagnostic,
        'examBest': examBest,
        'lastExamDay': lastExamDay,
        'lastChallengeDay': lastChallengeDay,
        'lastTrapsDay': lastTrapsDay,
        'traps': trapScores,
        'best': lessonBest,
        'mistakes': mistakes.map((k, v) => MapEntry(k, v.toJson())),
        'dictLevel': dictationLevel,
        'dictPass': dictationPassStreak,
        'dictStruggle': dictationStruggleStreak,
        'dictRecords': dictationRecords.map((k, v) => MapEntry(k, v.toJson())),
        'dictHistory': [for (final a in dictationHistory) a.toJson()],
      };

  /// Remplace la progression par [j] ; lève une exception si [j] est invalide
  /// (dans ce cas, rien n'est modifié).
  void _apply(Map<String, dynamic> j) {
    final newDiagnostic = (j['diagnostic'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v as int));
    final newTraps = (j['traps'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, (v as num).toDouble()));
    final newBest = (j['best'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, v as int));
    final newMistakes = (j['mistakes'] as Map<String, dynamic>? ?? {})
        .map((k, v) => MapEntry(k, LeitnerEntry.fromJson(v as Map<String, dynamic>)));
    final newRecords = (j['dictRecords'] as Map<String, dynamic>? ?? {})
        .map((k, v) => MapEntry(k, DictationRecord.fromJson(v as Map<String, dynamic>)));
    final newHistory = [
      for (final a in j['dictHistory'] as List<dynamic>? ?? const []) DictationAttempt.fromJson(a as Map<String, dynamic>),
    ];
    final values = (
      xp: j['xp'] as int? ?? 0,
      streak: j['streak'] as int? ?? 0,
      lastDay: j['lastDay'] as String?,
      answered: j['answered'] as int? ?? 0,
      correct: j['correct'] as int? ?? 0,
      mastered: j['mastered'] as int? ?? 0,
      examBest: j['examBest'] as int?,
      lastExamDay: j['lastExamDay'] as String?,
      lastChallengeDay: j['lastChallengeDay'] as String?,
      lastTrapsDay: j['lastTrapsDay'] as String?,
      dictLevel: j['dictLevel'] as int?,
      dictPass: j['dictPass'] as int? ?? 0,
      dictStruggle: j['dictStruggle'] as int? ?? 0,
    );
    xp = values.xp;
    streak = values.streak;
    lastDay = values.lastDay;
    answered = values.answered;
    correct = values.correct;
    mastered = values.mastered;
    diagnostic = newDiagnostic;
    examBest = values.examBest;
    lastExamDay = values.lastExamDay;
    lastChallengeDay = values.lastChallengeDay;
    lastTrapsDay = values.lastTrapsDay;
    trapScores
      ..clear()
      ..addAll(newTraps);
    lessonBest
      ..clear()
      ..addAll(newBest);
    mistakes
      ..clear()
      ..addAll(newMistakes);
    dictationLevel = values.dictLevel;
    dictationPassStreak = values.dictPass;
    dictationStruggleStreak = values.dictStruggle;
    dictationRecords
      ..clear()
      ..addAll(newRecords);
    dictationHistory
      ..clear()
      ..addAll(newHistory);
  }

  /// Préfixe des codes de sauvegarde (version du format).
  static const backupPrefix = 'ZF1-';

  /// Code de sauvegarde de toute la progression, à copier puis à coller
  /// dans l'application sur un autre appareil (ou après une réinstallation).
  String exportCode() => '$backupPrefix${base64Url.encode(utf8.encode(jsonEncode(_toJson())))}';

  /// Restaure une progression depuis un code de sauvegarde. Renvoie faux si
  /// le code est invalide ; la progression actuelle n'est alors pas modifiée.
  Future<bool> importCode(String code) async {
    final clean = code.replaceAll(RegExp(r'\s'), '');
    if (!clean.startsWith(backupPrefix)) return false;
    Map<String, dynamic> j;
    try {
      final payload = base64Url.normalize(clean.substring(backupPrefix.length));
      final decoded = jsonDecode(utf8.decode(base64Url.decode(payload)));
      if (decoded is! Map<String, dynamic> || decoded['xp'] is! int) return false;
      j = decoded;
      ProgressStore()._apply(j); // Validation sur une copie jetable.
    } catch (_) {
      return false;
    }
    _apply(j);
    notifyListeners();
    await _save();
    return true;
  }

  HeroLevel get level => levelFor(xp);

  /// Enregistre le résultat d'un exercice dans le carnet d'erreurs (Leitner).
  ///
  /// [countStats] = false pour un rattrapage dans la même séance (pas compté deux fois).
  /// [topic] = leçon concernée (par défaut, déduite de la clé « idLeçon#index »).
  void recordAnswer(String key, bool isCorrect, {DateTime? now, bool countStats = true, String? topic}) {
    final t = now ?? DateTime.now();
    if (countStats) {
      answered++;
      if (isCorrect) correct++;
      final lesson = topic ?? defaultTopic(key);
      if (lesson != null) _updateTrap(lesson, isCorrect);
    }
    final entry = mistakes[key];
    if (!isCorrect) {
      mistakes[key] = LeitnerEntry(box: 0, due: t);
    } else if (entry != null) {
      final box = entry.box + 1;
      if (box >= leitnerIntervals.length) {
        mistakes.remove(key);
        mastered++;
      } else {
        mistakes[key] = LeitnerEntry(box: box, due: t.add(Duration(days: leitnerIntervals[box])));
      }
    }
  }

  /// Leçon déduite d'une clé « idLeçon#index » (null pour la banque et les exercices générés).
  static String? defaultTopic(String key) {
    if (key.startsWith('gen:') || key.startsWith('dict:')) return null;
    final i = key.indexOf('#');
    if (i <= 0) return null;
    final id = key.substring(0, i);
    return id == 'bank' ? null : id;
  }

  static const double trapDecay = 0.85;
  static const double trapForget = 0.3;

  void _updateTrap(String lesson, bool ok) {
    if (!ok) {
      trapScores[lesson] = (trapScores[lesson] ?? 0) + 1;
      return;
    }
    final v = trapScores[lesson];
    if (v == null) return;
    final next = v * trapDecay;
    if (next < trapForget) {
      trapScores.remove(lesson);
    } else {
      trapScores[lesson] = next;
    }
  }

  Future<void> completeTraps({DateTime? now}) async {
    lastTrapsDay = dayKey(now ?? DateTime.now());
    notifyListeners();
    await _save();
  }

  /// Clés des exercices à réviser maintenant.
  List<String> dueKeys({DateTime? now}) {
    final t = now ?? DateTime.now();
    final due = mistakes.entries.where((e) => !e.value.due.isAfter(t)).toList()
      ..sort((a, b) => a.value.due.compareTo(b.value.due));
    return [for (final e in due) e.key];
  }

  /// Termine une session : attribue l'XP, met à jour la série et le meilleur score.
  Future<int> finishSession({String? lessonId, required int total, required int good, DateTime? now}) async {
    final t = now ?? DateTime.now();
    final percent = total == 0 ? 0 : (good * 100 / total).round();
    var gained = good * 10;
    if (total > 0 && good == total) gained += 20; // bonus « sans faute »
    xp += gained;
    streak = nextStreak(lastDay: lastDay, today: dayKey(t), streak: streak);
    lastDay = dayKey(t);
    if (lessonId != null && percent > (lessonBest[lessonId] ?? -1)) {
      lessonBest[lessonId] = percent;
    }
    notifyListeners();
    await _save();
    return gained;
  }

  /// Enregistre une dictée corrigée.
  ///
  /// Le niveau monte après [passesToLevelUp] dictées réussies d'affilée
  /// (au plus [passMark] fautes) et redescend après [strugglesToLevelDown]
  /// dictées à [struggle] fautes ou plus. Réussir une dictée d'un niveau
  /// supérieur y fait passer directement.
  Future<DictationOutcome> recordDictation({
    required String id,
    required int dictationLevelOfText,
    required int fautes,
    required int words,
    required int passMark,
    required int struggle,
    required int passesToLevelUp,
    required int strugglesToLevelDown,
    required int startLevel,
    required int maxLevel,
    List<String> errorLessons = const [],
    List<String> masteredLessons = const [],
    List<String> reviewKeys = const [],
    Map<String, int> errorKinds = const {},
    DateTime? now,
  }) async {
    final t = now ?? DateTime.now();
    final today = dayKey(t);
    final before = startLevel;
    var level = before;
    final passed = fautes <= passMark;

    if (passed && dictationLevelOfText > level) {
      level = dictationLevelOfText;
      dictationPassStreak = 0;
      dictationStruggleStreak = 0;
    } else if (passed && dictationLevelOfText >= level) {
      dictationStruggleStreak = 0;
      dictationPassStreak++;
      if (dictationPassStreak >= passesToLevelUp && level < maxLevel) {
        level++;
        dictationPassStreak = 0;
      }
    } else if (fautes >= struggle && dictationLevelOfText <= level) {
      dictationPassStreak = 0;
      dictationStruggleStreak++;
      if (dictationStruggleStreak >= strugglesToLevelDown && level > 1) {
        level--;
        dictationStruggleStreak = 0;
      }
    } else if (!passed && dictationLevelOfText >= level) {
      dictationPassStreak = 0;
    }
    dictationLevel = level;

    // Pièges : chaque mot piège réussi fait fondre le score de sa règle (sauf si
    // la même règle a été ratée dans cette dictée), puis chaque faute compte.
    for (final l in masteredLessons) {
      if (!errorLessons.contains(l)) _updateTrap(l, true);
    }
    for (final l in errorLessons) {
      _updateTrap(l, false);
    }
    var added = 0;
    for (final k in reviewKeys) {
      if (!mistakes.containsKey(k)) added++;
      mistakes[k] = LeitnerEntry(box: 0, due: t);
    }

    final rec = dictationRecords[id];
    final newBest = rec == null || fautes < rec.best;
    dictationRecords[id] = DictationRecord(
      best: rec == null ? fautes : (fautes < rec.best ? fautes : rec.best),
      last: fautes,
      attempts: (rec?.attempts ?? 0) + 1,
      lastDay: today,
    );
    final lessonCounts = <String, int>{};
    for (final l in errorLessons) {
      lessonCounts[l] = (lessonCounts[l] ?? 0) + 1;
    }
    dictationHistory.add(DictationAttempt(
      id: id,
      day: today,
      fautes: fautes,
      words: words,
      level: level,
      kinds: errorKinds,
      lessons: lessonCounts,
    ));
    while (dictationHistory.length > dictationHistorySize) {
      dictationHistory.removeAt(0);
    }

    final gained = (fautes == 0 ? 60 : (50 - 8 * fautes).clamp(10, 50)) + 10 * (dictationLevelOfText - 1);
    xp += gained;
    streak = nextStreak(lastDay: lastDay, today: today, streak: streak);
    lastDay = today;
    notifyListeners();
    await _save();
    return DictationOutcome(
      passed: passed,
      levelBefore: before,
      levelAfter: level,
      xpGained: gained,
      newBest: newBest && rec != null,
      reviewAdded: added,
    );
  }

  /// Enregistre le résultat du test de diagnostic.
  Future<void> completeDiagnostic(Map<String, int> moduleScores) async {
    diagnostic = Map.of(moduleScores);
    notifyListeners();
    await _save();
  }

  /// Enregistre un examen blanc (score sur 1000).
  Future<void> completeExam(int score, {DateTime? now}) async {
    if (score > (examBest ?? -1)) examBest = score;
    lastExamDay = dayKey(now ?? DateTime.now());
    notifyListeners();
    await _save();
  }

  Future<void> completeChallenge({DateTime? now}) async {
    lastChallengeDay = dayKey(now ?? DateTime.now());
    notifyListeners();
    await _save();
  }

  /// Leçons terminées (au moins une séance).
  int get lessonsDone => lessonBest.keys.where((k) => k != 'bank').length;

  Future<void> reset() async {
    xp = 0;
    streak = 0;
    lastDay = null;
    answered = 0;
    correct = 0;
    mastered = 0;
    diagnostic = null;
    examBest = null;
    lastExamDay = null;
    lastChallengeDay = null;
    lastTrapsDay = null;
    trapScores.clear();
    lessonBest.clear();
    mistakes.clear();
    dictationLevel = null;
    dictationPassStreak = 0;
    dictationStruggleStreak = 0;
    dictationRecords.clear();
    dictationHistory.clear();
    notifyListeners();
    await _save();
  }

  /// 0 à 3 étoiles selon le meilleur score d'une leçon.
  int starsFor(String lessonId) {
    final p = lessonBest[lessonId];
    if (p == null) return 0;
    if (p >= 95) return 3;
    if (p >= 80) return 2;
    if (p >= 50) return 1;
    return 0;
  }
}
