import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/data/survival_questions.dart';
import 'package:my_first_app/services/ai_guide_service.dart';

void main() {
  test('Курс использует новый банк и выдаёт разные задания без повторов', () {
    expect(survivalQuestions.length, greaterThanOrEqualTo(16));
    for (final q in survivalQuestions) {
      expect(q.options.toSet(), hasLength(4));
      expect(q.correctOptionIndex, inInclusiveRange(0, 3));
      expect(q.explanation, isNotEmpty);
    }
    final quiz =
        AiGuideService().questionsForCourse('Что делать если заблудился');
    expect(quiz, hasLength(8));
    expect(quiz.map((q) => q.questionText).toSet(), hasLength(8));
    expect(quiz.every(survivalQuestions.contains), isTrue);
  });
}
