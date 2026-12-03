import 'dart:math';

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const Magic8BallApp());
}

class Magic8BallApp extends StatelessWidget {
  const Magic8BallApp({super.key, this.random});

  final Random? random;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Magic 8 Ball',
      debugShowCheckedModeBanner: false,
      home: Magic8BallPage(random: random),
    );
  }
}

class Magic8BallPage extends StatefulWidget {
  const Magic8BallPage({super.key, this.random});

  final Random? random;

  @override
  State<Magic8BallPage> createState() => _Magic8BallPageState();
}

class _Magic8BallPageState extends State<Magic8BallPage> {
  static const answers = [
    'THE ANSWER IS YES.',
    'NO.',
    'ASK AGAIN LATER.',
    'YES.',
    'I HAVE NO IDEA.',
  ];

  // ballNumber là số thứ tự của ảnh đang hiển thị, bắt đầu từ 1.
  int ballNumber = 1;

  // Tạo một Random dùng chung cho các lần chạm.
  late final Random random = widget.random ?? Random();

  // nextInt(5) cho số từ 0 đến 4. Cộng 1 để khớp tên ảnh 1 đến 5.
  void changeBall() {
    setState(() {
      // setState yêu cầu Flutter dựng lại giao diện với ảnh mới.
      ballNumber = random.nextInt(5) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF5FF),
      appBar: AppBar(
        title: const Text('Ask Me Anything'),
        centerTitle: false,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFFCEB8F8),
        foregroundColor: const Color(0xFF24133B),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: LayoutBuilder(
            builder: (context, viewport) {
              final size = min(
                min(viewport.maxWidth * 0.66, 330.0),
                viewport.maxHeight,
              );

              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: size,
                      child: Semantics(
                        liveRegion: true,
                        label:
                            'Ask the Magic 8 Ball. Current answer: ${answers[ballNumber - 1]}',
                        child: TextButton(
                          // onPressed biến toàn bộ ảnh thành vùng chạm.
                          onPressed: changeBall,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            backgroundColor: Colors.transparent,
                            shape: const CircleBorder(),
                          ),
                          // Đường dẫn đổi theo ballNumber, còn kích thước giữ nguyên.
                          child: Image.asset(
                            'assets/ball$ballNumber.png',
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
