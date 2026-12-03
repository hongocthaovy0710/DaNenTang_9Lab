import 'package:material_ui/material_ui.dart';

import '../constants.dart';

// Dùng lại cặp biểu tượng và nhãn cho hai thẻ giới tính.
class IconContent extends StatelessWidget {
  const IconContent({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.white, size: 64),
        const SizedBox(height: 6),
        Text(label, style: kLabelTextStyle),
      ],
    );
  }
}
