import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/format.dart';
import '../widgets/currency_panel.dart';
import '../widgets/flag_image.dart';
import '../widgets/home_country_dialog.dart';
import '../widgets/weather_panel.dart';

/// Country detail: general information, distance from home (the personal
/// twist), the weather and the currency converter.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.country});

  final Country country;

  Future<void> _pickHome(BuildContext context, List<Country> countries) async {
    final alpha2 = await showCountryPicker(
      context,
      countries: countries,
      title: 'Where do you live?',
    );
    if (alpha2 == null || !context.mounted) return;
    await context.read<SettingsProvider>().setHome(alpha2);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countryProvider = context.watch<CountryProvider>();
    final settings = context.watch<SettingsProvider>();
    final home = settings.homeAlpha2 == null
        ? null
        : countryProvider.byAlpha2(settings.homeAlpha2!);
    final isFavorite = countryProvider.isFavorite(country.alpha2);
    final distance = home == null ? null : country.distanceTo(home);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            foregroundColor: Colors.white,
            backgroundColor: theme.colorScheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                country.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FlagImage(
                    url: country.flagUrl,
                    alpha2: country.alpha2,
                    heroTag: 'flag-${country.alpha2}',
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black38,
                          Colors.transparent,
                          Colors.black54,
                        ],
                        stops: [0, 0.35, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.public, size: 16),
                        label: Text(country.region),
                      ),
                      Chip(
                        avatar: const Icon(Icons.location_city, size: 16),
                        label: Text(
                          country.capital.isEmpty
                              ? 'No capital data'
                              : country.capital,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _InfoTile(
                                  icon: Icons.groups_outlined,
                                  label: 'Population',
                                  value: formatNumber(country.population),
                                ),
                              ),
                              Expanded(
                                child: _InfoTile(
                                  icon: Icons.landscape_outlined,
                                  label: 'Area',
                                  value: '${formatNumber(country.areaKm2)} km²',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _InfoTile(
                                  icon: Icons.payments_outlined,
                                  label: 'Currency',
                                  value: country.currencyCode.isEmpty
                                      ? 'Unknown'
                                      : '${country.currencyCode}'
                                          '${country.currencyName.isEmpty ? '' : ' - ${country.currencyName}'}',
                                ),
                              ),
                              Expanded(
                                child: _InfoTile(
                                  icon: Icons.my_location,
                                  label: 'Coordinates',
                                  value: country.lat == null || country.lng == null
                                      ? 'Not available'
                                      : '${country.lat!.toStringAsFixed(1)}, '
                                          '${country.lng!.toStringAsFixed(1)}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DistanceCard(
                    country: country,
                    home: home,
                    distanceKm: distance,
                    onPickHome: () =>
                        _pickHome(context, countryProvider.all),
                  ),
                  const SizedBox(height: 12),
                  WeatherPanel(country: country),
                  const SizedBox(height: 12),
                  CurrencyPanel(
                    country: country,
                    preferredTarget: home?.currencyCode,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Data: REST Countries, Open-Meteo and Frankfurter',
                      style: theme.textTheme.labelSmall
                          ?.copyWith(color: Colors.grey),
                    ),
                  ),
                  // Room for the Save button, so it does not hide the text.
                  const SizedBox(height: 88),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          countryProvider.toggleFavorite(country.alpha2);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                countryProvider.isFavorite(country.alpha2)
                    ? '${country.name} added to favorites'
                    : '${country.name} removed from favorites',
              ),
            ),
          );
        },
        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
        label: Text(isFavorite ? 'Saved' : 'Save'),
      ),
    );
  }
}

/// The distance card. This is the visible part of the personal twist.
class _DistanceCard extends StatelessWidget {
  const _DistanceCard({
    required this.country,
    required this.home,
    required this.distanceKm,
    required this.onPickHome,
  });

  final Country country;
  final Country? home;
  final double? distanceKm;
  final VoidCallback onPickHome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (home == null) {
      return Card(
        color: theme.colorScheme.primaryContainer,
        child: ListTile(
          leading: Icon(Icons.explore_outlined,
              color: theme.colorScheme.onPrimaryContainer),
          title: Text(
            'How far is it from home?',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          subtitle: Text(
            'Choose your home country to see the distance.',
            style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
          ),
          trailing: Icon(Icons.chevron_right,
              color: theme.colorScheme.onPrimaryContainer),
          onTap: onPickHome,
        ),
      );
    }

    if (country.alpha2 == home!.alpha2) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.home),
          title: const Text('This is your home country'),
          subtitle: Text('Welcome back to ${country.name}.'),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: Icon(Icons.near_me, color: theme.colorScheme.primary),
        title: Text(
          distanceKm == null
              ? 'Distance not available'
              : '${formatKm(distanceKm!)} from ${home!.name}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          distanceKm == null
              ? 'Coordinates are missing for one of the two countries.'
              : 'Straight-line distance between the two centres.',
        ),
        trailing: IconButton(
          tooltip: 'Change home country',
          icon: const Icon(Icons.edit_outlined),
          onPressed: onPickHome,
        ),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: Colors.grey.shade700),
              ),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
