import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/favorites_provider.dart';
import '../router/app_router.dart';
import '../widgets/country_flag.dart';
import '../widgets/empty_view.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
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
      body: favorites.isEmpty
          ? const EmptyView(
              message: 'No favorites yet.',
              icon: Icons.favorite_border,
            )
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final country = favorites[index];
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      width: 56,
                      height: 40,
                      child: CountryFlag(url: country.flagUrl),
                    ),
                  ),
                  title: Text(country.name),
                  subtitle: Text(country.capital ?? country.region),
                  trailing: IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.favorite),
                    onPressed: () =>
                        ref.read(favoritesProvider.notifier).toggle(country),
                  ),
                  onTap: () => context.push(
                    AppRoutes.detailsOf(country.code),
                    extra: country,
                  ),
                );
              },
            ),
    );
  }
}
