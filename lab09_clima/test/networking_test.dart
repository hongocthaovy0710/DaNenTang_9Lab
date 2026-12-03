import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab09_clima/services/networking.dart';

TypeMatcher<WeatherFailure> failureContaining(String text) =>
    isA<WeatherFailure>().having(
      (error) => error.message,
      'message',
      contains(text),
    );

void main() {
  NetworkHelper network(MockClient client, {String key = 'unit-test-only'}) =>
      NetworkHelper(
        apiKey: key,
        client: client,
        timeout: const Duration(milliseconds: 40),
      );

  test('HTTPS GET mã hóa Unicode, có các tham số và đọc JSON UTF-8', () async {
    final api = network(
      MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.scheme, 'https');
        expect(request.url.host, 'api.openweathermap.org');
        expect(request.url.path, '/geo/1.0/direct');
        expect(request.url.queryParameters, {
          'q': 'Đà Nẵng,VN',
          'appid': 'unit-test-only',
          'limit': '5',
        });
        return http.Response.bytes(utf8.encode('[{"name":"Đà Nẵng"}]'), 200);
      }),
    );
    expect(await api.geocode('Đà Nẵng,VN'), [
      {'name': 'Đà Nẵng'},
    ]);
  });

  for (final (code, message) in [
    (401, 'rejected the API key'),
    (404, 'City not found'),
    (429, 'Too many requests'),
    (500, 'temporarily unavailable'),
    (503, 'temporarily unavailable'),
  ]) {
    test('HTTP $code trả thông báo phù hợp', () async {
      final api = network(
        MockClient((_) async => http.Response('ignored', code)),
      );
      await expectLater(
        api.geocode('Hanoi'),
        throwsA(failureContaining(message)),
      );
    });
  }

  test('Phản hồi quá hạn', () async {
    final api = network(MockClient((_) => Completer<http.Response>().future));
    await expectLater(
      api.geocode('Hanoi'),
      throwsA(failureContaining('timed out')),
    );
  });

  test('Mất mạng không làm lộ URL hoặc khóa', () async {
    final api = network(
      MockClient((request) async {
        throw http.ClientException('unit-test-only', request.url);
      }),
    );
    await expectLater(
      api.geocode('Hanoi'),
      throwsA(
        failureContaining('Check your connection').having(
          (error) => error.toString(),
          'exception',
          isNot(contains('unit-test-only')),
        ),
      ),
    );
  });

  test('JSON sai cú pháp, sai cấu trúc hoặc chứa phần tử sai kiểu', () async {
    for (final body in ['{', '{}', '[null]']) {
      final api = network(MockClient((_) async => http.Response(body, 200)));
      await expectLater(
        api.geocode('Hanoi'),
        throwsA(same(WeatherFailure.invalidData)),
      );
    }
  });

  test('Khóa trống hoặc placeholder không gửi request', () async {
    for (final key in [' ', 'YOUR_API_KEY_HERE']) {
      final api = network(
        MockClient((_) async => fail('Unexpected request')),
        key: key,
      );
      expect(api.isConfigured, isFalse);
      await expectLater(
        api.geocode('Hanoi'),
        throwsA(same(WeatherFailure.missingKey)),
      );
    }
  });
}
