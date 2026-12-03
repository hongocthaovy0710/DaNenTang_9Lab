class WeatherData {
  const WeatherData({
    required this.cityName,
    required this.countryCode,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.minTemperature,
    required this.maxTemperature,
    required this.description,
    required this.conditionId,
    required this.iconCode,
    required this.timezoneOffset,
    required this.observationTime,
  });

  final String cityName;
  final String countryCode;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final double? minTemperature;
  final double? maxTemperature;
  final String description;
  final int conditionId;
  final String iconCode;
  final int timezoneOffset;
  final DateTime? observationTime;

  // Factory tạo model từ JSON đã giải mã và kiểm tra các trường trước khi dùng.
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final main = _object(json['main']);
    final sys = _object(json['sys']);
    final wind = _object(json['wind']);
    final weather = json['weather'];
    if (weather is! List || weather.isEmpty) {
      throw const FormatException('Missing weather condition');
    }
    final condition = _object(weather.first);
    final timestamp = json['dt'];
    return WeatherData(
      cityName: _string(json['name']),
      countryCode: _string(sys['country']),
      temperature: _number(main['temp']).toDouble(),
      feelsLike: _number(main['feels_like']).toDouble(),
      humidity: _integer(main['humidity']),
      windSpeed: _number(wind['speed']).toDouble(),
      minTemperature: _optionalTemperature(main['temp_min']),
      maxTemperature: _optionalTemperature(main['temp_max']),
      description: _string(condition['description']),
      conditionId: _integer(condition['id']),
      iconCode: _string(condition['icon']),
      timezoneOffset: _integer(json['timezone']),
      observationTime: timestamp == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              _integer(timestamp) * 1000,
              isUtc: true,
            ),
    );
  }

  // Giữ UTC làm trục tính giờ, sau đó cộng độ lệch của thành phố theo giây.
  DateTime localTimeAt(DateTime time) =>
      time.toUtc().add(Duration(seconds: timezoneOffset));

  static Map<String, dynamic> _object(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw const FormatException('Expected a JSON object');
  }

  static String _string(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    throw const FormatException('Expected text');
  }

  static num _number(Object? value) {
    if (value is num && value.isFinite) return value;
    throw const FormatException('Expected a finite number');
  }

  static int _integer(Object? value) {
    final number = _number(value);
    if (number == number.truncate()) return number.toInt();
    throw const FormatException('Expected a whole number');
  }

  static double? _optionalTemperature(Object? value) =>
      value is num && value.isFinite ? value.toDouble() : null;
}
