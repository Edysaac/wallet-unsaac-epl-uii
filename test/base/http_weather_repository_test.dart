import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/features/weather/data/repositories/http_weather_repository.dart';
import 'package:wallet_unsaac/features/weather/domain/errors/weather_exception.dart';

void main() {
  group('HttpWeatherRepository · regresión P5', () {
    test('SocketException se traduce a fallo de conexión', () async {
      final repository = HttpWeatherRepository(
        client: MockClient(
          (_) async => throw const SocketException('Detalle de socket'),
        ),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.fetchCurrent(),
        throwsA(isA<WeatherNetworkException>()),
      );
    });

    test('un JSON válido que no es un mapa produce fallo de formato', () async {
      final repository = HttpWeatherRepository(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      addTearDown(repository.close);

      await expectLater(
        repository.fetchCurrent(),
        throwsA(isA<WeatherFormatException>()),
      );
    });

    test(
      'un campo numérico con tipo incorrecto produce fallo de formato',
      () async {
        final repository = HttpWeatherRepository(
          client: MockClient(
            (_) async => http.Response(
              '{"current":{"temperature_2m":"incorrecto",'
              '"wind_speed_10m":9.6,"weather_code":2}}',
              200,
            ),
          ),
        );
        addTearDown(repository.close);

        await expectLater(
          repository.fetchCurrent(),
          throwsA(isA<WeatherFormatException>()),
        );
      },
    );

    test('una excepción de dominio se propaga sin reemplazarla', () async {
      const original = WeatherHttpException(429);
      final repository = HttpWeatherRepository(
        client: MockClient((_) async => throw original),
      );
      addTearDown(repository.close);

      await expectLater(repository.fetchCurrent(), throwsA(same(original)));
    });

    test(
      'un fallo no clasificado produce un mensaje genérico seguro',
      () async {
        final repository = HttpWeatherRepository(
          client: MockClient((_) async => throw StateError('Detalle interno')),
        );
        addTearDown(repository.close);

        await expectLater(
          repository.fetchCurrent(),
          throwsA(
            isA<WeatherUnknownException>().having(
              (error) => error.message,
              'message',
              const WeatherUnknownException().message,
            ),
          ),
        );
      },
    );
  });
}
