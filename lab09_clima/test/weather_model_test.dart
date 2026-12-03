import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab09_clima/services/location.dart';
import 'package:lab09_clima/services/networking.dart';
import 'package:lab09_clima/services/weather_model.dart';
import 'package:material_ui/material_ui.dart';

import 'weather_fixture.dart';

class FixtureLocation extends Location {
  @override
  Future<Coordinates> getCurrentCoordinates() async =>
      (latitude: 21.03, longitude: 105.85);
}

void main() {
  WeatherModel model(MockClient client) => WeatherModel(
    network: NetworkHelper(apiKey: 'unit-test-only', client: client),
    location: FixtureLocation(),
  );

  for (final (input, query, city, country) in [
    ('Hanoi', 'Hanoi', 'Hanoi', 'VN'),
    ('  Da    Nang ', 'Da Nang', 'Da Nang', 'VN'),
    ('London', 'London', 'London', 'GB'),
    ('Tokyo', 'Tokyo', 'Tokyo', 'JP'),
    (' Đà Nẵng , vn ', 'Đà Nẵng,VN', 'Đà Nẵng', 'VN'),
  ]) {
    test('Tìm $query rồi gọi Current Weather theo tọa độ', () async {
      final visited = <String>[];
      final weather = model(
        MockClient((request) async {
          final path = request.url.path;
          final params = request.url.queryParameters;
          visited.add(path);
          if (path == '/geo/1.0/direct') {
            expect(params['q'], query);
            return http.Response.bytes(
              utf8.encode(
                jsonEncode([
                  if (query.contains(','))
                    {'country': 'US', 'lat': 40, 'lon': -75},
                  {'name': city, 'country': country, 'lat': 21, 'lon': 105.85},
                ]),
              ),
              200,
            );
          }
          expect(params['lat'], '21.0');
          expect(params['lon'], '105.85');
          expect(params['units'], 'metric');
          expect(params['lang'], 'en');
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(weatherJson(city: 'Local district', country: country)),
            ),
            200,
          );
        }),
      );
      final result = await weather.getCityWeather(input);
      expect(result.cityName, city);
      expect(result.countryCode, country);
      expect(visited, ['/geo/1.0/direct', '/data/2.5/weather']);
    });
  }

  test('Chuỗi rỗng và mã quốc gia sai không gửi request', () async {
    final weather = model(MockClient((_) async => fail('Unexpected request')));
    for (final query in [' ', ',VN', 'Hanoi,Vietnam', 'Hanoi,']) {
      await expectLater(
        weather.getCityWeather(query),
        throwsA(isA<WeatherFailure>()),
      );
    }
  });

  test('Thành phố không tồn tại hoặc kết quả không khớp mã quốc gia', () async {
    for (final body in ['[]', '[{"country":"US","lat":40,"lon":-75}]']) {
      final weather = model(
        MockClient((request) async {
          expect(request.url.path, '/geo/1.0/direct');
          return http.Response(body, 200);
        }),
      );
      await expectLater(
        weather.getCityWeather('Unknown,VN'),
        throwsA(same(WeatherFailure.cityNotFound)),
      );
    }
  });

  test('Dùng tọa độ định vị trực tiếp và xử lý JSON thiếu trường', () async {
    int count = 0;
    final weather = model(
      MockClient((request) async {
        expect(request.url.path, '/data/2.5/weather');
        expect(request.url.queryParameters['lat'], '21.03');
        expect(request.url.queryParameters['lon'], '105.85');
        final body = count++ == 0 ? weatherJson() : {'name': 'Hanoi'};
        return http.Response(jsonEncode(body), 200);
      }),
    );
    expect((await weather.getLocationWeather()).cityName, 'Hanoi');
    await expectLater(
      weather.getLocationWeather(),
      throwsA(same(WeatherFailure.invalidData)),
    );
  });

  for (final (id, code, icon) in [
    (800, '01d', Icons.wb_sunny_outlined),
    (800, '01n', Icons.dark_mode_outlined),
    (801, '02d', Icons.wb_cloudy_outlined),
    (801, '02n', Icons.nights_stay_outlined),
    (804, '04d', Icons.cloud_outlined),
    (500, '10d', Icons.water_drop_outlined),
    (301, '09d', Icons.grain),
    (201, '11d', Icons.thunderstorm_outlined),
    (601, '13d', Icons.ac_unit),
    (701, '50d', Icons.foggy),
    (0, '00d', Icons.thermostat),
  ]) {
    test('Biểu tượng cho $id / $code', () {
      expect(WeatherModel.getWeatherIcon(id, code), icon);
    });
  }

  test('Geocoding 401 trips WeatherAPI search, followed by OpenWeatherMap current weather', () async {
    final calls = <String>[];
    final client = MockClient((request) async {
      final url = request.url;
      calls.add(url.path);
      if (url.path == '/geo/1.0/direct') return http.Response('{}', 401);
      if (url.path == '/v1/search.json') {
        expect(url.host, 'api.weatherapi.com');
        expect(url.queryParameters, {'q': 'iata:DAD', 'key': 'fallback-test'});
        return http.Response(
          '[{"name":"Da Nang","country":"Vietnam","lat":16.04,"lon":108.2}]',
          200,
        );
      }
      expect(url.host, 'api.openweathermap.org');
      expect(url.queryParameters['lat'], '16.04');
      expect(url.queryParameters['lon'], '108.2');
      return http.Response(
        jsonEncode(weatherJson(city: 'Airport district')),
        200,
      );
    });
    final weather = WeatherModel(
      network: NetworkHelper(
        apiKey: 'test',
        weatherApiKey: 'fallback-test',
        client: client,
      ),
    );
    final result = await weather.getCityWeather('Da Nang,VN');
    expect(result.cityName, 'Da Nang');
    expect(calls, ['/geo/1.0/direct', '/v1/search.json', '/data/2.5/weather']);
  });

  test('Fallback rejects a candidate from a different country', () async {
    final weather = WeatherModel(
      network: NetworkHelper(
        apiKey: 'test',
        weatherApiKey: 'fallback-test',
        client: MockClient((request) async {
          switch (request.url.path) {
            case '/geo/1.0/direct':
              return http.Response('{}', 401);
            case '/v1/search.json':
              expect(request.url.queryParameters['q'], 'London,JP');
              return http.Response(
                '[{"country":"United Kingdom","lat":51.52,"lon":-0.11}]',
                200,
              );
            default:
              return http.Response(
                jsonEncode(weatherJson(city: 'London', country: 'GB')),
                200,
              );
          }
        }),
      ),
    );
    await expectLater(
      weather.getCityWeather('London,JP'),
      throwsA(same(WeatherFailure.cityNotFound)),
    );
  });

  test(
    'Unauthorized current weather does not switch the weather provider',
    () async {
      final weather = WeatherModel(
        network: NetworkHelper(
          apiKey: 'test',
          weatherApiKey: 'fallback-test',
          client: MockClient((request) async {
            expect(request.url.host, 'api.openweathermap.org');
            return request.url.path == '/geo/1.0/direct'
                ? http.Response('[{"country":"VN","lat":21,"lon":105}]', 200)
                : http.Response('{}', 401);
          }),
        ),
      );
      await expectLater(
        weather.getCityWeather('Hanoi,VN'),
        throwsA(same(WeatherFailure.openWeatherUnauthorized)),
      );
    },
  );
}
