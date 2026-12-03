import 'package:material_ui/material_ui.dart';

import 'constants.dart';
import 'screens/weather_page.dart';

void main() => runApp(const ClimaApp());

class ClimaApp extends StatelessWidget {
  const ClimaApp({super.key, this.home = const WeatherPage()});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: blueColor,
          surface: surfaceColor,
        ).copyWith(
          primary: actionColor,
          onPrimary: Colors.white,
          onSurface: inkColor,
        );
    return MaterialApp(
      title: 'Clima',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: outerColor,
      ),
      home: home,
    );
  }
}
