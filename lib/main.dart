import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'data/country_api.dart';
import 'dependencies.dart';
import 'ui/atlas_page.dart';

void main() {
  const apiKey = String.fromEnvironment('API_NINJAS_KEY');
  final services = GetIt.instance;
  configureDependencies(services, apiKey: apiKey);
  runApp(
    AtlasApp(api: services<CountryApi>(), hasApiKey: apiKey.trim().isNotEmpty),
  );
}

class AtlasApp extends StatelessWidget {
  const AtlasApp({required this.api, required this.hasApiKey, super.key});

  final CountryApi api;
  final bool hasApiKey;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Атлас стран',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF175A4B)),
        scaffoldBackgroundColor: const Color(0xFFF5F6F1),
      ),
      home: AtlasPage(api: api, hasApiKey: hasApiKey),
    );
  }
}
