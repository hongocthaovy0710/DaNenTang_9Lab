import 'package:material_ui/material_ui.dart';

import '../components/bottom_button.dart';
import '../components/reusable_card.dart';
import '../constants.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({
    super.key,
    required this.bmiResult,
    required this.resultText,
    required this.interpretation,
  });

  final String bmiResult;
  final String resultText;
  final String interpretation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BMI CALCULATOR RESULTS')),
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
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: viewport.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 12,
                                  ),
                                  child: Text(
                                    'Your Result',
                                    style: kTitleTextStyle,
                                  ),
                                ),
                                Expanded(
                                  child: ReusableCard(
                                    colour: kActiveCardColour,
                                    cardChild: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 22,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Text(
                                            resultText.toUpperCase(),
                                            style: kResultTextStyle,
                                          ),
                                          const SizedBox(height: 12),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              bmiResult,
                                              style: kBMITextStyle,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            interpretation,
                                            textAlign: TextAlign.center,
                                            style: kBodyTextStyle,
                                          ),
                                          const SizedBox(height: 10),
                                          const Text(
                                            'BMI is a screening measure, not a medical diagnosis.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: kLabelColour,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Bỏ route kết quả để giữ các giá trị của InputPage.
                BottomButton(
                  buttonTitle: 'RE-CALCULATE',
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
