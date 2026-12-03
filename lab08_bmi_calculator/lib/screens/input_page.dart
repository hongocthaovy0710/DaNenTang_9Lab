import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';

import '../calculator_brain.dart';
import '../components/bottom_button.dart';
import '../components/icon_content.dart';
import '../components/reusable_card.dart';
import '../components/round_icon_button.dart';
import '../constants.dart';
import 'results_page.dart';

// Enum giúp mỗi lúc chỉ có một thẻ giới tính được chọn.
enum Gender { male, female }

class InputPage extends StatefulWidget {
  const InputPage({super.key});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  // State được giữ trên route nhập liệu khi mở trang kết quả.
  Gender selectedGender = Gender.male;
  int height = 190;
  int weight = 60;
  int age = 30;

  void calculate() {
    final calculator = CalculatorBrain(height: height, weight: weight);
    // Tạo dữ liệu từ giá trị hiện tại rồi đẩy ResultsPage lên stack.
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ResultsPage(
          bmiResult: calculator.calculateBMI(),
          resultText: calculator.getResult(),
          interpretation: calculator.getInterpretation(),
        ),
      ),
    );
  }

  Widget genderCard(Gender gender, IconData icon, String label) {
    final selected = selectedGender == gender;
    return Semantics(
      selected: selected,
      button: true,
      child: ReusableCard(
        colour: selected ? kActiveCardColour : kInactiveCardColour,
        onPress: () => setState(() => selectedGender = gender),
        cardChild: IconContent(icon: icon, label: label),
      ),
    );
  }

  Widget counterCard({
    required String label,
    required int value,
    required VoidCallback? decrease,
    required VoidCallback? increase,
  }) {
    return ReusableCard(
      colour: kActiveCardColour,
      cardChild: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: kLabelTextStyle),
          Text('$value', style: kNumberTextStyle),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RoundIconButton(
                icon: Icons.remove,
                tooltip: 'Decrease $label',
                onPressed: decrease,
              ),
              const SizedBox(width: 8),
              RoundIconButton(
                icon: Icons.add,
                tooltip: 'Increase $label',
                onPressed: increase,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI CALCULATOR'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(kCardGap),
                    child: LayoutBuilder(
                      builder: (context, viewport) => SingleChildScrollView(
                        child: SizedBox(
                          height: max(390, viewport.maxHeight),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: genderCard(
                                        Gender.male,
                                        Icons.male,
                                        'MALE',
                                      ),
                                    ),
                                    const SizedBox(width: kCardGap),
                                    Expanded(
                                      child: genderCard(
                                        Gender.female,
                                        Icons.female,
                                        'FEMALE',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: kCardGap),
                              Expanded(
                                child: ReusableCard(
                                  colour: kActiveCardColour,
                                  cardChild: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Text(
                                        'HEIGHT',
                                        style: kLabelTextStyle,
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            '$height',
                                            style: kNumberTextStyle,
                                          ),
                                          const SizedBox(width: 5),
                                          const Text(
                                            'CM',
                                            style: kLabelTextStyle,
                                          ),
                                        ],
                                      ),
                                      SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          activeTrackColor: Colors.white,
                                          inactiveTrackColor:
                                              kRoundButtonColour,
                                          thumbColor: kBottomContainerColour,
                                          overlayColor: kBottomContainerColour
                                              .withValues(alpha: 0.18),
                                          trackHeight: 3,
                                          thumbShape:
                                              const RoundSliderThumbShape(
                                                enabledThumbRadius: 11,
                                              ),
                                        ),
                                        // Một nấc tương ứng một cm.
                                        child: Slider(
                                          min: kMinHeightCm.toDouble(),
                                          max: kMaxHeightCm.toDouble(),
                                          divisions:
                                              kMaxHeightCm - kMinHeightCm,
                                          value: height.toDouble(),
                                          semanticFormatterCallback: (value) =>
                                              '${value.round()} centimetres',
                                          onChanged: (value) => setState(
                                            () => height = value.round(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: kCardGap),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Chặn ở giới hạn trước khi tăng hoặc giảm.
                                    Expanded(
                                      child: counterCard(
                                        label: 'WEIGHT',
                                        value: weight,
                                        decrease: weight > kMinWeightKg
                                            ? () => setState(() => weight--)
                                            : null,
                                        increase: weight < kMaxWeightKg
                                            ? () => setState(() => weight++)
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: kCardGap),
                                    Expanded(
                                      child: counterCard(
                                        label: 'AGE',
                                        value: age,
                                        decrease: age > kMinAge
                                            ? () => setState(() => age--)
                                            : null,
                                        increase: age < kMaxAge
                                            ? () => setState(() => age++)
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                BottomButton(buttonTitle: 'CALCULATE', onTap: calculate),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
