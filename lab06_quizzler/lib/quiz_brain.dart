import 'question.dart';

// QuizBrain quản lý thứ tự câu hỏi và vị trí đang chơi.
class QuizBrain {
  // Giữ câu hỏi và đáp án liền nhau trong danh sách.
  final List<Question> _questionBank = const [
    Question(
      questionText: 'Việt Nam có đường biên giới với Campuchia.',
      questionAnswer: true,
    ),
    Question(
      questionText: 'Mặt Trời quay quanh Trái Đất.',
      questionAnswer: false,
    ),
    Question(
      questionText: 'Flutter sử dụng ngôn ngữ Dart.',
      questionAnswer: true,
    ),
    Question(questionText: 'Một tuần có 8 ngày.', questionAnswer: false),
    Question(
      questionText: 'Tokyo là thủ đô của Nhật Bản.',
      questionAnswer: true,
    ),
    Question(questionText: 'Một giờ có 100 phút.', questionAnswer: false),
    Question(
      questionText: 'Trái Đất có một vệ tinh tự nhiên là Mặt Trăng.',
      questionAnswer: true,
    ),
    Question(
      questionText: 'Đà Nẵng là thủ đô của Việt Nam.',
      questionAnswer: false,
    ),
    Question(questionText: 'Một tam giác có ba cạnh.', questionAnswer: true),
    Question(
      questionText: 'Thái Bình Dương là đại dương lớn nhất thế giới.',
      questionAnswer: true,
    ),
  ];

  // Dart dùng dấu gạch dưới để giới hạn truy cập bên ngoài thư viện.
  int _questionNumber = 0;

  String getQuestionText() => _questionBank[_questionNumber].questionText;

  bool getCorrectAnswer() => _questionBank[_questionNumber].questionAnswer;

  // Chỉ chuyển câu khi vẫn còn câu phía sau.
  void nextQuestion() {
    if (!isFinished()) {
      _questionNumber++;
    }
  }

  // Trả về true khi câu đang hiển thị là câu cuối.
  bool isFinished() => _questionNumber == _questionBank.length - 1;

  // Quay về vị trí đầu để bắt đầu vòng mới.
  void reset() {
    _questionNumber = 0;
  }
}
