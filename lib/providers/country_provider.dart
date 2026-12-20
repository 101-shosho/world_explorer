import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';

final dioProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      baseUrl: 'https://restcountries.com/v3.1',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
    ),
  ),
);

final countryServiceProvider = Provider<CountryService>(
  (ref) => CountryService(ref.watch(dioProvider)),
);

// Riverpod 3 retries failed providers automatically. We want to show the error
// and let the user press Retry, so automatic retry is turned off.
final countriesProvider = FutureProvider<List<Country>>(
  (ref) => ref.watch(countryServiceProvider).getAllCountries(),
  retry: (retryCount, error) => null,
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

/// `null` means "all regions".
class RegionNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? region) => state = region;
}

final regionProvider =
    NotifierProvider<RegionNotifier, String?>(RegionNotifier.new);

/// The whole list comes in one request, so search and filter happen here.
final visibleCountriesProvider = Provider<AsyncValue<List<Country>>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final region = ref.watch(regionProvider);

  return ref.watch(countriesProvider).whenData(
        (countries) => countries.where((country) {
          final matchesRegion = region == null || country.region == region;
          final matchesQuery = query.isEmpty ||
              country.name.toLowerCase().contains(query) ||
              (country.capital?.toLowerCase().contains(query) ?? false);
          return matchesRegion && matchesQuery;
        }).toList(),
      );
});

/// Used when the details page is opened without a `Country` object.
final countryByCodeProvider = FutureProvider.family<Country, String>(
  (ref, code) async {
    final countries = await ref.watch(countriesProvider.future);
    for (final country in countries) {
      if (country.code == code) return country;
    }
    throw const ApiException('Country not found.');
  },
  retry: (retryCount, error) => null,
);
