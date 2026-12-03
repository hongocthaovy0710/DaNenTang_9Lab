import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const XylophoneApp());
}

class XylophoneApp extends StatelessWidget {
  const XylophoneApp({super.key, this.createPlayer});

  // Cho phép truyền AudioPlayer giả trong widget test.
  final AudioPlayer Function()? createPlayer;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xylophone',
      debugShowCheckedModeBanner: false,
      home: XylophonePage(createPlayer: createPlayer),
    );
  }
}

class XylophonePage extends StatefulWidget {
  const XylophonePage({super.key, this.createPlayer});

  final AudioPlayer Function()? createPlayer;

  @override
  State<XylophonePage> createState() => _XylophonePageState();
}

class _XylophonePageState extends State<XylophonePage> {
  static const colors = [
    Color(0xFFF44336),
    Color(0xFFFF9800),
    Color(0xFFFFEB3B),
    Color(0xFF4CAF50),
    Color(0xFF009688),
    Color(0xFF2196F3),
    Color(0xFF9C27B0),
  ];

  static const labels = [
    'Đô (C4)',
    'Rê (D4)',
    'Mi (E4)',
    'Fa (F4)',
    'Sol (G4)',
    'La (A4)',
    'Si (B4)',
  ];

  late final List<AudioPlayer> _players;
  late final List<Future<void>> _pending;
  final _prepared = List<bool>.filled(labels.length, false);

  @override
  void initState() {
    super.initState();
    // Chuẩn bị một AudioPlayer cho mỗi nốt, chưa phát âm ở bước này.
    final createPlayer = widget.createPlayer ?? AudioPlayer.new;
    _players = List.generate(labels.length, (_) => createPlayer());
    _pending = List.generate(
      labels.length,
      (index) => _prepareNote(index).catchError(_logAudioError),
    );
  }

  Future<void> _prepareNote(int index) async {
    final player = _players[index];
    await player.setReleaseMode(ReleaseMode.stop);
    // AssetSource đã có tiền tố assets/.
    await player.setSource(AssetSource('note${index + 1}.wav'));
    _prepared[index] = true;
  }

  void _logAudioError(Object error) {
    debugPrint('Xylophone audio: $error');
  }

  Future<void> playSound(int noteNumber) {
    final index = noteNumber - 1;
    final player = _players[index];
    // Mỗi nốt có hàng đợi riêng để các phím khác vẫn phát độc lập.
    return _pending[index] = _pending[index]
        .then((_) async {
          if (!mounted) return;
          if (!_prepared[index]) await _prepareNote(index);
          if (!mounted) return;

          if (player.state == PlayerState.playing) {
            await player.seek(Duration.zero);
          }
          if (mounted) await player.resume();
        })
        .catchError(_logAudioError);
  }

  @override
  void dispose() {
    // Đợi lệnh đang dang dở rồi giải phóng các player.
    for (var index = 0; index < _players.length; index++) {
      unawaited(
        _pending[index]
            .whenComplete(_players[index].dispose)
            .catchError(_logAudioError),
      );
    }
    super.dispose();
  }

  Widget buildKey({required Color color, required int noteNumber}) {
    // Expanded chia đều chiều cao. TextButton tạo phản hồi khi chạm.
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Semantics(
          label: labels[noteNumber - 1],
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.black,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: const StadiumBorder(),
              enableFeedback: false,
            ),
            onPressed: () => playSound(noteNumber),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.black,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.black,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: LayoutBuilder(
            builder: (context, viewport) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: SingleChildScrollView(
                    child: SizedBox(
                      height: max(viewport.maxHeight, 7 * 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        // Một buildKey tạo cả bảy phím theo thứ tự màu.
                        children: [
                          for (var index = 0; index < colors.length; index++)
                            buildKey(
                              color: colors[index],
                              noteNumber: index + 1,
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
