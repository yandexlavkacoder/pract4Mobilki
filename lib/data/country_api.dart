import 'package:dio/dio.dart';

import 'country.dart';

class CountryApi {
  const CountryApi(this._dio);

  final Dio _dio;

  Future<List<Country>> search(
    String name, {
    required CancelToken cancelToken,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      'country',
      queryParameters: {'name': name},
      cancelToken: cancelToken,
    );

    final data = response.data;
    if (data == null) {
      throw const FormatException('Country response body is missing');
    }

    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Country must be a JSON object');
      }
      return Country.fromJson(item);
    }).toList();
  }
}
