import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const IAmRichApp());
}

class IAmRichApp extends StatelessWidget {
  const IAmRichApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'I Am Rich',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const IAmRichPage(),
    );
  }
}

class IAmRichPage extends StatelessWidget {
  const IAmRichPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FF),
      appBar: AppBar(
        title: const Text('I Am Rich'),
        centerTitle: true,
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Ảnh chiếm 73% bề ngang trên điện thoại, tối đa 330 px.
            final imageWidth = math.min(constraints.maxWidth * 0.73, 330.0);

            return Center(
              child: Image.asset(
                'images/diamond.png',
                width: imageWidth,
                fit: BoxFit.contain,
                semanticLabel: 'Viên kim cương màu xanh dương',
              ),
            );
          },
        ),
      ),
    );
  }
}
