import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';
import '../router/app_router.dart';
import '../services/api_exception.dart';
import '../widgets/app_error_view.dart';
import '../widgets/country_details_view.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.countryCode, this.country});

  final String countryCode;

  /// Passed from the list. When it is `null` (for example after a deep link)
  /// we look the country up by its code instead.
  final Country? country;

  @override
  Widget build(BuildContext context) {
    final passedCountry = country;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        actions: [
          // Only needed when there is no back arrow (page opened directly).
          if (!context.canPop())
            IconButton(
              tooltip: 'Home',
              icon: const Icon(Icons.home_outlined),
              onPressed: () => context.go(AppRoutes.home),
            ),
        ],
      ),
      body: passedCountry != null
          ? CountryDetailsView(country: passedCountry)
          : _LookedUpDetails(countryCode: countryCode),
    );
  }
}

class _LookedUpDetails extends ConsumerWidget {
  const _LookedUpDetails({required this.countryCode});

  final String countryCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countryAsync = ref.watch(countryByCodeProvider(countryCode));

    return countryAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => AppErrorView(
        message: messageOf(error),
        onRetry: () {
          ref.invalidate(countriesProvider);
          ref.invalidate(countryByCodeProvider(countryCode));
        },
      ),
      data: (country) => CountryDetailsView(country: country),
    );
  }
}
