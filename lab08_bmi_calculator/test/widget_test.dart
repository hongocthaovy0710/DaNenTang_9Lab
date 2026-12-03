import 'package:flutter_test/flutter_test.dart';
import 'package:lab08_bmi_calculator/main.dart';
import 'package:lab08_bmi_calculator/constants.dart';
import 'package:lab08_bmi_calculator/components/bottom_button.dart';
import 'package:lab08_bmi_calculator/components/icon_content.dart';
import 'package:lab08_bmi_calculator/components/reusable_card.dart';
import 'package:lab08_bmi_calculator/components/round_icon_button.dart';
import 'package:material_ui/material_ui.dart';

Future<void> tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void setHeight(WidgetTester tester, double value) {
  tester.widget<Slider>(find.byType(Slider)).onChanged!(value);
}

void main() {
  for (final size in [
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
      'Hai màn hình tại ${size.width.toInt()} × ${size.height.toInt()}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.pumpWidget(const BmiApp());
        expect(find.text('BMI CALCULATOR'), findsOneWidget);
        expect(
          tester
              .widget<MaterialApp>(find.byType(MaterialApp))
              .debugShowCheckedModeBanner,
          isFalse,
        );
        expect(find.byType(ReusableCard), findsNWidgets(5));
        expect(find.byType(IconContent), findsNWidgets(2));
        expect(find.byType(RoundIconButton), findsNWidgets(4));
        expect(find.byIcon(Icons.male), findsOneWidget);
        expect(find.byIcon(Icons.female), findsOneWidget);
        expect(find.text('190'), findsOneWidget);
        expect(find.text('60'), findsOneWidget);
        expect(find.text('30'), findsOneWidget);
        expect(find.text('CALCULATE').hitTestable(), findsOneWidget);
        expect(
          tester.getSize(find.byType(BottomButton)).width,
          lessThanOrEqualTo(kContentWidth),
        );
        expect(tester.takeException(), isNull);

        await tap(tester, 'CALCULATE');
        expect(find.text('BMI CALCULATOR RESULTS'), findsOneWidget);
        expect(find.text('Your Result'), findsOneWidget);
        expect(find.text('16.6'), findsOneWidget);
        expect(find.text('UNDERWEIGHT'), findsOneWidget);
        expect(find.textContaining('below the reference'), findsOneWidget);
        expect(find.text('RE-CALCULATE').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tap(tester, 'RE-CALCULATE');
        expect(find.text('190'), findsOneWidget);
      },
    );
  }

  testWidgets('Chuyển giới tính, cập nhật giá trị, tính lại và giữ state', (
    tester,
  ) async {
    await tester.pumpWidget(const BmiApp());
    List<Color> colours() => tester
        .widgetList<ReusableCard>(find.byType(ReusableCard))
        .take(2)
        .map((card) => card.colour)
        .toList();
    expect(colours(), [kActiveCardColour, kInactiveCardColour]);
    await tap(tester, 'FEMALE');
    expect(colours(), [kInactiveCardColour, kActiveCardColour]);
    final slider = tester.widget<Slider>(find.byType(Slider));
    expect((slider.min, slider.max, slider.divisions), (120.0, 220.0, 100));
    setHeight(tester, 120);
    await tester.pump();
    expect(find.text('120'), findsOneWidget);
    setHeight(tester, 220);
    await tester.pump();
    expect(find.text('220'), findsOneWidget);
    setHeight(tester, 170);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byTooltip('Increase WEIGHT'));
      await tester.pump();
    }
    await tester.tap(find.byTooltip('Increase AGE'));
    await tester.pump();
    expect(find.text('31'), findsOneWidget);
    await tap(tester, 'CALCULATE');
    expect(find.text('22.5'), findsOneWidget);
    expect(find.text('NORMAL'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('170'), findsOneWidget);
    expect(find.text('65'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    expect(colours(), [kInactiveCardColour, kActiveCardColour]);

    await tester.tap(find.byTooltip('Decrease WEIGHT'));
    await tester.tap(find.byTooltip('Decrease AGE'));
    await tester.pump();
    await tap(tester, 'CALCULATE');
    expect(find.text('22.1'), findsOneWidget);
    await tap(tester, 'RE-CALCULATE');
    expect(find.text('64'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('Nút bị khóa tại giới hạn cân nặng và tuổi', (tester) async {
    await tester.pumpWidget(const BmiApp());
    RoundIconButton button(String label) => tester.widget<RoundIconButton>(
      find.byWidgetPredicate(
        (widget) => widget is RoundIconButton && widget.tooltip == label,
      ),
    );
    Future<void> press(String label, int count) async {
      for (var i = 0; i < count; i++) {
        button(label).onPressed!();
        await tester.pump();
      }
    }

    // Mô phỏng các lần bấm với mỗi frame cập nhật để nút kiểm tra giới hạn.
    for (final (label, count, expected) in [
      ('Decrease WEIGHT', 40, '20'),
      ('Increase WEIGHT', 280, '300'),
      ('Decrease AGE', 12, '18'),
      ('Increase AGE', 82, '100'),
    ]) {
      await press(label, count);
      await tester.pump();
      expect(find.text(expected), findsOneWidget);
      expect(button(label).onPressed, isNull);
    }
  });
}
