import 'package:dio/dio.dart';

import '../models/country.dart';
import 'api_exception.dart';

class CountryService {
  CountryService(this._dio);

  // The API requires `fields` on /all (10 at most).
  static const _fields =
      'name,cca3,capital,region,population,flags,area,languages,currencies,borders';

  final Dio _dio;

  Future<List<Country>> getAllCountries() async {
    try {
      final response = await _dio.get('/all', queryParameters: {'fields': _fields});
      final countries = (response.data as List)
          .map((item) => Country.fromJson(item as Map<String, dynamic>))
          .toList();
      countries.sort((a, b) => a.name.compareTo(b.name));
      return countries;
    } on DioException catch (error) {
      throw ApiException.fromDioException(error);
    } on TypeError {
      throw const ApiException('Failed to read data from the server.');
    }
  }
}
