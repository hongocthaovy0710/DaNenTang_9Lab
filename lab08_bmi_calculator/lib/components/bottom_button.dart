import 'package:material_ui/material_ui.dart';

import '../constants.dart';

// Nút hành động chung, dùng được với bàn phím trên Web.
class BottomButton extends StatelessWidget {
  const BottomButton({
    super.key,
    required this.buttonTitle,
    required this.onTap,
  });

  final String buttonTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: kBottomContainerHeight,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: kBottomContainerColour,
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(),
        ),
        child: Text(buttonTitle, style: kLargeButtonTextStyle),
      ),
    );
  }
}
