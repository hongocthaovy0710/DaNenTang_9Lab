import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab03_dice/main.dart';
import 'package:material_ui/material_ui.dart';

List<String> visibleDice(WidgetTester tester) {
  return tester
      .widgetList<Image>(find.byType(Image))
      .map((image) => (image.image as AssetImage).assetName)
      .toList();
}

class SequenceRandom implements Random {
  SequenceRandom(Iterable<int> values) : _values = values.iterator;

  final Iterator<int> _values;

  @override
  int nextInt(int max) {
    expect(max, 6);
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

  test('Sáu PNG trong suốt, 256 px và đúng số chấm', () async {
    for (var number = 1; number <= 6; number++) {
      final data = await rootBundle.load('assets/dice$number.png');
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      try {
        expect(frame.image.width, 256);
        expect(frame.image.height, 256);
        final rgba = (await frame.image.toByteData())!;
        expect(rgba.getUint8(3), 0);
        var pips = 0;
        for (final y in [76, 128, 180]) {
          for (final x in [76, 128, 180]) {
            final pixel = rgba.getUint32((256 * y + x) * 4);
            if (pixel == 0xF87727FF) pips++;
          }
        }
        expect(pips, number);
      } finally {
        frame.image.dispose();
        codec.dispose();
      }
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
  ];

  for (final viewport in viewports) {
    testWidgets('Bố cục ở chiều rộng ${viewport.width.toInt()} px', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = viewport;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const DiceApp());
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      expect(find.text('Dice'), findsOneWidget);
      expect(app.debugShowCheckedModeBanner, isFalse);
      expect(appBar.centerTitle, isTrue);
      expect(appBar.backgroundColor, Colors.white);
      expect(appBar.foregroundColor, Colors.black);
      expect(scaffold.backgroundColor, Colors.white);
      expect(visibleDice(tester), ['assets/dice6.png', 'assets/dice4.png']);

      final dice = find.byType(Image);
      final left = tester.getRect(dice.first);
      final right = tester.getRect(dice.last);
      final button = tester.getRect(
        find.widgetWithText(ElevatedButton, 'Roll Dice'),
      );
      expect(left.size, right.size);
      expect(left.width, left.height);
      expect(left.top, right.top);
      expect(right.left - left.right, 24);
      expect(left.width, lessThanOrEqualTo(164));
      expect((left.left + right.right) / 2, viewport.width / 2);
      expect(button.center.dx, viewport.width / 2);
      expect(button.top, greaterThan(left.bottom));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Nút và cả hai ảnh cập nhật cặp xúc xắc', (tester) async {
    await tester.pumpWidget(
      DiceApp(random: SequenceRandom([0, 5, 3, 1, 2, 2, 2, 2])),
    );
    final button = find.widgetWithText(ElevatedButton, 'Roll Dice');
    final dice = find.byType(Image);
    expect(visibleDice(tester), ['assets/dice6.png', 'assets/dice4.png']);

    await tester.tap(button);
    await tester.pump();
    expect(visibleDice(tester), ['assets/dice1.png', 'assets/dice6.png']);

    await tester.tap(dice.first);
    await tester.pump();
    expect(visibleDice(tester), ['assets/dice4.png', 'assets/dice2.png']);

    await tester.tap(dice.last);
    await tester.pump();
    expect(visibleDice(tester), ['assets/dice3.png', 'assets/dice3.png']);

    await tester.tap(button);
    await tester.pump();
    expect(visibleDice(tester), ['assets/dice3.png', 'assets/dice3.png']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lắc 60 lượt liên tục với nguồn ngẫu nhiên xác định', (
    tester,
  ) async {
    const seed = 271;
    final expected = Random(seed);
    await tester.pumpWidget(DiceApp(random: Random(seed)));
    final button = find.widgetWithText(ElevatedButton, 'Roll Dice');

    for (var roll = 0; roll < 60; roll++) {
      await tester.tap(button);
      await tester.pump();
      final left = expected.nextInt(6) + 1;
      final right = expected.nextInt(6) + 1;
      expect(visibleDice(tester), [
        'assets/dice$left.png',
        'assets/dice$right.png',
      ]);
    }
    expect(tester.takeException(), isNull);
  });
}
