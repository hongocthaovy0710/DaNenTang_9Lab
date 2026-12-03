import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab09_clima/main.dart';
import 'package:lab09_clima/services/location.dart';
import 'package:lab09_clima/services/networking.dart';
import 'package:lab09_clima/services/weather_model.dart';
import 'package:lab09_clima/screens/weather_page.dart';
import 'package:lab09_clima/widgets/weather_info_card.dart';
import 'package:material_ui/material_ui.dart';

import 'weather_fixture.dart';

class WidgetLocation extends Location {
  WidgetLocation({this.fail = false});
  final bool fail;

  @override
  Future<Coordinates> getCurrentCoordinates() async {
    if (fail) throw const WeatherFailure('Location access was denied.');
    return (latitude: 21.03, longitude: 105.85);
  }
}

http.Response geocoded() =>
    http.Response('[{"country":"VN","lat":21.03,"lon":105.85}]', 200);

Future<void> start(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) respond, {
  Location location = const Location(),
}) async {
  final model = WeatherModel(
    network: NetworkHelper(
      apiKey: 'unit-test-only',
      client: MockClient(respond),
    ),
    location: location,
  );
  await tester.pumpWidget(ClimaApp(home: WeatherPage(model: model)));
}

Future<void> search(
  WidgetTester tester,
  String value, {
  bool enter = false,
}) async {
  await tester.enterText(find.byType(TextField), value);
  if (enter) {
    await tester.testTextInput.receiveAction(TextInputAction.search);
  } else {
    await tester.tap(find.text('Search'));
  }
}

void main() {
  testWidgets('Thiếu khóa hiện hướng dẫn, giữ ô tìm kiếm', (tester) async {
    final model = WeatherModel(
      network: NetworkHelper(
        apiKey: '',
        client: MockClient((_) async => fail('Unexpected request')),
      ),
    );
    await tester.pumpWidget(ClimaApp(home: WeatherPage(model: model)));
    expect(find.text('Weather App'), findsOneWidget);
    expect(find.textContaining('config.local.json'), findsOneWidget);
    expect(find.text('Enter city name (e.g. Hanoi).'), findsOneWidget);
    expect(
      tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .debugShowCheckedModeBanner,
      isFalse,
    );
    await search(tester, 'Hanoi');
    await tester.pumpAndSettle();
    expect(find.textContaining('config.local.json'), findsOneWidget);
  });

  testWidgets('Enter, loading, chống request lặp, lỗi và phục hồi', (
    tester,
  ) async {
    final first = Completer<http.Response>();
    final queries = <String>[];
    var reports = 0;
    await start(tester, (request) async {
      if (request.url.path.contains('/geo/')) {
        final query = request.url.queryParameters['q']!;
        queries.add(query);
        if (query == 'Hanoi') return first.future;
        if (query == 'Unknown') return http.Response('[]', 200);
        return geocoded();
      }
      final name = reports++ == 0 ? 'Hanoi' : 'Tokyo';
      return http.Response(
        jsonEncode(
          weatherJson(
            city: name,
            country: name == 'Hanoi' ? 'VN' : 'JP',
            condition: name == 'Hanoi' ? 801 : 500,
          ),
        ),
        200,
      );
    });
    await search(tester, ' ');
    await tester.pumpAndSettle();
    expect(find.text('Enter a city name to search.'), findsOneWidget);
    expect(queries, isEmpty);
    await search(tester, 'Hanoi', enter: true);
    await tester.pump();
    expect(find.text('Loading weather...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.tap(find.text('Search'));
    await tester.pump();
    expect(queries, ['Hanoi']);
    first.complete(geocoded());
    await tester.pumpAndSettle();
    expect(find.text('Hanoi, VN'), findsOneWidget);
    expect(find.text('few clouds'), findsOneWidget);
    expect(find.text('22°C'), findsOneWidget);
    expect(find.text('Feels like 23°C'), findsOneWidget);
    expect(find.byIcon(Icons.wb_cloudy_outlined), findsOneWidget);
    expect(find.byType(WeatherInfoCard), findsNWidgets(4));

    await search(tester, 'Unknown');
    await tester.pumpAndSettle();
    expect(find.textContaining('City not found'), findsOneWidget);
    expect(find.textContaining('previous weather data'), findsOneWidget);
    expect(find.text('Hanoi, VN'), findsOneWidget);

    await search(tester, 'Tokyo');
    await tester.pumpAndSettle();
    expect(find.text('Tokyo, JP'), findsOneWidget);
    expect(find.text('Hanoi, VN'), findsNothing);
    expect(find.byIcon(Icons.wb_cloudy_outlined), findsNothing);
    expect(find.textContaining('City not found'), findsNothing);
    expect(queries, ['Hanoi', 'Unknown', 'Tokyo']);
  });

  for (final deny in [false, true]) {
    testWidgets('Định vị mô phỏng, từ chối: $deny', (tester) async {
      final paths = <String>[];
      await start(tester, (request) async {
        paths.add(request.url.path);
        if (request.url.path.contains('/geo/')) return geocoded();
        return http.Response(jsonEncode(weatherJson()), 200);
      }, location: WidgetLocation(fail: deny));
      await tester.tap(find.text('Use current location'));
      await tester.pumpAndSettle();
      if (deny) {
        expect(find.text('Location access was denied.'), findsOneWidget);
        expect(paths, isEmpty);
        await search(tester, 'Hanoi');
        await tester.pumpAndSettle();
        expect(paths.first, '/geo/1.0/direct');
      } else {
        expect(paths, ['/data/2.5/weather']);
      }
      expect(find.text('Hanoi, VN'), findsOneWidget);
    });
  }

  for (final size in [
    const Size(320, 568),
    const Size(375, 667),
    const Size(390, 844),
    const Size(430, 932),
    const Size(768, 1024),
    const Size(1280, 800),
    const Size(1920, 1080),
    const Size(844, 390),
  ]) {
    testWidgets('Responsive ${size.width.toInt()} × ${size.height.toInt()}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await start(tester, (request) async {
        if (request.url.path.contains('/geo/')) return geocoded();
        final data = weatherJson();
        (data['main'] as Map).remove('temp_min');
        return http.Response(jsonEncode(data), 200);
      });
      await tester.showKeyboard(find.byType(TextField));
      tester.view.viewInsets = FakeViewPadding(
        bottom: size.height > 500 ? 260 : 190,
      );
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await search(tester, 'Hanoi');
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('Hanoi, VN'), findsOneWidget);
      for (final label in [
        'Humidity',
        'Wind Speed',
        'Min Temp',
        'Max Temp',
        'N/A',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      final gps = find.text('Use current location');
      await tester.ensureVisible(gps);
      await tester.pumpAndSettle();
      expect(gps.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
