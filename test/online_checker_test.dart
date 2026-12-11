import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zero_faute/services/online_checker.dart';
import 'package:zero_faute/services/text_checker.dart';

// Réponse réelle de l'API LanguageTool pour ce texte (fichier enregistré).
const sample = 'Les enfant mange des pomme. 😀 Il a manger à Paris. Je vous remerci pour votre aide';

Map<String, dynamic> fixture() =>
    jsonDecode(File('test/fixtures/languagetool_fr.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  group('lecture de la réponse LanguageTool', () {
    final issues = parseLanguageToolMatches(fixture(), sample);

    test('positions en unités UTF-16 (emoji compris)', () {
      expect(issues.map((i) => i.original), ['Les enfant', 'des pomme', 'manger', 'remerci']);
    });

    test('suggestions, alternatives et catégories', () {
      final first = issues.first;
      expect(first.suggestion, 'L\'enfant');
      expect(first.alternatives, ['Les enfants']);
      expect(first.kind, IssueKind.grammaire);
      expect(first.source, onlineSourceName);
      expect(first.certain, isFalse, reason: 'deux propositions : à l\'utilisateur de choisir');
      final pp = issues[2];
      expect(pp.suggestion, 'mangé');
      expect(pp.certain, isTrue);
      expect(applyIssue(sample, pp), contains('Il a mangé à Paris.'));
    });

    test('une position hors du texte est ignorée', () {
      final bad = {
        'matches': [
          {'offset': 500, 'length': 3, 'message': 'x', 'replacements': [], 'rule': {}},
        ],
      };
      expect(parseLanguageToolMatches(bad, 'court'), isEmpty);
    });
  });

  group('OnlineChecker', () {
    test('envoie le texte en français et lit la réponse', () async {
      late http.Request sent;
      final checker = OnlineChecker(client: MockClient((req) async {
        sent = req;
        // L'API répond « application/json » sans préciser l'encodage : le texte est en UTF-8.
        return http.Response.bytes(utf8.encode(jsonEncode(fixture())), 200,
            headers: {'content-type': 'application/json'});
      }));
      final issues = await checker.check(sample);
      expect(issues.first.message, contains('déterminant'));
      expect(sent.method, 'POST');
      expect(sent.bodyFields['language'], 'fr');
      expect(sent.bodyFields['text'], sample);
      expect(issues, hasLength(4));
    });

    test('texte vide : aucune requête', () async {
      var calls = 0;
      final checker = OnlineChecker(client: MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      }));
      expect(await checker.check('   '), isEmpty);
      expect(calls, 0);
    });

    test('trop de requêtes, erreur serveur, pas de réseau, réponse illisible', () async {
      Future<String> failure(Future<http.Response> Function(http.Request) handler) async {
        try {
          await OnlineChecker(client: MockClient(handler)).check('Bonjour');
          return 'aucune erreur';
        } on OnlineCheckException catch (e) {
          return e.message;
        }
      }

      expect(await failure((_) async => http.Response('', 429)), contains('minute'));
      expect(await failure((_) async => http.Response('', 500)), contains('500'));
      expect(await failure((_) async => throw http.ClientException('hors ligne')), contains('connexion'));
      expect(await failure((_) async => http.Response('pas du json', 200)), contains('illisible'));
    });

    test('un long texte est envoyé en plusieurs morceaux, positions recalées', () async {
      const sentence = 'Il a manger une pomme rouge ce matin. ';
      final text = List.filled(400, sentence).join(); // ≈ 15 000 caractères
      final chunks = <String>[];
      final checker = OnlineChecker(client: MockClient((req) async {
        final chunk = req.bodyFields['text']!;
        chunks.add(chunk);
        final at = chunk.indexOf('manger');
        return http.Response(
          jsonEncode({
            'matches': [
              {
                'offset': at,
                'length': 6,
                'message': 'Participe passé attendu.',
                'replacements': [
                  {'value': 'mangé'},
                ],
                'rule': {
                  'issueType': 'grammar',
                  'category': {'id': 'GRAMMAR'},
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }));
      final issues = await checker.check(text);
      expect(chunks.length, greaterThan(1));
      expect(chunks.every((c) => c.length <= OnlineChecker.maxChunk), isTrue);
      expect(chunks.join(), text);
      expect(issues.length, chunks.length);
      for (final i in issues) {
        expect(text.substring(i.start, i.end), 'manger');
      }
    });
  });

  group('découpage', () {
    test('coupe en fin de phrase et reconstitue le texte', () {
      final text = List.generate(300, (i) => 'Phrase numéro $i.').join(' ');
      final parts = splitForApi(text, 1000);
      expect(parts.map((p) => p.$2).join(), text);
      for (final (start, chunk) in parts) {
        expect(text.substring(start, start + chunk.length), chunk);
        expect(chunk.length, lessThanOrEqualTo(1000));
      }
      expect(parts.first.$2.trimRight(), endsWith('.'));
    });

    test('un texte court reste entier', () {
      expect(splitForApi('Bonjour.', 1000), [(0, 'Bonjour.')]);
    });
  });

  group('fusion et décalage', () {
    TextIssue issue(int s, int e, {String? source}) => TextIssue(
          start: s,
          end: e,
          original: 'x' * (e - s),
          suggestion: 'y',
          message: 'm',
          kind: IssueKind.grammaire,
          source: source,
        );

    test('les règles intégrées ne doublent pas le correcteur en ligne', () {
      final online = [issue(10, 15, source: onlineSourceName)];
      final offline = [issue(12, 14), issue(0, 3), issue(20, 22)];
      final merged = mergeIssues(online, offline);
      expect(merged.map((i) => i.start), [0, 10, 20]);
      expect(merged[1].online, isTrue);
    });

    test('après une correction, les signalements suivants sont décalés', () {
      final a = issue(0, 3, source: onlineSourceName);
      final b = issue(10, 12, source: onlineSourceName);
      final c = issue(2, 5, source: onlineSourceName);
      final shifted = shiftAfterApply([a, b, c], a, 'abcdef'); // +3 caractères
      expect(shifted.map((i) => (i.start, i.end)), [(13, 15)]);
    });
  });
}
