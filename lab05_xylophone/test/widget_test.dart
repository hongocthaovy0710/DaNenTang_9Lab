import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab05_xylophone/main.dart';
import 'package:material_ui/material_ui.dart';

class FakePlayer implements AudioPlayer {
  FakePlayer(this.events);

  final List<String> events;
  String? asset;
  Completer<void>? delayedResume;
  bool failNextResume = false;
  bool disposed = false;

  @override
  PlayerState state = PlayerState.stopped;

  @override
  Future<void> setReleaseMode(ReleaseMode mode) async {
    expect(mode, ReleaseMode.stop);
  }

  @override
  Future<void> setSource(Source source) async {
    asset = (source as AssetSource).path;
  }

  @override
  Future<void> resume() async {
    if (failNextResume) {
      failNextResume = false;
      throw StateError('Lỗi thử nghiệm');
    }
    events.add('play $asset');
    await delayedResume?.future;
    state = PlayerState.playing;
  }

  @override
  Future<void> seek(Duration position) async {
    expect(position, Duration.zero);
    events.add('restart $asset');
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Bảy WAV có PCM thực, đúng cao độ và phần đuôi giảm dần', () async {
    const pitches = [261.63, 293.66, 329.63, 349.23, 392.0, 440.0, 493.88];
    for (var index = 0; index < pitches.length; index++) {
      final wav = await rootBundle.load('assets/note${index + 1}.wav');
      expect(wav.getUint32(0), 0x52494646); // RIFF
      expect(wav.getUint32(8), 0x57415645); // WAVE
      expect(wav.getUint16(20, Endian.little), 1); // PCM
      expect(wav.getUint16(22, Endian.little), 1); // mono
      final rate = wav.getUint32(24, Endian.little);
      expect(rate, 44100);
      expect(wav.getUint16(34, Endian.little), 16);
      final samples = wav.getUint32(40, Endian.little) ~/ 2;
      expect(samples / rate, closeTo(0.68, 0.01));
      expect(wav.lengthInBytes, samples * 2 + 44);
      int sample(int i) => wav.getInt16(44 + i * 2, Endian.little);
      var crossings = 0;
      var peak = 0;
      for (var i = 0; i < samples; i++) {
        peak = max(peak, sample(i).abs());
        if (i >= 6615 && i < 19845 && sample(i - 1) <= 0 && sample(i) > 0) {
          crossings++;
        }
      }
      expect(crossings / 0.3, closeTo(pitches[index], 4));
      expect(peak, inInclusiveRange(19500, 23500));
      expect(sample(samples - 1), 0);
    }
  });

  const viewports = [
    Size(320, 568),
    Size(375, 667),
    Size(390, 844),
    Size(430, 932),
    Size(768, 1024),
    Size(1280, 800),
    Size(1920, 1080),
    Size(844, 390),
  ];
  const palette = [
    Color(0xFFF44336),
    Color(0xFFFF9800),
    Color(0xFFFFEB3B),
    Color(0xFF4CAF50),
    Color(0xFF009688),
    Color(0xFF2196F3),
    Color(0xFF9C27B0),
  ];

  for (final size in viewports) {
    testWidgets(
      'Bảy phím ở kích thước ${size.width.toInt()} × ${size.height.toInt()}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        final events = <String>[];
        await tester.pumpWidget(
          XylophoneApp(createPlayer: () => FakePlayer(events)),
        );
        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        final bar = tester.widget<AppBar>(find.byType(AppBar));
        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        final keys = find.byType(TextButton);
        expect(app.debugShowCheckedModeBanner, isFalse);
        expect(bar.toolbarHeight, 0);
        expect(bar.title, isNull);
        expect(scaffold.backgroundColor, Colors.black);
        expect(keys, findsNWidgets(7));

        final first = tester.getRect(keys.first);
        Rect? previous;
        for (var index = 0; index < 7; index++) {
          final key = tester.widget<TextButton>(keys.at(index));
          expect(key.style?.backgroundColor?.resolve({}), palette[index]);
          expect(key.style?.shape?.resolve({}), isA<StadiumBorder>());
          expect(
            find.descendant(of: keys.at(index), matching: find.byType(Text)),
            findsNothing,
          );
          final rect = tester.getRect(keys.at(index));
          expect(rect.height, closeTo(first.height, 0.01));
          expect(rect.width, min(size.width - 16, 560));
          expect(rect.center.dx, closeTo(size.width / 2, 0.01));
          if (previous != null) {
            expect(rect.top - previous.bottom, closeTo(4, 0.01));
          }
          previous = rect;
        }
        expect(find.bySemanticsLabel('Đô (C4)'), findsOneWidget);
        expect(find.bySemanticsLabel('Si (B4)'), findsOneWidget);
        expect(events, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Mỗi phím dùng đúng WAV và giải phóng đủ bảy player', (
    tester,
  ) async {
    final events = <String>[];
    final players = <FakePlayer>[];
    await tester.pumpWidget(
      XylophoneApp(
        createPlayer: () {
          final player = FakePlayer(events);
          players.add(player);
          return player;
        },
      ),
    );
    await tester.pump();
    expect(players, hasLength(7));
    expect(events, isEmpty);
    final keys = find.byType(TextButton);
    for (var index = 0; index < 7; index++) {
      await tester.tap(keys.at(index));
    }
    await tester.pump();
    expect(events, [
      for (var number = 1; number <= 7; number++) 'play note$number.wav',
    ]);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(players.every((player) => player.disposed), isTrue);
  });

  testWidgets('Chạm nhanh, phát lại từ đầu và phục hồi sau lỗi', (
    tester,
  ) async {
    final events = <String>[];
    final players = <FakePlayer>[];
    await tester.pumpWidget(
      XylophoneApp(
        createPlayer: () {
          final player = FakePlayer(events);
          players.add(player);
          return player;
        },
      ),
    );
    await tester.pump();
    final delayed = Completer<void>();
    players[0].delayedResume = delayed;
    final keys = find.byType(TextButton);

    await tester.tap(keys.first);
    await tester.tap(keys.first);
    await tester.tap(keys.last);
    await tester.pump();
    expect(events, ['play note1.wav', 'play note7.wav']);

    delayed.complete();
    await tester.pump();
    expect(events, [
      'play note1.wav',
      'play note7.wav',
      'restart note1.wav',
      'play note1.wav',
    ]);

    players[1].failNextResume = true;
    await tester.tap(keys.at(1));
    await tester.tap(keys.at(1));
    await tester.pump();
    expect(events.last, 'play note2.wav');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Màn hình rất thấp cuộn được đến phím cuối', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(640, 132);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(XylophoneApp(createPlayer: () => FakePlayer([])));
    final last = find.byType(TextButton).last;
    expect(last.hitTestable(), findsNothing);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -90));
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
