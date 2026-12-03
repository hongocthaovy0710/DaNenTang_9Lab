import 'package:flutter_test/flutter_test.dart';
import 'package:lab08_bmi_calculator/calculator_brain.dart';

void main() {
  for (final (height, weight, number, result, phrase) in [
    (190, 60, '16.6', 'Underweight', 'below'),
    (170, 65, '22.5', 'Normal', 'within'),
    (170, 80, '27.7', 'Overweight', 'above'),
    (200, 74, '18.5', 'Normal', 'within'),
    (200, 100, '25.0', 'Overweight', 'above'),
    (205, 105, '25.0', 'Normal', 'within'),
    (202, 105, '25.7', 'Overweight', 'above'),
  ]) {
    test('$height cm / $weight kg → $number $result', () {
      final brain = CalculatorBrain(height: height, weight: weight);
      expect(
        brain.calculateBMIValue(),
        closeTo(weight / ((height / 100) * (height / 100)), 0.0001),
      );
      expect(brain.calculateBMI(), number);
      expect(brain.getResult(), result);
      expect(brain.getInterpretation(), contains(phrase));
    });
  }
  test('Không chia với chiều cao hoặc cân nặng không hợp lệ', () {
    for (final (height, weight) in [(0, 60), (-1, 60), (170, 0), (170, -1)]) {
      final brain = CalculatorBrain(height: height, weight: weight);
      expect(brain.calculateBMIValue, throwsArgumentError);
    }
  });
}
