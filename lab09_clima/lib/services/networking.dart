import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class WeatherFailure implements Exception {
  const WeatherFailure(this.message);
  final String message;

  static const missingKey = WeatherFailure(
    'Add your OpenWeatherMap API key in config.local.json and restart Clima.',
  );
  static const cityNotFound = WeatherFailure(
    'City not found. Try a name with a country code, such as Hanoi,VN.',
  );
  static const openWeatherUnauthorized = WeatherFailure(
    'OpenWeatherMap rejected the API key. Check its value and activation.',
  );
  static const weatherApiUnauthorized = WeatherFailure(
    'WeatherAPI.com rejected the search key. Check its value and activation.',
  );
  static const invalidData = WeatherFailure(
    'The weather service returned incomplete or invalid data. Try again.',
  );
}

class NetworkHelper {
  NetworkHelper({
    required String apiKey,
    String weatherApiKey = '',
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _apiKey = apiKey.trim(),
       _weatherApiKey = weatherApiKey.trim(),
       _client = client ?? http.Client(),
       _ownsClient = client == null;

  static const _host = 'api.openweathermap.org';
  final String _apiKey;
  final String _weatherApiKey;
  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;

  bool get isConfigured => _apiKey.isNotEmpty && _apiKey != 'YOUR_API_KEY_HERE';

  bool get hasSearchFallback =>
      _weatherApiKey.isNotEmpty && _weatherApiKey != 'YOUR_API_KEY_HERE';

  void requireKey() {
    if (!isConfigured) throw WeatherFailure.missingKey;
  }

  Future<List<Map<String, dynamic>>> geocode(String query) async {
    return _asSearchResults(
      await _getOpenWeather('/geo/1.0/direct', {'q': query, 'limit': '5'}),
    );
  }

  Future<List<Map<String, dynamic>>> searchWithWeatherApi(String query) async {
    final uri = Uri.https('api.weatherapi.com', '/v1/search.json', {
      'q': query,
      'key': _weatherApiKey,
    });
    return _asSearchResults(
      await _get(uri, unauthorized: WeatherFailure.weatherApiUnauthorized),
    );
  }

  List<Map<String, dynamic>> _asSearchResults(Object? result) {
    if (result is! List ||
        result.any((item) => item is! Map<String, dynamic>)) {
      throw WeatherFailure.invalidData;
    }
    return result.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> currentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final result = await _getOpenWeather('/data/2.5/weather', {
      'lat': '$latitude',
      'lon': '$longitude',
      'units': 'metric',
      'lang': 'en',
    });
    if (result is! Map<String, dynamic>) throw WeatherFailure.invalidData;
    return result;
  }

  Future<Object?> _getOpenWeather(String endpoint, Map<String, String> query) {
    requireKey();
    // Uri mã hóa query parameters, kể cả tên có dấu. Khóa chỉ nằm trong request.
    final uri = Uri.https(_host, endpoint, {...query, 'appid': _apiKey});
    return _get(uri, unauthorized: WeatherFailure.openWeatherUnauthorized);
  }

  Future<Object?> _get(Uri uri, {required WeatherFailure unauthorized}) async {
    // http gửi GET bất đồng bộ. Future hoàn tất khi phản hồi hoặc hết thời gian.
    try {
      final response = await _client.get(uri).timeout(timeout);
      // Chỉ phân tích JSON khi status code báo thành công.
      switch (response.statusCode) {
        case 200:
          return jsonDecode(utf8.decode(response.bodyBytes));
        case 401:
          throw unauthorized;
        case 404:
          throw WeatherFailure.cityNotFound;
        case 429:
          throw const WeatherFailure('Too many requests. Try again later.');
        case >= 500:
          throw const WeatherFailure(
            'The weather service is temporarily unavailable. Try again later.',
          );
        default:
          throw const WeatherFailure('The weather request failed. Try again.');
      }
    } on TimeoutException {
      throw const WeatherFailure('The request timed out. Try again.');
    } on FormatException {
      throw WeatherFailure.invalidData;
    } on http.ClientException {
      // Không hiện nội dung exception vì nó có thể chứa URL và khóa.
      throw const WeatherFailure(
        'Could not reach the weather service. Check your connection and try again.',
      );
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
