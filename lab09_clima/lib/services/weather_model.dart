import 'package:material_ui/material_ui.dart';

import '../models/weather_data.dart';
import 'location.dart';
import 'networking.dart';

class WeatherModel {
  WeatherModel({required this._network, this._location = const Location()});

  final NetworkHelper _network;
  final Location _location;

  bool get isConfigured => _network.isConfigured;

  Future<WeatherData> getCityWeather(String cityName) async {
    final parts = cityName
        .split(',')
        .map((part) => part.trim().replaceAll(RegExp(r'\s+'), ' '))
        .toList();
    if (parts.first.isEmpty) {
      throw const WeatherFailure('Enter a city name to search.');
    }
    final hasCountry = parts.length > 1;
    final country = hasCountry ? parts.last.toUpperCase() : null;
    if (parts.length > 3 ||
        (country != null && !RegExp(r'^[A-Z]{2}$').hasMatch(country)) ||
        (parts.length == 3 && parts[1].isEmpty)) {
      throw const WeatherFailure(
        'Use a city name or City,Country (e.g. Hanoi,VN).',
      );
    }
    if (country != null) parts[parts.length - 1] = country;

    final query = parts.join(',');
    final List<Map<String, dynamic>> results;
    try {
      results = await _network.geocode(query);
    } on WeatherFailure catch (error) {
      if (error != WeatherFailure.openWeatherUnauthorized ||
          !_network.hasSearchFallback) {
        rethrow;
      }
      return _searchWithWeatherApi(query, parts.first, country);
    }
    // Khi có mã quốc gia, chỉ chọn kết quả thuộc quốc gia đó.
    for (final candidate in results) {
      if (country != null && candidate['country'] != country) continue;
      return _weatherForCandidate(candidate);
    }
    throw WeatherFailure.cityNotFound;
  }

  Future<WeatherData> _searchWithWeatherApi(
    String query,
    String city,
    String? country,
  ) async {
    // WeatherAPI gán tên Đà Nẵng vào sai tọa độ. Mã IATA DAD tra đúng khu vực.
    final isDaNang = const {
      'da nang',
      'danang',
      'đà nẵng',
    }.contains(city.toLowerCase());
    final search = isDaNang && (country == null || country == 'VN')
        ? 'iata:DAD'
        : query;
    final results = await _network.searchWithWeatherApi(search);
    // WeatherAPI trả tên quốc gia. Kiểm tra mã ISO từ phản hồi OpenWeatherMap.
    for (final candidate in results.take(5)) {
      final weather = await _weatherForCandidate(candidate);
      if (country == null || weather.countryCode == country) return weather;
    }
    throw WeatherFailure.cityNotFound;
  }

  Future<WeatherData> _weatherForCandidate(Map<String, dynamic> candidate) {
    final lat = candidate['lat'];
    final lon = candidate['lon'];
    if (lat is! num || lon is! num || !lat.isFinite || !lon.isFinite) {
      throw WeatherFailure.invalidData;
    }
    final name = candidate['name'];
    // Giữ tên thành phố từ kết quả tìm kiếm nếu thời tiết trả về tên một khu phố.
    final displayName = name is String && name.trim().isNotEmpty
        ? name.trim()
        : null;
    return getWeatherByCoordinates(
      lat.toDouble(),
      lon.toDouble(),
      displayName: displayName,
    );
  }

  Future<WeatherData> getLocationWeather() async {
    _network.requireKey();
    final position = await _location.getCurrentCoordinates();
    return getWeatherByCoordinates(position.latitude, position.longitude);
  }

  Future<WeatherData> getWeatherByCoordinates(
    double latitude,
    double longitude, {
    String? displayName,
  }) async {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude.abs() > 90 ||
        longitude.abs() > 180) {
      throw const WeatherFailure('The location coordinates are invalid.');
    }
    final json = await _network.currentWeather(
      latitude: latitude,
      longitude: longitude,
    );
    try {
      return WeatherData.fromJson(
        displayName == null ? json : {...json, 'name': displayName},
      );
    } on FormatException {
      throw WeatherFailure.invalidData;
    }
  }

  // Mã điều kiện chọn biểu tượng. Hậu tố n biểu thị ban đêm.
  static IconData getWeatherIcon(int conditionId, String iconCode) =>
      switch (conditionId) {
        >= 200 && < 300 => Icons.thunderstorm_outlined,
        >= 300 && < 400 => Icons.grain,
        >= 500 && < 600 => Icons.water_drop_outlined,
        >= 600 && < 700 => Icons.ac_unit,
        >= 700 && < 800 => Icons.foggy,
        800 =>
          iconCode.endsWith('n')
              ? Icons.dark_mode_outlined
              : Icons.wb_sunny_outlined,
        801 =>
          iconCode.endsWith('n')
              ? Icons.nights_stay_outlined
              : Icons.wb_cloudy_outlined,
        >= 802 && <= 804 => Icons.cloud_outlined,
        _ => Icons.thermostat,
      };
}
