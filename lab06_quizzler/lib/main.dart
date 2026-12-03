import 'dart:async';
import 'dart:math' show max;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'quiz_brain.dart';

void main() {
  runApp(const QuizzlerApp());
}

class QuizzlerApp extends StatelessWidget {
  const QuizzlerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Quizzler',
      debugShowCheckedModeBanner: false,
      home: QuizPage(),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final QuizBrain quizBrain = QuizBrain();

  // Mỗi biểu tượng ghi kết quả một câu theo thứ tự đã trả lời.
  final List<Icon> scoreKeeper = [];
  bool isFinishing = false;
  Timer? _resetTimer;

  // Chấm câu hiện tại, lưu biểu tượng và chuyển câu hoặc bắt đầu vòng mới.
  void checkAnswer(bool userPickedAnswer) {
    if (isFinishing) return;

    final correct = userPickedAnswer == quizBrain.getCorrectAnswer();
    final lastQuestion = quizBrain.isFinished();

    // setState giữ câu hỏi và hàng kết quả đồng bộ trên giao diện.
    setState(() {
      scoreKeeper.add(
        Icon(
          correct ? Icons.check : Icons.close,
          color: correct ? Colors.green : Colors.red,
          size: 22,
          semanticLabel:
              'Câu ${scoreKeeper.length + 1}: ${correct ? 'đúng' : 'sai'}',
        ),
      );

      if (lastQuestion) {
        isFinishing = true;
      } else {
        quizBrain.nextQuestion();
      }
    });

    if (lastQuestion) {
      _resetTimer = Timer(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() {
          quizBrain.reset();
          scoreKeeper.clear();
          isFinishing = false;
        });
      });
    }
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Widget buildAnswerButton({
    required bool answer,
    required String label,
    required Color color,
  }) {
    return SizedBox(
      height: 58,
      child: TextButton(
        // onPressed chuyển giá trị bool của nút vào hàm chấm đáp án.
        onPressed: isFinishing ? null : () => checkAnswer(answer),
        style: TextButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color,
          disabledForegroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF212121),
      appBar: AppBar(
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF212121),
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, viewport) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: SingleChildScrollView(
                    primary: false,
                    child: SizedBox(
                      height: max(viewport.maxHeight, 230.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Center(
                              child: SingleChildScrollView(
                                primary: false,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Text(
                                  quizBrain.getQuestionText(),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          buildAnswerButton(
                            answer: true,
                            label: 'Đúng',
                            color: const Color(0xFF4CAF50),
                          ),
                          const SizedBox(height: 12),
                          buildAnswerButton(
                            answer: false,
                            label: 'Sai',
                            color: const Color(0xFFF44336),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 30,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final icon in scoreKeeper)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: icon,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
