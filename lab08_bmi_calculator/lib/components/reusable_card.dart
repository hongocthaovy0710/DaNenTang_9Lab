import 'package:material_ui/material_ui.dart';

import '../constants.dart';

// Cùng một kiểu Card cho ô nhập và trang kết quả.
class ReusableCard extends StatelessWidget {
  const ReusableCard({
    super.key,
    required this.colour,
    this.cardChild,
    this.onPress,
  });

  final Color colour;
  final Widget? cardChild;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colour,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kCardRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onPress, child: cardChild),
    );
  }
}
