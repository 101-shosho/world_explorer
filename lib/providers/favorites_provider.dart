import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/country.dart';
import 'preferences_provider.dart';

const _favoritesKey = 'favoriteCountries';

class FavoritesNotifier extends Notifier<List<Country>> {
  @override
  List<Country> build() {
    final saved =
        ref.read(sharedPreferencesProvider).getStringList(_favoritesKey) ?? [];
    return saved
        .map((item) => Country.fromJson(jsonDecode(item) as Map<String, dynamic>))
        .toList();
  }

  Future<void> toggle(Country country) async {
    final isFavorite = state.any((item) => item.code == country.code);
    state = isFavorite
        ? state.where((item) => item.code != country.code).toList()
        : [...state, country];

    await ref.read(sharedPreferencesProvider).setStringList(
          _favoritesKey,
          state.map((item) => jsonEncode(item.toJson())).toList(),
        );
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<Country>>(FavoritesNotifier.new);
