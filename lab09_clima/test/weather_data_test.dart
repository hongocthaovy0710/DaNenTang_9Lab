import 'package:flutter_test/flutter_test.dart';
import 'package:lab09_clima/models/weather_data.dart';

import 'weather_fixture.dart';

void main() {
  test('Ánh xạ toàn bộ trường và chấp nhận cả int lẫn double', () {
    final data = WeatherData.fromJson(weatherJson());
    expect(data.cityName, 'Hanoi');
    expect(data.countryCode, 'VN');
    expect(data.temperature, 22.0);
    expect(data.feelsLike, 22.6);
    expect(data.humidity, 80);
    expect(data.windSpeed, 2.8);
    expect(data.minTemperature, 20.5);
    expect(data.maxTemperature, 23.0);
    expect(data.description, 'few clouds');
    expect(data.conditionId, 801);
    expect(data.iconCode, '02d');
    expect(data.timezoneOffset, 25200);
    expect(data.observationTime, DateTime.utc(2026));
    expect(
      data.localTimeAt(DateTime.utc(2026, 1, 1, 20)),
      DateTime.utc(2026, 1, 2, 3),
    );
  });

  test('Múi giờ âm qua mốc ngày được tính chính xác', () {
    final data = WeatherData.fromJson(weatherJson()..['timezone'] = -18000);
    expect(
      data.localTimeAt(DateTime.utc(2026, 1, 2, 2)),
      DateTime.utc(2026, 1, 1, 21),
    );
  });

  test('Các trường tùy chọn có thể bị thiếu', () {
    final json = weatherJson()..remove('dt');
    (json['main'] as Map).remove('temp_min');
    (json['main'] as Map).remove('temp_max');
    final weather = WeatherData.fromJson(json);
    expect(weather.minTemperature, isNull);
    expect(weather.maxTemperature, isNull);
    expect(weather.observationTime, isNull);
  });

  test('Thiếu hoặc sai kiểu trường quan trọng trả lỗi có thể xử lý', () {
    final noConditions = weatherJson()..['weather'] = [];
    final invalidNumber = weatherJson();
    (invalidNumber['main'] as Map)['temp'] = '22';
    for (final bad in [
      noConditions,
      invalidNumber,
      weatherJson()..remove('timezone'),
    ]) {
      expect(() => WeatherData.fromJson(bad), throwsFormatException);
    }
  });
}
