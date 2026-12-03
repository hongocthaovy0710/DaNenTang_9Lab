import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab07_destini/main.dart';
import 'package:material_ui/material_ui.dart';

const opening =
    'Xe của bạn bị xẹp lốp trên một con đường vắng. Bạn quyết định đi nhờ xe. Một chiếc xe tải màu gỉ sét dừng lại bên cạnh bạn. Một người đàn ông với đôi mắt vô hồn mở cửa xe và hỏi: "Cần đi nhờ không?"';
const longChoice =
    'Khoan đã, tốt hơn là tôi nên hỏi anh ta trước xem anh ta có phải là kẻ giết người không.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PNG nền dọc 1080 × 1920 giải mã được', () async {
    final data = await rootBundle.load('images/background.png');
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    final frame = await codec.getNextFrame();
    try {
      expect(frame.image.width, 1080);
      expect(frame.image.height, 1920);
    } finally {
      frame.image.dispose();
      codec.dispose();
    }
  });

  for (final viewport in [
    const Size(320, 568),
    const Size(375, 667),
    const Size(390, 844),
    const Size(430, 932),
    const Size(768, 1024),
    const Size(1280, 800),
    const Size(1920, 1080),
    const Size(844, 390),
    const Size(640, 240),
  ]) {
    testWidgets(
      'Bố cục ${viewport.width.toInt()} × ${viewport.height.toInt()}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = viewport;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(const DestiniApp());

        final background = find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).image?.image ==
                  const AssetImage('images/background.png'),
        );
        expect(tester.getSize(background), viewport);
        final decoration =
            tester.widget<Container>(background).decoration! as BoxDecoration;
        expect(decoration.image?.fit, BoxFit.cover);
        expect(
          tester
              .widget<MaterialApp>(find.byType(MaterialApp))
              .debugShowCheckedModeBanner,
          isFalse,
        );
        expect(find.byType(AppBar), findsNothing);

        final paragraph = tester.widget<Text>(find.text(opening));
        expect(paragraph.textAlign, TextAlign.left);
        expect(paragraph.style?.color, Colors.white);
        final choice = tester.widget<Text>(find.text(longChoice));
        expect(choice.softWrap, isTrue);
        expect(choice.maxLines, isNull);
        final buttons = find.byType(TextButton);
        expect(buttons, findsNWidgets(2));
        final first = tester.widget<TextButton>(buttons.first);
        final second = tester.widget<TextButton>(buttons.last);
        expect(
          first.style?.backgroundColor?.resolve({}),
          const Color(0xFFF44336),
        );
        expect(
          second.style?.backgroundColor?.resolve({}),
          const Color(0xFF2196F3),
        );
        expect(first.style?.shape?.resolve({}), isA<StadiumBorder>());
        expect(second.style?.shape?.resolve({}), isA<StadiumBorder>());
        final firstRect = tester.getRect(buttons.first);
        final secondRect = tester.getRect(buttons.last);
        expect(firstRect.width, secondRect.width);
        expect(firstRect.width, lessThanOrEqualTo(600));
        expect(firstRect.center.dx, closeTo(viewport.width / 2, 0.01));
        expect(secondRect.top, greaterThan(firstRect.bottom));
        await tester.ensureVisible(buttons.last);
        expect(buttons.last.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Chơi nhánh 1, ẩn nút phụ ở kết thúc và mở lại', (tester) async {
    await tester.pumpWidget(const DestiniApp());
    final buttons = find.byType(TextButton);
    for (final choice in [2, 2]) {
      await tester.tap(buttons.at(choice - 1));
      await tester.pump();
    }
    expect(
      find.text(
        'Bạn quyết định không lên xe. Một lúc sau, xe cứu hộ đến và giúp bạn thay lốp. Bạn trở về nhà an toàn.',
      ),
      findsOneWidget,
    );
    expect(buttons, findsOneWidget);
    expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bắt đầu lại'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu lại'));
    await tester.pump();
    expect(find.text(opening), findsOneWidget);
    expect(buttons, findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Chơi nhánh 2, ẩn nút phụ ở kết thúc và mở lại', (tester) async {
    await tester.pumpWidget(const DestiniApp());
    final buttons = find.byType(TextButton);
    for (final choice in [1, 1]) {
      await tester.tap(buttons.at(choice - 1));
      await tester.pump();
    }
    expect(
      find.text(
        'Người đàn ông mở chiếc hộp. Bên trong chỉ là những dụng cụ sửa xe. Ông ấy giúp bạn thay lốp và bạn cảm ơn ông ấy.',
      ),
      findsOneWidget,
    );
    expect(buttons, findsOneWidget);
    expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bắt đầu lại'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu lại'));
    await tester.pump();
    expect(find.text(opening), findsOneWidget);
    expect(buttons, findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Chơi nhánh 3, ẩn nút phụ ở kết thúc và mở lại', (tester) async {
    await tester.pumpWidget(const DestiniApp());
    final buttons = find.byType(TextButton);
    for (final choice in [1, 2]) {
      await tester.tap(buttons.at(choice - 1));
      await tester.pump();
    }
    expect(
      find.text(
        'Chiếc xe đưa bạn đến một trạm xăng gần đó. Bạn gọi người thân đến đón và kết thúc chuyến phiêu lưu.',
      ),
      findsOneWidget,
    );
    expect(buttons, findsOneWidget);
    expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bắt đầu lại'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu lại'));
    await tester.pump();
    expect(find.text(opening), findsOneWidget);
    expect(buttons, findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Chơi nhánh 4, ẩn nút phụ ở kết thúc và mở lại', (tester) async {
    await tester.pumpWidget(const DestiniApp());
    final buttons = find.byType(TextButton);
    for (final choice in [2, 1, 1]) {
      await tester.tap(buttons.at(choice - 1));
      await tester.pump();
    }
    expect(
      find.text(
        'Người đàn ông mở chiếc hộp. Bên trong chỉ là những dụng cụ sửa xe. Ông ấy giúp bạn thay lốp và bạn cảm ơn ông ấy.',
      ),
      findsOneWidget,
    );
    expect(buttons, findsOneWidget);
    expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bắt đầu lại'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu lại'));
    await tester.pump();
    expect(find.text(opening), findsOneWidget);
    expect(buttons, findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Chơi nhánh 5, ẩn nút phụ ở kết thúc và mở lại', (tester) async {
    await tester.pumpWidget(const DestiniApp());
    final buttons = find.byType(TextButton);
    for (final choice in [2, 1, 2]) {
      await tester.tap(buttons.at(choice - 1));
      await tester.pump();
    }
    expect(
      find.text(
        'Chiếc xe đưa bạn đến một trạm xăng gần đó. Bạn gọi người thân đến đón và kết thúc chuyến phiêu lưu.',
      ),
      findsOneWidget,
    );
    expect(buttons, findsOneWidget);
    expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bắt đầu lại'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu lại'));
    await tester.pump();
    expect(find.text(opening), findsOneWidget);
    expect(buttons, findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
