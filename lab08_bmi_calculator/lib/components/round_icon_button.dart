import 'package:material_ui/material_ui.dart';

import '../constants.dart';

// onPressed bằng null khi đã chạm giới hạn.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(48),
        foregroundColor: Colors.white,
        backgroundColor: kRoundButtonColour,
      ),
    );
  }
}
