import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'networking.dart';

typedef Coordinates = ({double latitude, double longitude});

class Location {
  const Location({this._platform, bool? isWeb, this._pageUri})
    : _isWeb = isWeb ?? kIsWeb;

  final GeolocatorPlatform? _platform;
  final bool _isWeb;
  final Uri? _pageUri;

  Future<Coordinates> getCurrentCoordinates() async {
    try {
      return await _readPosition().timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw const WeatherFailure(
        'Location took too long. Try again or search by city.',
      );
    } on PermissionDeniedException {
      throw const WeatherFailure(
        'Location access was denied. Allow it in settings or search by city.',
      );
    } on LocationServiceDisabledException {
      throw _serviceDisabled;
    } on UnsupportedError {
      throw const WeatherFailure(
        'Location is unavailable in this browser. Search by city instead.',
      );
    } on Exception catch (error) {
      if (error is WeatherFailure) rethrow;
      throw const WeatherFailure(
        'Could not get your current location. Try again or search by city.',
      );
    }
  }

  Future<Coordinates> _readPosition() async {
    if (_isWeb && !_isSecurePage(_pageUri ?? Uri.base)) {
      throw const WeatherFailure(
        'Browser location requires HTTPS or localhost. Search by city on this Wi-Fi address.',
      );
    }

    final platform = _platform ?? GeolocatorPlatform.instance;
    if (!await platform.isLocationServiceEnabled()) throw _serviceDisabled;

    // Xin quyền vị trí khi người dùng bấm nút. Không theo dõi chạy nền.
    var permission = await platform.checkPermission();
    // Một số trình duyệt không có Permissions API. Hộp thoại xuất hiện
    // khi getCurrentPosition được gọi, nên cho phép tiếp tục trên Web.
    if (permission == LocationPermission.denied && !_isWeb) {
      permission = await platform.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const WeatherFailure(
        'Location is blocked. Allow location for Clima in app or browser settings.',
      );
    }
    if (!_isWeb && permission == LocationPermission.denied) {
      throw const WeatherFailure(
        'Location access was denied. Try again or search by city.',
      );
    }

    final position = await platform.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
    // Latitude và longitude được chuyển thẳng cho API thời tiết.
    return (latitude: position.latitude, longitude: position.longitude);
  }

  static bool _isSecurePage(Uri uri) {
    final host = uri.host.toLowerCase();
    return uri.scheme == 'https' ||
        host == 'localhost' ||
        host.endsWith('.localhost') ||
        host == '127.0.0.1' ||
        host == '::1';
  }

  static const _serviceDisabled = WeatherFailure(
    'Location services are off. Turn them on or search by city.',
  );
}
