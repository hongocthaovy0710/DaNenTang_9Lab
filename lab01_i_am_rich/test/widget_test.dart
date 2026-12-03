import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab01_i_am_rich/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Ảnh PNG được đóng gói và giải mã được', () async {
    final imageData = await rootBundle.load('images/diamond.png');
    final codec = await ui.instantiateImageCodec(
      imageData.buffer.asUint8List(
        imageData.offsetInBytes,
        imageData.lengthInBytes,
      ),
    );
    addTearDown(codec.dispose);

    final frame = await codec.getNextFrame();
    addTearDown(frame.image.dispose);
    expect(frame.image.width, greaterThan(frame.image.height));
  });

  const screenSizes = [
    Size(320, 568),
    Size(375, 667),
    Size(390, 844),
    Size(430, 932),
    Size(768, 1024),
    Size(1280, 800),
    Size(1920, 1080),
  ];

  for (final screenSize in screenSizes) {
    testWidgets('Giao diện ở chiều rộng ${screenSize.width.toInt()} px', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = screenSize;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const IAmRichApp());
      final appBarFinder = find.byType(AppBar);
      final titleFinder = find.text('I Am Rich');
      final imageFinder = find.byType(Image);

      expect(titleFinder, findsOneWidget);
      expect(imageFinder, findsOneWidget);
      expect(find.byType(CheckedModeBanner), findsNothing);
      expect(
        tester
            .widget<MaterialApp>(find.byType(MaterialApp))
            .debugShowCheckedModeBanner,
        isFalse,
      );

      final appBar = tester.widget<AppBar>(appBarFinder);
      expect(appBar.backgroundColor, const Color(0xFFFF9800));
      expect(appBar.foregroundColor, Colors.black);
      expect(appBar.centerTitle, isTrue);
      expect(
        tester.getCenter(titleFinder).dx,
        closeTo(screenSize.width / 2, 0.01),
      );
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        const Color(0xFFFFF7FF),
      );

      final diamond = tester.widget<Image>(imageFinder);
      expect(diamond.image, const AssetImage('images/diamond.png'));
      expect(diamond.fit, BoxFit.contain);
      expect(
        tester.getSize(imageFinder).width,
        closeTo(math.min(screenSize.width * 0.73, 330.0), 0.01),
      );

      final bodyTop = tester.getBottomLeft(appBarFinder).dy;
      final bodyCenter = Offset(
        screenSize.width / 2,
        (bodyTop + screenSize.height) / 2,
      );
      expect(tester.getCenter(imageFinder), bodyCenter);
      expect(tester.takeException(), isNull);
    });
  }
}
