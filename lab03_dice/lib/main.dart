import 'dart:math';

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const DiceApp());
}

class DiceApp extends StatelessWidget {
  const DiceApp({super.key, this.random});

  // Nguồn ngẫu nhiên có thể truyền vào khi viết kiểm thử.
  final Random? random;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dice',
      debugShowCheckedModeBanner: false,
      home: DicePage(random: random),
    );
  }
}

class DicePage extends StatefulWidget {
  const DicePage({super.key, this.random});

  final Random? random;

  @override
  State<DicePage> createState() => _DicePageState();
}

class _DicePageState extends State<DicePage> {
  late final Random _random = widget.random ?? Random();

  // Mỗi biến lưu mặt đang hiển thị của một viên xúc xắc.
  int leftDiceNumber = 6;
  int rightDiceNumber = 4;

  // Dùng chung cho nút Roll Dice và hai ảnh.
  void rollDice() {
    // nextInt(6) cho giá trị 0–5. Cộng 1 để được 1–6.
    final left = _random.nextInt(6) + 1;
    final right = _random.nextInt(6) + 1;

    // setState yêu cầu Flutter vẽ lại giao diện với hai giá trị mới.
    setState(() {
      leftDiceNumber = left;
      rightDiceNumber = right;
    });
  }

  Widget buildDie(int number, String side) {
    return AspectRatio(
      aspectRatio: 1,
      child: Semantics(
        button: true,
        label: '$side die: $number',
        onTap: rollDice,
        excludeSemantics: true,
        child: InkWell(
          onTap: rollDice,
          borderRadius: BorderRadius.circular(24),
          // Khi số thay đổi, Flutter đọc đúng ảnh tương ứng.
          child: Image.asset('assets/dice$number.png', fit: BoxFit.contain),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Dice'),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 352),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: buildDie(leftDiceNumber, 'Left')),
                      const SizedBox(width: 24),
                      Expanded(child: buildDie(rightDiceNumber, 'Right')),
                    ],
                  ),
                  const SizedBox(height: 26),
                  ElevatedButton(
                    onPressed: rollDice,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC53D14),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(132, 48),
                    ),
                    child: const Text('Roll Dice'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
