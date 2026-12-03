import 'package:flutter_test/flutter_test.dart';
import 'package:lab06_quizzler/question.dart';
import 'package:lab06_quizzler/quiz_brain.dart';

void main() {
  test('Question giữ nội dung và giá trị bool', () {
    const question = Question(
      questionText: 'Một tam giác có ba cạnh.',
      questionAnswer: true,
    );
    expect(question.questionText, 'Một tam giác có ba cạnh.');
    expect(question.questionAnswer, isTrue);
  });

  test('QuizBrain đọc đúng 10 câu theo thứ tự và dừng ở câu cuối', () {
    const expected = [
      ('Việt Nam có đường biên giới với Campuchia.', true),
      ('Mặt Trời quay quanh Trái Đất.', false),
      ('Flutter sử dụng ngôn ngữ Dart.', true),
      ('Một tuần có 8 ngày.', false),
      ('Tokyo là thủ đô của Nhật Bản.', true),
      ('Một giờ có 100 phút.', false),
      ('Trái Đất có một vệ tinh tự nhiên là Mặt Trăng.', true),
      ('Đà Nẵng là thủ đô của Việt Nam.', false),
      ('Một tam giác có ba cạnh.', true),
      ('Thái Bình Dương là đại dương lớn nhất thế giới.', true),
    ];
    final quiz = QuizBrain();
    for (var index = 0; index < expected.length; index++) {
      expect((
        quiz.getQuestionText(),
        quiz.getCorrectAnswer(),
      ), expected[index]);
      expect(quiz.isFinished(), index == expected.length - 1);
      quiz.nextQuestion();
    }
    quiz.nextQuestion();
    expect((quiz.getQuestionText(), quiz.getCorrectAnswer()), expected.last);
    expect(quiz.isFinished(), isTrue);
  });

  test('reset quay về câu đầu sau nhiều vòng', () {
    final quiz = QuizBrain();
    final firstQuestion = quiz.getQuestionText();

    for (var round = 0; round < 3; round++) {
      for (var step = 0; step < 9; step++) {
        quiz.nextQuestion();
      }
      expect(quiz.isFinished(), isTrue);
      quiz.reset();
      expect(quiz.getQuestionText(), firstQuestion);
      expect(quiz.getCorrectAnswer(), isTrue);
      expect(quiz.isFinished(), isFalse);
    }
  });
}
