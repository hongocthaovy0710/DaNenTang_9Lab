import 'dart:math' show min;

import 'package:flutter_test/flutter_test.dart';
import 'package:lab06_quizzler/main.dart';
import 'package:material_ui/material_ui.dart';

const firstQuestion = 'Việt Nam có đường biên giới với Campuchia.';
const lastQuestion = 'Thái Bình Dương là đại dương lớn nhất thế giới.';

Finder get answerButtons => find.byType(TextButton);
Finder get correctIcons => find.byIcon(Icons.check);
Finder get wrongIcons => find.byIcon(Icons.close);

void main() {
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

  for (final size in viewports) {
    testWidgets('Bố cục ${size.width.toInt()} × ${size.height.toInt()}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const QuizzlerApp());
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(app.debugShowCheckedModeBanner, isFalse);
      expect(scaffold.backgroundColor, const Color(0xFF212121));

      final question = find.text(firstQuestion);
      expect(tester.widget<Text>(question).textAlign, TextAlign.center);
      expect(tester.getCenter(question).dx, closeTo(size.width / 2, 0.01));
      expect(answerButtons, findsNWidgets(2));

      final yes = tester.widget<TextButton>(answerButtons.first);
      final no = tester.widget<TextButton>(answerButtons.last);
      expect(yes.style?.backgroundColor?.resolve({}), const Color(0xFF4CAF50));
      expect(no.style?.backgroundColor?.resolve({}), const Color(0xFFF44336));
      expect(yes.style?.shape?.resolve({}), isA<StadiumBorder>());
      expect(no.style?.shape?.resolve({}), isA<StadiumBorder>());
      final yesRect = tester.getRect(answerButtons.first);
      final noRect = tester.getRect(answerButtons.last);
      expect(yesRect.size, noRect.size);
      expect(yesRect.width, min(size.width - 32, 560));
      expect(yesRect.top, greaterThan(tester.getRect(question).bottom));
      expect(noRect.top, greaterThan(yesRect.bottom));
      final scores = find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.horizontal,
      );
      expect(tester.getTopLeft(scores).dy, greaterThan(noRect.bottom));
      expect(correctIcons, findsNothing);
      expect(wrongIcons, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Chấm cả bốn trường hợp và giữ kết quả theo thứ tự', (
    tester,
  ) async {
    await tester.pumpWidget(const QuizzlerApp());
    const picks = ['Đúng', 'Đúng', 'Sai', 'Sai'];
    const next = [
      'Mặt Trời quay quanh Trái Đất.',
      'Flutter sử dụng ngôn ngữ Dart.',
      'Một tuần có 8 ngày.',
      'Tokyo là thủ đô của Nhật Bản.',
    ];

    for (var index = 0; index < picks.length; index++) {
      await tester.tap(find.text(picks[index]));
      await tester.pump();
      expect(find.text(next[index]), findsOneWidget);
      expect(find.byType(Icon), findsNWidgets(index + 1));
    }

    final icons = tester.widgetList<Icon>(find.byType(Icon)).toList();
    expect(icons.map((icon) => icon.icon), [
      Icons.check,
      Icons.close,
      Icons.close,
      Icons.check,
    ]);
    expect(icons.map((icon) => icon.color), [
      Colors.green,
      Colors.red,
      Colors.red,
      Colors.green,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Khóa câu cuối, reset sau 400 ms và chơi được nhiều vòng', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const QuizzlerApp());
    for (var round = 0; round < 2; round++) {
      expect(find.text(firstQuestion), findsOneWidget);
      for (var index = 0; index < 9; index++) {
        await tester.tap(find.text('Đúng'));
        await tester.pump();
      }

      expect(find.text(lastQuestion), findsOneWidget);
      await tester.tap(find.text('Sai'));
      await tester.tap(find.text('Đúng'));
      await tester.pump();
      expect(find.byType(Icon), findsNWidgets(10));
      expect(tester.widget<Icon>(find.byType(Icon).last).icon, Icons.close);
      expect(tester.widget<TextButton>(answerButtons.first).onPressed, isNull);
      expect(tester.widget<TextButton>(answerButtons.last).onPressed, isNull);

      await tester.pump(const Duration(milliseconds: 399));
      expect(find.text(lastQuestion), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      expect(find.text(firstQuestion), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
      expect(
        tester.widget<TextButton>(answerButtons.first).onPressed,
        isNotNull,
      );
      expect(
        tester.widget<TextButton>(answerButtons.last).onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Hủy màn hình khi chờ reset không gọi setState muộn', (
    tester,
  ) async {
    await tester.pumpWidget(const QuizzlerApp());
    for (var index = 0; index < 10; index++) {
      await tester.tap(find.text('Đúng'));
      await tester.pump();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
