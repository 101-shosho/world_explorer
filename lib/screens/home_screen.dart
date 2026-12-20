import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../providers/country_provider.dart';
import '../providers/theme_provider.dart';
import '../router/app_router.dart';
import '../services/api_exception.dart';
import '../widgets/app_error_view.dart';
import '../widgets/country_grid.dart';
import '../widgets/region_filter.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(searchQueryProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) {
    ref.read(searchQueryProvider.notifier).setQuery(value.trim());
  }

  void _clearSearch() {
    _searchController.clear();
    _search('');
  }

  Future<void> _refresh() async {
    try {
      ref.invalidate(countriesProvider);
      await ref.read(countriesProvider.future);
    } on ApiException {
      // The error screen already shows the message and a Retry button.
    }
  }

  @override
  Widget build(BuildContext context) {
    final countries = ref.watch(visibleCountriesProvider);
    final isSearching = ref.watch(searchQueryProvider).isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: isSearching
            ? IconButton(
                tooltip: 'Back to all countries',
                icon: const Icon(Icons.arrow_back),
                onPressed: _clearSearch,
              )
            : null,
        title: const Text('World Explorer'),
        actions: [
          IconButton(
            tooltip: 'Ask the AI',
            icon: const Icon(Icons.smart_toy_outlined),
            onPressed: () => context.push(AppRoutes.chat),
          ),
          IconButton(
            tooltip: 'Switch theme',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref
                .read(themeModeProvider.notifier)
                .setMode(isDark ? ThemeMode.light : ThemeMode.dark),
          ),
          IconButton(
            tooltip: 'Favorites',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () => context.push(AppRoutes.favorites),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) => TextField(
                controller: _searchController,
                onChanged: _search,
                decoration: InputDecoration(
                  hintText: 'Search by country or capital...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: _clearSearch,
                        ),
                ),
              ),
            ),
          ),
          const RegionFilter(),
          Expanded(
            child: countries.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => AppErrorView(
                message: messageOf(error),
                onRetry: () => ref.invalidate(countriesProvider),
              ),
              data: (list) => CountryGrid(
                countries: list,
                onRefresh: _refresh,
                onCountryTap: (country) => context.push(
                  AppRoutes.detailsOf(country.code),
                  extra: country,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
