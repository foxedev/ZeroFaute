// Analyse approfondie en ligne grâce à l'API publique de LanguageTool
// (https://languagetool.org) : accords, conjugaison, homophones, ponctuation…
//
// Le texte est envoyé aux serveurs de LanguageTool. L'application garde ses
// règles intégrées : hors connexion, ou si le service ne répond pas, l'analyse
// continue avec elles.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'text_checker.dart';

/// Nom affiché pour les signalements du correcteur en ligne.
const String onlineSourceName = 'LanguageTool';

class OnlineCheckException implements Exception {
  const OnlineCheckException(this.message);
  final String message;

  @override
  String toString() => message;
}

class OnlineChecker {
  OnlineChecker({http.Client? client, Uri? endpoint, this.timeout = const Duration(seconds: 20)})
      : _client = client ?? http.Client(),
        endpoint = endpoint ?? defaultEndpoint;

  static final Uri defaultEndpoint = Uri.parse('https://api.languagetool.org/v2/check');

  /// Taille d'un envoi, en caractères. L'API gratuite accepte 20 Ko par requête :
  /// 6 000 caractères restent sous cette limite même avec beaucoup d'accents.
  static const int maxChunk = 6000;

  final http.Client _client;
  final Uri endpoint;
  final Duration timeout;

  /// Analyse [text] et renvoie les problèmes trouvés (positions dans [text]).
  /// Lève [OnlineCheckException] si le service est injoignable.
  Future<List<TextIssue>> check(String text) async {
    if (text.trim().isEmpty) return const [];
    final issues = <TextIssue>[];
    for (final (start, chunk) in splitForApi(text, maxChunk)) {
      issues.addAll(await _checkChunk(text, chunk, start));
    }
    return issues;
  }

  Future<List<TextIssue>> _checkChunk(String fullText, String chunk, int base) async {
    final http.Response res;
    try {
      res = await _client.post(endpoint, body: {'text': chunk, 'language': 'fr'}).timeout(timeout);
    } on TimeoutException {
      throw const OnlineCheckException('Le service en ligne met trop de temps à répondre.');
    } catch (_) {
      throw const OnlineCheckException('Pas de connexion au service en ligne.');
    }
    if (res.statusCode == 429) {
      throw const OnlineCheckException('Trop d\'analyses en peu de temps : réessayez dans une minute.');
    }
    if (res.statusCode == 413) {
      throw const OnlineCheckException('Texte trop long pour l\'analyse en ligne.');
    }
    if (res.statusCode != 200) {
      throw OnlineCheckException('Le service en ligne est indisponible (code ${res.statusCode}).');
    }
    try {
      final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      return parseLanguageToolMatches(json, fullText, base: base);
    } catch (_) {
      throw const OnlineCheckException('Réponse du service en ligne illisible.');
    }
  }
}

/// Découpe un texte en morceaux d'au plus [max] caractères, de préférence à la
/// fin d'un paragraphe, sinon d'une phrase, sinon d'un mot.
/// Renvoie (position de départ, morceau).
List<(int, String)> splitForApi(String text, int max) {
  final out = <(int, String)>[];
  var start = 0;
  while (text.length - start > max) {
    final window = text.substring(start, start + max);
    var cut = window.lastIndexOf('\n');
    if (cut < max ~/ 2) {
      final m = RegExp(r'[.!?…]\s').allMatches(window).toList();
      cut = m.isEmpty ? -1 : m.last.end;
    }
    if (cut < max ~/ 2) cut = window.lastIndexOf(' ');
    if (cut <= 0) cut = max;
    if (cut < window.length && window[cut] == '\n') cut++;
    out.add((start, text.substring(start, start + cut)));
    start += cut;
  }
  if (start < text.length) out.add((start, text.substring(start)));
  return out;
}

IssueKind _kindFor(String issueType, String category) {
  if (issueType == 'misspelling' || category == 'TYPOS') return IssueKind.orthographe;
  if (issueType == 'typographical' ||
      issueType == 'whitespace' ||
      const {'TYPOGRAPHY', 'PUNCTUATION', 'CASING'}.contains(category)) {
    return IssueKind.typographie;
  }
  if (const {'style', 'register', 'locale-violation'}.contains(issueType) ||
      const {'STYLE', 'REDUNDANCY', 'REPETITIONS', 'REPETITIONS_STYLE', 'PLAIN_ENGLISH'}.contains(category)) {
    return IssueKind.style;
  }
  return IssueKind.grammaire;
}

/// Convertit la réponse JSON de LanguageTool en [TextIssue].
/// Les positions de l'API comptent en unités UTF-16, comme les chaînes Dart.
List<TextIssue> parseLanguageToolMatches(Map<String, dynamic> json, String fullText, {int base = 0}) {
  final issues = <TextIssue>[];
  for (final raw in (json['matches'] as List? ?? const [])) {
    final m = raw as Map<String, dynamic>;
    final start = base + (m['offset'] as num).toInt();
    final end = start + (m['length'] as num).toInt();
    if (start < 0 || end > fullText.length || end < start) continue;
    final original = fullText.substring(start, end);
    final replacements = [
      for (final r in (m['replacements'] as List? ?? const []))
        if ((r as Map<String, dynamic>)['value'] is String) r['value'] as String,
    ].where((v) => v != original).take(5).toList();
    final rule = m['rule'] as Map<String, dynamic>? ?? const {};
    final category = (rule['category'] as Map<String, dynamic>?)?['id'] as String? ?? '';
    final kind = _kindFor(rule['issueType'] as String? ?? '', category);
    final message = (m['message'] as String? ?? '').trim();
    issues.add(TextIssue(
      start: start,
      end: end,
      original: original,
      suggestion: replacements.isEmpty ? original : replacements.first,
      message: message.isEmpty ? (rule['description'] as String? ?? 'Point à vérifier.') : message,
      kind: kind,
      // « Tout corriger » n'applique que les corrections sans ambiguïté
      // (une seule proposition) ; l'orthographe reste à valider (noms propres…).
      certain: replacements.length == 1 && kind != IssueKind.style && kind != IssueKind.orthographe,
      alternatives: replacements.length > 1 ? replacements.sublist(1) : const [],
      source: onlineSourceName,
    ));
  }
  return issues;
}

bool _overlaps(TextIssue a, TextIssue b) {
  if (a.start == a.end || b.start == b.end) return a.start == b.start;
  return a.start < b.end && b.start < a.end;
}

/// Fusionne les signalements en ligne et hors ligne : un signalement des règles
/// intégrées n'est gardé que s'il ne recouvre aucun signalement en ligne.
List<TextIssue> mergeIssues(List<TextIssue> online, List<TextIssue> offline) {
  final out = [
    ...online,
    for (final o in offline)
      if (!online.any((i) => _overlaps(i, o))) o,
  ]..sort((a, b) => a.start != b.start ? a.start.compareTo(b.start) : a.end.compareTo(b.end));
  return out;
}

/// Après application de [applied] (remplacé par [replacement]), décale les
/// autres signalements et retire ceux qui chevauchaient la zone modifiée.
List<TextIssue> shiftAfterApply(List<TextIssue> issues, TextIssue applied, String replacement) {
  final delta = replacement.length - (applied.end - applied.start);
  final out = <TextIssue>[];
  for (final i in issues) {
    if (identical(i, applied) || _overlaps(i, applied)) continue;
    if (i.start >= applied.end) {
      out.add(i.copyWith(start: i.start + delta, end: i.end + delta));
    } else {
      out.add(i);
    }
  }
  return out;
}
