import 'exercise.dart';

/// Un encadré de cours : règle, exemples, astuce.
class RuleCard {
  const RuleCard(this.title, this.body, {this.examples = const [], this.tip});
  final String title;
  final String body;
  final List<String> examples;

  /// Astuce mnémotechnique ou « truc » de relecture.
  final String? tip;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.rules,
    required this.exercises,
  });
  final String id;
  final String title;
  final String subtitle;
  final List<RuleCard> rules;
  final List<Exercise> exercises;
}

class CourseModule {
  const CourseModule({
    required this.id,
    required this.title,
    required this.emoji,
    required this.goal,
    required this.lessons,
  });
  final String id;
  final String title;
  final String emoji;
  final String goal;
  final List<Lesson> lessons;
}
