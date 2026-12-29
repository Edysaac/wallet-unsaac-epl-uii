import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather_snapshot.dart';
import 'package:wallet_unsaac/features/weather/domain/errors/weather_exception.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather_bloc.dart';
import 'package:wallet_unsaac/features/weather/presentation/blocs/weather_event.dart';
import 'package:wallet_unsaac/features/weather/presentation/widgets/weather_card.dart';

import '../support/test_data.dart';

void main() {
  testWidgets('el botón Reintentar consulta otra vez y muestra carga y éxito', (
    tester,
  ) async {
    final repository = _MockWeatherRepository();
    final retry = Completer<WeatherSnapshot>();
    var calls = 0;
    when(() => repository.fetchCurrent()).thenAnswer((_) async {
      calls += 1;
      if (calls == 1) throw const WeatherNetworkException();
      return retry.future;
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider(
            create: (_) =>
                WeatherBloc(repository: repository)
                  ..add(const WeatherLoadRequested()),
            child: const WeatherCard(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Clima no disponible'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    expect(find.text('Consultando el clima de Cusco…'), findsOneWidget);
    expect(calls, 2);

    retry.complete(sampleWeather);
    await tester.pumpAndSettle();
    expect(find.text('Cusco · 17.4 °C'), findsOneWidget);
    expect(find.text('Clima no disponible'), findsNothing);
    verify(() => repository.fetchCurrent()).called(2);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _MockWeatherRepository extends Mock implements WeatherRepository {}
