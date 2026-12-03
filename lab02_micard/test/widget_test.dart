import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab02_micard/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Ảnh và hai font được đóng gói và tải được', () async {
    final avatar = await rootBundle.load('images/avatar.png');
    final codec = await ui.instantiateImageCodec(
      avatar.buffer.asUint8List(avatar.offsetInBytes, avatar.lengthInBytes),
    );
    addTearDown(codec.dispose);
    final frame = await codec.getNextFrame();
    addTearDown(frame.image.dispose);
    expect(frame.image.width, frame.image.height);

    for (final font in {
      'Pacifico': 'fonts/Pacifico-Regular.ttf',
      'Source Sans 3': 'fonts/SourceSans3-Regular.ttf',
    }.entries) {
      final loader = FontLoader(font.key)..addFont(rootBundle.load(font.value));
      await loader.load();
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
    testWidgets('Danh thiếp ở chiều rộng ${viewport.width.toInt()} px', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = viewport;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MiCardApp());
      final material = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(material.debugShowCheckedModeBanner, isFalse);
      expect(scaffold.backgroundColor, const Color(0xFFFF5722));
      expect(tester.widget<AppBar>(find.byType(AppBar)).toolbarHeight, 0);

      final avatar = find.byType(ClipOval);
      final image = tester.widget<Image>(
        find.descendant(of: avatar, matching: find.byType(Image)),
      );
      expect(image.image, const AssetImage('images/avatar.png'));
      expect(image.fit, BoxFit.cover);
      expect(tester.getSize(avatar), const Size.square(104));
      expect(tester.getCenter(avatar).dx, viewport.width / 2);

      final name = find.text('Thao Vy');
      final role = find.text('FLUTTER DEVELOPER');
      final phone = find.text('+84 900 000 000');
      final email = find.text('vyhnt.23it@vku.udn.vn');
      expect(tester.widget<Text>(name).style?.fontFamily, 'Pacifico');
      expect(tester.widget<Text>(role).style?.fontFamily, 'Source Sans 3');
      expect(tester.widget<Text>(email).style?.fontFamily, 'Source Sans 3');
      expect(tester.widget<Text>(phone).style?.fontFamily, 'Source Sans 3');

      final cards = find.byType(Card);
      expect(cards, findsNWidgets(2));
      expect(find.byType(ListTile), findsNWidgets(2));
      expect(find.byIcon(CupertinoIcons.phone_fill), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.mail_solid), findsOneWidget);
      final cardRect = tester.getRect(cards.first);
      expect(cardRect.width, viewport.width < 468 ? viewport.width - 48 : 420);
      expect(cardRect.center.dx, viewport.width / 2);
      expect(
        tester.getTopLeft(phone).dy,
        lessThan(tester.getTopLeft(email).dy),
      );
      final contentMiddle =
          (tester.getRect(avatar).top + tester.getRect(cards.last).bottom) / 2;
      expect(contentMiddle, closeTo(viewport.height / 2, 0.5));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Màn hình thấp cuộn được tới email', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 240);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MiCardApp());
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    expect(find.text('vyhnt.23it@vku.udn.vn').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
