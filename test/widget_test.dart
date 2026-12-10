import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:flutter_application_4/data/country_api.dart';
import 'package:flutter_application_4/dependencies.dart';
import 'package:flutter_application_4/main.dart';

void main() {
  testWidgets('Sends the key, searches for countries and shows details', (
    tester,
  ) async {
    final services = GetIt.asNewInstance();
    addTearDown(services.reset);
    configureDependencies(services, apiKey: 'test-key');

    final requests = <RequestOptions>[];
    services<Dio>().interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final countries = switch (options.queryParameters['name']) {
            'JP' => [
              {'iso2': 'JP', 'name': 'Japan', 'capital': 'Tokyo'},
            ],
            'FR' => [
              {'iso2': 'FR', 'name': 'France', 'capital': 'Paris'},
            ],
            _ => [],
          };
          handler.resolve(Response(requestOptions: options, data: countries));
        },
      ),
    );

    await tester.pumpWidget(
      AtlasApp(api: services<CountryApi>(), hasApiKey: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Japan'), findsOneWidget);
    expect(requests.single.uri.path, '/v1/country');
    expect(requests.single.headers['X-Api-Key'], 'test-key');

    await tester.tap(find.text('Japan'));
    await tester.pumpAndSettle();
    expect(find.text('Население'), findsOneWidget);

    await tester.tap(find.text('Франция'));
    await tester.pumpAndSettle();
    expect(requests.last.queryParameters['name'], 'FR');
    expect(find.text('France'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'qzxqzxq');
    await tester.tap(find.text('Найти'));
    await tester.pumpAndSettle();
    expect(
      find.text('По запросу «qzxqzxq» ничего не найдено.'),
      findsOneWidget,
    );
  });
}
