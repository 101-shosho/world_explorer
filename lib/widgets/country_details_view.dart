import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';
import '../providers/favorites_provider.dart';
import '../router/app_router.dart';
import 'country_flag.dart';

class CountryDetailsView extends ConsumerWidget {
  const CountryDetailsView({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isFavorite =
        ref.watch(favoritesProvider).any((item) => item.code == country.code);
    final capital = country.capital;
    final officialName = country.officialName;

    return ListView(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ColoredBox(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Hero(
              tag: 'flag-${country.code}',
              child: CountryFlag(url: country.flagUrl, fit: BoxFit.contain),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(country.name, style: theme.textTheme.headlineMedium),
              if (officialName != null) Text(officialName),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (country.region.isNotEmpty)
                    Chip(label: Text(country.region)),
                  if (capital != null)
                    Chip(
                      avatar: const Icon(Icons.location_city, size: 18),
                      label: Text(capital),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () =>
                    ref.read(favoritesProvider.notifier).toggle(country),
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                label: Text(
                  isFavorite ? 'Remove from favorites' : 'Add to favorites',
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => context.push(
                  AppRoutes.chat,
                  extra: 'Tell me three interesting facts about ${country.name}.',
                ),
                icon: const Icon(Icons.smart_toy_outlined),
                label: const Text('Ask the AI about this country'),
              ),
              const SizedBox(height: 16),
              _InfoTile(
                icon: Icons.groups_outlined,
                label: 'Population',
                value: country.populationLabel,
              ),
              if (country.areaLabel != null)
                _InfoTile(
                  icon: Icons.square_foot,
                  label: 'Area',
                  value: country.areaLabel!,
                ),
              if (country.languages.isNotEmpty)
                _InfoTile(
                  icon: Icons.translate,
                  label: 'Languages',
                  value: country.languages.join(', '),
                ),
              if (country.currencies.isNotEmpty)
                _InfoTile(
                  icon: Icons.payments_outlined,
                  label: 'Currencies',
                  value: country.currencies.join(', '),
                ),
              if (country.borders.isNotEmpty) _Neighbours(codes: country.borders),
            ],
          ),
        ),
      ],
    );
  }
}

class _Neighbours extends ConsumerWidget {
  const _Neighbours({required this.codes});

  final List<String> codes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countries = ref.watch(countriesProvider).value ?? const <Country>[];
    final names = {for (final country in countries) country.code: country.name};

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Neighbours', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final code in codes)
                ActionChip(
                  label: Text(names[code] ?? code),
                  onPressed: () => context.push(AppRoutes.detailsOf(code)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                Text(value, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
