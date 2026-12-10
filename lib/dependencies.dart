import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'data/country_api.dart';
import 'network/api_key_interceptor.dart';

void configureDependencies(GetIt services, {required String apiKey}) {
  services.registerLazySingleton(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.api-ninjas.com/v1/',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        followRedirects: false,
        headers: {'Accept': 'application/json'},
      ),
    );
    dio.interceptors.addAll([
      ApiKeyInterceptor(apiKey),
      PrettyDioLogger(requestHeader: false, responseBody: false, error: false),
    ]);
    return dio;
  }, dispose: (dio) => dio.close(force: true));
  services.registerLazySingleton(() => CountryApi(services<Dio>()));
}
