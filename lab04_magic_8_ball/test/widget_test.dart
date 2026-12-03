import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab04_magic_8_ball/main.dart';
import 'package:material_ui/material_ui.dart';

String visibleBall(WidgetTester tester) {
  final image = tester.widget<Image>(find.byType(Image));
  return (image.image as AssetImage).assetName;
}

class SequenceRandom implements Random {
  SequenceRandom(Iterable<int> values) : _values = values.iterator;

  final Iterator<int> _values;

  @override
  int nextInt(int max) {
    expect(max, 5);
    expect(_values.moveNext(), isTrue);
    return _values.current;
  }

  @override
  bool nextBool() => throw UnsupportedError('nextBool');

  @override
  double nextDouble() => throw UnsupportedError('nextDouble');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Năm ảnh PNG đồng nhất ngoài cửa sổ, có chữ xanh và nền trong suốt',
    () async {
      const size = 512;
      ByteData? first;
      final letterMasks = <String>{};

      for (var number = 1; number <= 5; number++) {
        final asset = await rootBundle.load('assets/ball$number.png');
        final codec = await ui.instantiateImageCodec(
          asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
        );
        final frame = await codec.getNextFrame();
        try {
          expect(frame.image.width, size);
          expect(frame.image.height, size);
          final rgba = (await frame.image.toByteData())!;
          expect(rgba.getUint8(3), 0);
          first ??= rgba;
          final letters = StringBuffer();
          for (var y = 0; y < size; y++) {
            for (var x = 0; x < size; x++) {
              final offset = (y * size + x) * 4;
              if (y < 192 || y >= 320 || x < 128 || x >= 384) {
                if (rgba.getUint32(offset) != first.getUint32(offset)) {
                  fail('Image $number differs outside the text area at $x,$y');
                }
              } else if (rgba.getUint8(offset + 1) > 185 &&
                  rgba.getUint8(offset + 2) > 210) {
                letters.write('$offset,');
              }
            }
          }
          expect(letters.length, greaterThan(100));
          expect(letterMasks.add(letters.toString()), isTrue);
        } finally {
          frame.image.dispose();
          codec.dispose();
        }
      }
    },
  );

  const viewports = [
    Size(320, 568),
    Size(375, 667),
    Size(390, 844),
    Size(430, 932),
    Size(768, 1024),
    Size(1280, 800),
    Size(1920, 1080),
    Size(844, 390),
    Size(640, 240),
  ];

  for (final viewport in viewports) {
    testWidgets(
      'Bố cục ${viewport.width.toInt()} × ${viewport.height.toInt()}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = viewport;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(const Magic8BallApp());
        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        final bar = tester.widget<AppBar>(find.byType(AppBar));
        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        final image = find.byType(Image);
        expect(find.text('Ask Me Anything'), findsOneWidget);
        expect(bar.centerTitle, isFalse);
        expect(bar.backgroundColor, const Color(0xFFCEB8F8));
        expect(scaffold.backgroundColor, const Color(0xFFFCF5FF));
        expect(app.debugShowCheckedModeBanner, isFalse);
        expect(find.byType(TextButton), findsOneWidget);
        expect(visibleBall(tester), 'assets/ball1.png');

        final rect = tester.getRect(image);
        final bottomOfBar = tester.getRect(find.byType(AppBar)).bottom;
        expect(rect.width, closeTo(rect.height, 0.001));
        expect(rect.width, lessThanOrEqualTo(330));
        expect(rect.center.dx, viewport.width / 2);
        expect(rect.center.dy, (bottomOfBar + viewport.height) / 2);
        expect(rect.bottom, lessThanOrEqualTo(viewport.height));
        expect(tester.widget<Image>(image).fit, BoxFit.contain);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Chạm ảnh chọn được cả năm câu và có thể lặp lại', (
    tester,
  ) async {
    await tester.pumpWidget(
      Magic8BallApp(random: SequenceRandom([1, 2, 3, 4, 4, 0])),
    );

    final ball = find.byType(Image);
    final initial = tester.getRect(ball);
    const orderedAnswers = {
      2: 'NO.',
      3: 'ASK AGAIN LATER.',
      4: 'YES.',
      5: 'I HAVE NO IDEA.',
      1: 'THE ANSWER IS YES.',
    };
    for (final number in [2, 3, 4, 5, 5, 1]) {
      // Chạm trong ảnh ở xa tâm để kiểm tra cả vùng quả cầu có thể nhấn.
      await tester.tapAt(initial.center + Offset(initial.width / 4, 0));
      await tester.pump();
      expect(visibleBall(tester), 'assets/ball$number.png');
      expect(tester.getRect(ball), initial);
      expect(
        find.bySemanticsLabel(
          RegExp('Current answer: ${orderedAnswers[number]}'),
        ),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Chạm 60 lần liên tiếp với Random có seed', (tester) async {
    final expected = Random(41);
    await tester.pumpWidget(Magic8BallApp(random: Random(41)));
    final ball = find.byType(Image);

    for (var tap = 0; tap < 60; tap++) {
      await tester.tap(ball);
      await tester.pump();
      final number = expected.nextInt(5) + 1;
      expect(visibleBall(tester), 'assets/ball$number.png');
    }
    expect(tester.takeException(), isNull);
  });
}
