class CalculatorBrain {
  const CalculatorBrain({required this.height, required this.weight});

  final int height;
  final int weight;

  double calculateBMIValue() {
    if (height <= 0 || weight <= 0) {
      throw ArgumentError('Height and weight must be positive.');
    }
    // Đổi cm sang mét rồi chia cân nặng cho bình phương chiều cao.
    final metres = height / 100;
    return weight / (metres * metres);
  }

  String calculateBMI() => calculateBMIValue().toStringAsFixed(1);

  String getResult() {
    // Phân loại theo BMI gốc, trước khi làm tròn để hiển thị.
    final bmi = calculateBMIValue();
    if (bmi >= 25) return 'Overweight';
    if (bmi >= 18.5) return 'Normal';
    return 'Underweight';
  }

  String getInterpretation() {
    return switch (getResult()) {
      'Underweight' => 'Your BMI is below the reference range used in this exercise. Consider discussing your nutritional needs with a healthcare professional.',
      'Normal' => 'Your BMI is within the reference range used in this exercise. Maintain healthy habits.',
      _ => 'Your BMI is above the reference range used in this exercise. Consider discussing healthy lifestyle options with a healthcare professional.',
    };
  }
}
