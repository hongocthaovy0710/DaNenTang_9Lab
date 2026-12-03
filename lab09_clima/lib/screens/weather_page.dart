import 'package:material_ui/material_ui.dart';

import '../constants.dart';
import '../models/weather_data.dart';
import '../services/networking.dart';
import '../services/weather_model.dart';
import '../widgets/weather_info_card.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key, this.model});

  final WeatherModel? model;

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  // Controller đọc ô tìm kiếm và được giải phóng khi StatefulWidget bị hủy.
  final cityController = TextEditingController();
  late final NetworkHelper? _ownedNetwork;
  late final WeatherModel _model;
  WeatherData? weatherData;
  DateTime? _receivedAt;
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    const apiKey = String.fromEnvironment('OPENWEATHER_API_KEY');
    const weatherApiKey = String.fromEnvironment('WEATHERAPI_API_KEY');
    _ownedNetwork = widget.model == null
        ? NetworkHelper(apiKey: apiKey, weatherApiKey: weatherApiKey)
        : null;
    _model = widget.model ?? WeatherModel(network: _ownedNetwork!);
  }

  @override
  void dispose() {
    cityController.dispose();
    _ownedNetwork?.close();
    super.dispose();
  }

  void _search() {
    if (isLoading) return;
    final city = cityController.text.trim();
    if (city.isEmpty) {
      setState(() => errorMessage = 'Enter a city name to search.');
      return;
    }
    FocusScope.of(context).unfocus();
    _load(() => _model.getCityWeather(city));
  }

  Future<void> _load(Future<WeatherData> Function() request) async {
    // Mỗi lần chỉ xử lý một request, kể cả khi nhấn Enter liên tiếp.
    if (isLoading) return;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final data = await request();
      if (!mounted) return;
      setState(() {
        weatherData = data;
        _receivedAt = DateTime.now().toUtc();
        isLoading = false;
      });
    } on WeatherFailure catch (error) {
      if (!mounted) return;
      setState(() {
        errorMessage = error.message;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = weatherData;
    final error = errorMessage;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 602),
            child: LayoutBuilder(
              builder: (context, viewport) {
                final gutter = viewport.maxWidth < 360 ? 12.0 : 20.0;
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.symmetric(
                    horizontal: gutter,
                    vertical: 16,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(
                        viewport.maxWidth < 360 ? 12 : 18,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Weather App',
                            style: pageTitleStyle,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          _searchRow(viewport.maxWidth < 430),
                          const SizedBox(height: 14),
                          if (isLoading)
                            const _Notice(
                              icon: SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              text: 'Loading weather...',
                            )
                          else if (error != null)
                            _Notice(
                              icon: const Icon(
                                Icons.error_outline,
                                color: actionColor,
                              ),
                              text: current == null
                                  ? error
                                  : '$error Showing previous weather data.',
                            )
                          else if (current == null)
                            _Notice(
                              icon: Icon(
                                _model.isConfigured
                                    ? Icons.cloud_outlined
                                    : Icons.key_outlined,
                                color: actionColor,
                              ),
                              text: _model.isConfigured
                                  ? 'Search for a city or use your current location.'
                                  : WeatherFailure.missingKey.message,
                            ),
                          if (current != null) ...[
                            const SizedBox(height: 12),
                            _WeatherReport(
                              weather: current,
                              cityTime: current.localTimeAt(_receivedAt!),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Center(
                            child: TextButton.icon(
                              onPressed: isLoading
                                  ? null
                                  : () => _load(_model.getLocationWeather),
                              icon: const Icon(Icons.my_location, size: 20),
                              label: const Text('Use current location'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchRow(bool compact) => Row(
    children: [
      Expanded(
        child: TextField(
          controller: cityController,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _search(),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: 'Enter city name (e.g. Hanoi).',
            hintStyle: TextStyle(
              fontSize: compact ? 11 : 14,
              color: mutedColor,
            ),
            prefixIcon: Icon(
              Icons.search,
              size: compact ? 16 : 20,
              color: mutedColor,
            ),
            prefixIconConstraints: BoxConstraints(minWidth: compact ? 28 : 42),
            contentPadding: const EdgeInsets.only(
              right: 6,
              top: 12,
              bottom: 12,
            ),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
        ),
      ),
      const SizedBox(width: 7),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 15),
        ),
        onPressed: isLoading ? null : _search,
        icon: const Icon(Icons.search, size: 16),
        label: const Text('Search'),
      ),
    ],
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});
  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          icon,
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: secondaryStyle)),
        ],
      ),
    ),
  );
}

class _WeatherReport extends StatelessWidget {
  const _WeatherReport({required this.weather, required this.cityTime});
  final WeatherData weather;
  final DateTime cityTime;

  String _degrees(double? temp) => temp == null ? 'N/A' : '${temp.round()}°C';

  String get _localTime {
    final hour = cityTime.hour % 12 == 0 ? 12 : cityTime.hour % 12;
    final minute = cityTime.minute.toString().padLeft(2, '0');
    final period = cityTime.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period local time';
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_on, color: actionColor, size: 22),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              '${weather.cityName}, ${weather.countryCode}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Text(_localTime, style: secondaryStyle),
      const SizedBox(height: 12),
      Icon(
        WeatherModel.getWeatherIcon(weather.conditionId, weather.iconCode),
        color: blueColor,
        size: 84,
      ),
      Text(
        weather.description,
        textAlign: TextAlign.center,
        style: secondaryStyle,
      ),
      const SizedBox(height: 4),
      Text(_degrees(weather.temperature), style: temperatureStyle),
      Text('Feels like ${_degrees(weather.feelsLike)}', style: secondaryStyle),
      const SizedBox(height: 16),
      _cardRow(
        WeatherInfoCard(
          icon: Icons.water_drop_outlined,
          title: 'Humidity',
          value: '${weather.humidity}%',
        ),
        WeatherInfoCard(
          icon: Icons.air,
          title: 'Wind Speed',
          value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
        ),
      ),
      const SizedBox(height: 8),
      _cardRow(
        WeatherInfoCard(
          icon: Icons.thermostat,
          title: 'Min Temp',
          value: _degrees(weather.minTemperature),
        ),
        WeatherInfoCard(
          icon: Icons.thermostat,
          title: 'Max Temp',
          value: _degrees(weather.maxTemperature),
        ),
      ),
    ],
  );

  Widget _cardRow(WeatherInfoCard first, WeatherInfoCard second) =>
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: first),
            const SizedBox(width: 8),
            Expanded(child: second),
          ],
        ),
      );
}
