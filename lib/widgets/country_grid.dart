import 'package:flutter/material.dart';

import '../models/country.dart';
import 'country_card.dart';
import 'empty_view.dart';

class CountryGrid extends StatelessWidget {
  const CountryGrid({
    super.key,
    required this.countries,
    required this.onCountryTap,
    required this.onRefresh,
  });

  final List<Country> countries;
  final ValueChanged<Country> onCountryTap;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (countries.isEmpty) {
      return const EmptyView(message: 'No countries found.');
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          childAspectRatio: 0.9,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final country = countries[index];
          return CountryCard(
            country: country,
            onTap: () => onCountryTap(country),
          );
        },
      ),
    );
  }
}
