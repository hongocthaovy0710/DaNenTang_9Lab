import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lab09_clima/services/location.dart';
import 'package:lab09_clima/services/networking.dart';

class TestPlatform extends GeolocatorPlatform {
  TestPlatform({
    this.enabled = true,
    this.permission = LocationPermission.whileInUse,
    this.requested = LocationPermission.denied,
    this.positionError,
  });

  final bool enabled;
  final LocationPermission permission;
  final LocationPermission requested;
  final Exception? positionError;
  int prompts = 0;

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    prompts++;
    return requested;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    final error = positionError;
    if (error != null) throw error;
    expect(locationSettings?.timeLimit, const Duration(seconds: 15));
    return Position(
      latitude: 21.03,
      longitude: 105.85,
      timestamp: DateTime.utc(2026),
      accuracy: 50,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

void main() {
  test('Xin quyền vị trí khi cần và trả đúng tọa độ', () async {
    final platform = TestPlatform(
      permission: LocationPermission.denied,
      requested: LocationPermission.whileInUse,
    );
    expect(await Location(platform: platform).getCurrentCoordinates(), (
      latitude: 21.03,
      longitude: 105.85,
    ));
    expect(platform.prompts, 1);
  });

  for (final (label, platform, message) in [
    ('tắt GPS', TestPlatform(enabled: false), 'services are off'),
    (
      'từ chối',
      TestPlatform(permission: LocationPermission.denied),
      'was denied',
    ),
    (
      'chặn quyền',
      TestPlatform(permission: LocationPermission.deniedForever),
      'settings',
    ),
    (
      'hết thời gian',
      TestPlatform(positionError: TimeoutException('fixture')),
      'took too long',
    ),
  ]) {
    test('Xử lý $label', () async {
      await expectLater(
        Location(platform: platform).getCurrentCoordinates(),
        throwsA(
          isA<WeatherFailure>().having(
            (error) => error.message,
            'message',
            contains(message),
          ),
        ),
      );
    });
  }

  test(
    'HTTP qua IP Wi-Fi báo cần secure context trước khi hỏi quyền',
    () async {
      final platform = TestPlatform();
      await expectLater(
        Location(
          platform: platform,
          isWeb: true,
          pageUri: Uri.parse('http://192.168.1.10:8090'),
        ).getCurrentCoordinates(),
        throwsA(
          isA<WeatherFailure>().having(
            (error) => error.message,
            'message',
            contains('HTTPS'),
          ),
        ),
      );
      expect(platform.prompts, 0);
    },
  );

  test(
    'Web localhost có thể gọi định vị, kể cả khi chưa biết trạng thái quyền',
    () async {
      final platform = TestPlatform(permission: LocationPermission.denied);
      expect(
        await Location(
          platform: platform,
          isWeb: true,
          pageUri: Uri.parse('http://localhost:8090'),
        ).getCurrentCoordinates(),
        (latitude: 21.03, longitude: 105.85),
      );
    },
  );
}
