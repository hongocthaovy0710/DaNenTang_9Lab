import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'story_brain.dart';

void main() {
  runApp(const DestiniApp());
}

class DestiniApp extends StatelessWidget {
  const DestiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Destini',
      debugShowCheckedModeBanner: false,
      home: StoryPage(),
    );
  }
}

class StoryPage extends StatefulWidget {
  const StoryPage({super.key});

  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> {
  final StoryBrain storyBrain = StoryBrain();
  final ScrollController _scrollController = ScrollController();

  void choose(int choiceNumber) {
    // setState cập nhật đoạn truyện, nhãn nút và trạng thái Visibility.
    setState(() {
      storyBrain.nextStory(choiceNumber);
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget buildChoice({
    required String label,
    required Color color,
    required int number,
  }) {
    return TextButton(
      onPressed: () => choose(number),
      style: TextButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: const StadiumBorder(),
        alignment: Alignment.centerLeft,
      ),
      child: Text(
        label,
        softWrap: true,
        style: const TextStyle(fontSize: 15, height: 1.3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06172F),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Container(
          // Ảnh cục bộ phủ kín màn hình, kể cả vùng ngoài SafeArea.
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('images/background.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: LayoutBuilder(
                    builder: (context, viewport) {
                      return SingleChildScrollView(
                        controller: _scrollController,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: viewport.maxHeight,
                          ),
                          // Bố cục căn giữa khi đủ cao và cuộn khi nội dung dài.
                          child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 20,
                                      ),
                                      child: Semantics(
                                        liveRegion: true,
                                        child: Text(
                                          storyBrain.getStory(),
                                          textAlign: TextAlign.left,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            height: 1.5,
                                            shadows: [
                                              Shadow(
                                                color: Color(0xA8001327),
                                                blurRadius: 4,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                buildChoice(
                                  label: storyBrain.getChoice1(),
                                  color: const Color(0xFFF44336),
                                  number: 1,
                                ),
                                // Ẩn cả nút và khoảng cách bên trên ở đoạn kết.
                                Visibility(
                                  visible: storyBrain.buttonShouldBeVisible(),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const SizedBox(height: 10),
                                      buildChoice(
                                        label: storyBrain.getChoice2(),
                                        color: const Color(0xFF2196F3),
                                        number: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
