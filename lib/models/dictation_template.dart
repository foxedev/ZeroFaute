import 'dictation.dart';

/// Un sujet possible d'un modèle de dictée : son texte, son genre et son nombre.
///
/// Le genre et le nombre doivent s'entendre ou se déduire : « la voisine »,
/// « les cousines », « les factures » (nom féminin)… jamais « les employées ».
class DictSubject {
  const DictSubject(this.text, {this.feminine = false, this.plural = false});
  final String text;
  final bool feminine;
  final bool plural;

  /// 0 masculin singulier, 1 féminin singulier, 2 masculin pluriel, 3 féminin pluriel.
  int get form => (plural ? 2 : 0) + (feminine ? 1 : 0);

  String get genderNumber => '${feminine ? 'féminin' : 'masculin'} ${plural ? 'pluriel' : 'singulier'}';
}

/// Raccourcis pour écrire les quatre formes d'un sujet.
List<DictSubject> subjects4(String mSg, String fSg, String mPl, String fPl) => [
      DictSubject(mSg),
      DictSubject(fSg, feminine: true),
      DictSubject(mPl, plural: true),
      DictSubject(fPl, feminine: true, plural: true),
    ];

/// Modèle de dictée : chaque « emplacement » propose plusieurs phrases
/// interchangeables, et chaque rôle (A, B) plusieurs sujets. Une variante
/// choisit une phrase par emplacement et un sujet par rôle.
///
/// Syntaxe des phrases :
/// - `{A}` : le sujet du rôle A ; `{A^}` : avec une majuscule.
/// - `[il|elle|ils|elles@A]` : forme choisie selon le genre et le nombre de A
///   (4 formes) ou selon son nombre seul (2 formes). Le rôle vaut A par défaut.
/// - `[arrivé|arrivée|arrivés|arrivées@A#m7l2]` : idem, et le mot devient un
///   mot piège rattaché à la leçon m7l2, avec une explication générée.
/// - `[…#m7l3:explication]` : explication personnalisée ; elle peut contenir
///   {S} (le sujet), {gn} (genre et nombre), {n} (nombre) et {w} (le mot).
/// - `[mot#m4l2:explication]` : mot piège fixe (une seule forme).
class DictationTemplate {
  const DictationTemplate({
    required this.id,
    required this.level,
    required this.title,
    required this.roles,
    required this.slots,
  });

  /// Identifiant stable : ne jamais le changer, ne modifier les phrases et les
  /// listes qu'en ajoutant à la fin (les variantes déjà faites restent identiques).
  final String id;
  final int level;
  final String title;
  final Map<String, List<DictSubject>> roles;
  final List<List<String>> slots;

  int get variantCount =>
      slots.fold<int>(1, (a, s) => a * s.length) * roles.values.fold<int>(1, (a, r) => a * r.length);

  /// Leçons travaillées, pondérées par leur fréquence moyenne dans une variante.
  Map<String, double> get lessonWeights {
    final w = <String, double>{};
    for (final slot in slots) {
      for (final sentence in slot) {
        for (final m in _group.allMatches(sentence)) {
          final lesson = _parse(m.group(1)!).lesson;
          if (lesson != null) w[lesson] = (w[lesson] ?? 0) + 1 / slot.length;
        }
      }
    }
    return w;
  }

  String variantId(int variant) => '$generatedPrefix$id:$variant';

  /// Construit la variante n° [variant] (0 ≤ variant < variantCount).
  Dictation build(int variant) {
    var v = variant;
    final chosen = <String, DictSubject>{};
    for (final role in roles.keys.toList()..sort()) {
      final list = roles[role]!;
      chosen[role] = list[v % list.length];
      v ~/= list.length;
    }
    final sentences = <String>[];
    for (final slot in slots) {
      sentences.add(slot[v % slot.length]);
      v ~/= slot.length;
    }
    final notes = <String, DictationNote>{};
    String render(String sentence) {
      var out = sentence.replaceAllMapped(_group, (m) {
        final g = _parse(m.group(1)!);
        final subject = chosen[g.role];
        if (g.forms.length > 1 && subject == null) throw StateError('Rôle ${g.role} inconnu dans « $sentence »');
        final word = switch (g.forms.length) {
          1 => g.forms.first,
          2 => g.forms[subject!.plural ? 1 : 0],
          4 => g.forms[subject!.form],
          _ => throw StateError('Nombre de formes invalide dans « $sentence »'),
        };
        final lesson = g.lesson;
        if (lesson != null && !word.contains(' ')) {
          final why = (g.custom ?? _defaultWhy(lesson))
              .replaceAll('{S}', subject?.text ?? '')
              .replaceAll('{gn}', subject?.genderNumber ?? '')
              .replaceAll('{n}', subject == null ? '' : (subject.plural ? 'pluriel' : 'singulier'))
              .replaceAll('{w}', word);
          notes[word] = DictationNote(lesson, why);
        }
        return word;
      });
      out = out.replaceAllMapped(_subject, (m) {
        final s = chosen[m.group(1)!];
        if (s == null) throw StateError('Rôle ${m.group(1)} inconnu dans « $sentence »');
        return m.group(2)!.isEmpty ? s.text : s.text[0].toUpperCase() + s.text.substring(1);
      });
      return out;
    }

    return Dictation(
      id: variantId(variant),
      level: level,
      title: title,
      text: [for (final s in sentences) render(s)].join(' '),
      notes: notes,
    );
  }
}

/// Préfixe des identifiants de dictées générées (« g:modèle:variante »).
const String generatedPrefix = 'g:';

final RegExp _group = RegExp(r'\[([^\]]+)\]');
final RegExp _subject = RegExp(r'\{([A-Z])(\^?)\}');

({List<String> forms, String role, String? lesson, String? custom}) _parse(String content) {
  final hash = content.indexOf('#');
  final left = hash < 0 ? content : content.substring(0, hash);
  String? lesson;
  String? custom;
  if (hash >= 0) {
    final right = content.substring(hash + 1);
    final colon = right.indexOf(':');
    lesson = colon < 0 ? right : right.substring(0, colon);
    custom = colon < 0 ? null : right.substring(colon + 1);
  }
  final at = left.indexOf('@');
  final forms = (at < 0 ? left : left.substring(0, at)).split('|');
  final role = at < 0 ? 'A' : left.substring(at + 1);
  return (forms: forms, role: role, lesson: lesson, custom: custom);
}

String _defaultWhy(String lesson) => switch (lesson) {
      'm5l1' || 'm5l2' => 'Le sujet désigne « {S} » ({n}) : « {w} ».',
      'm6l2' => 'Imparfait ; le sujet désigne « {S} » ({n}) : « {w} ».',
      'm6l3' => 'Futur ; le sujet désigne « {S} » ({n}) : « {w} ».',
      'm6l4' => 'Subjonctif ; le sujet désigne « {S} » ({n}) : « {w} ».',
      'm6l5' => 'Passé simple ; le sujet désigne « {S} » ({n}) : « {w} ».',
      'm7l2' => 'Avec être, le participe s\'accorde avec le sujet, qui désigne « {S} » ({gn}) : « {w} ».',
      _ => 'Accord avec « {S} » ({gn}) : « {w} ».',
    };
