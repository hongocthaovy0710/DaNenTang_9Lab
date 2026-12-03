// Một Question giữ nội dung và đáp án của cùng một câu.
class Question {
  const Question({required this.questionText, required this.questionAnswer});

  final String questionText;
  final bool questionAnswer;
}
