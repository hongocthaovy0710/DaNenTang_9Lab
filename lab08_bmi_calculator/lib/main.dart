import 'package:material_ui/material_ui.dart';

import 'constants.dart';
import 'screens/input_page.dart';

void main() => runApp(const BmiApp());

class BmiApp extends StatelessWidget {
  const BmiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: kBackgroundColour,
        appBarTheme: const AppBarTheme(
          backgroundColor: kAppBarColour,
          foregroundColor: kAppBarInk,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: kAppBarTextStyle,
        ),
      ),
      home: const InputPage(),
    );
  }
}
