import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/country_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/format.dart';
import '../widgets/flag_image.dart';
import '../widgets/trip_form_dialog.dart';
import 'detail_screen.dart';

/// Third screen: the favorite countries and the planned trips.
/// Both are saved on the device and come back after a restart.
class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  /// 0 = favorites, 1 = trips.
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Favorites'),
                    icon: Icon(Icons.favorite_border),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Trips'),
                    icon: Icon(Icons.card_travel),
                  ),
                ],
                selected: {_section},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  setState(() => _section = selection.first);
                },
              ),
            ),
          ),
          Expanded(
            child: _section == 0 ? const _FavoritesTab() : const _TripsTab(),
          ),
        ],
      ),
    );
  }
}

void _openDetail(BuildContext context, Country country) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
  );
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountryProvider>();
    final settings = context.watch<SettingsProvider>();
    final home = settings.homeAlpha2 == null
        ? null
        : provider.byAlpha2(settings.homeAlpha2!);

    final favorites = provider.all
        .where((country) => provider.isFavorite(country.alpha2))
        .toList();

    if (favorites.isEmpty) {
      return const _EmptyState(
        icon: Icons.favorite_border,
        title: 'No favorites yet',
        text: 'Tap the heart on a country to save it here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: favorites.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final country = favorites[index];
        final distance =
            home == null ? null : country.distanceTo(home);
        return Card(
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 48,
                height: 32,
                child: FlagImage(url: country.flagUrl, alpha2: country.alpha2),
              ),
            ),
            title: Text(country.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              country.capital.isEmpty
                  ? country.region
                  : '${country.capital} - ${country.region}'
                      '${distance == null ? '' : ' - ${formatKm(distance)}'}',
            ),
            onTap: () => _openDetail(context, country),
            trailing: IconButton(
              tooltip: 'Remove from favorites',
              icon: Icon(Icons.favorite, color: Theme.of(context).colorScheme.error),
              onPressed: () => provider.toggleFavorite(country.alpha2),
            ),
          ),
        );
      },
    );
  }
}

class _TripsTab extends StatelessWidget {
  const _TripsTab();

  Future<void> _addTrip(
    BuildContext context,
    List<Country> countries,
  ) async {
    if (countries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The countries are still loading.')),
      );
      return;
    }
    final trip = await showTripForm(context, countries: countries);
    if (trip == null || !context.mounted) return;
    await context.read<TripProvider>().addTrip(trip);
  }

  Future<void> _editTrip(
    BuildContext context,
    Trip trip,
    List<Country> countries,
  ) async {
    final updated = await showTripForm(
      context,
      countries: countries,
      existing: trip,
    );
    if (updated == null || !context.mounted) return;
    await context.read<TripProvider>().updateTrip(updated);
  }

  Future<void> _deleteTrip(BuildContext context, Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this trip?'),
        content: Text('${trip.countryName} will be removed from your trips.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<TripProvider>().deleteTrip(trip.id);
  }

  @override
  Widget build(BuildContext context) {
    final tripProvider = context.watch<TripProvider>();
    final countries = context.watch<CountryProvider>().all;
    final trips = tripProvider.trips;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: () => _addTrip(context, countries),
          icon: const Icon(Icons.add),
          label: const Text('Plan a new trip'),
        ),
        const SizedBox(height: 16),
        if (trips.isEmpty)
          const _EmptyState(
            icon: Icons.card_travel,
            title: 'No trip planned',
            text: 'Add a destination, dates and notes to plan your next trip.',
          )
        else
          ...trips.map(
            (trip) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TripCard(
                trip: trip,
                onEdit: () => _editTrip(context, trip, countries),
                onDelete: () => _deleteTrip(context, trip),
              ),
            ),
          ),
      ],
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip,
    required this.onEdit,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countdown = trip.daysUntilStart;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 48,
                    height: 32,
                    child: FlagImage(
                      url: trip.flagUrl,
                      alpha2: trip.countryAlpha2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    trip.countryName,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Trip options',
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.date_range,
                    size: 15, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${formatDate(trip.startDate)} - ${formatDate(trip.endDate)}'
                    '  (${trip.days} days)',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                formatCountdown(countdown),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trip.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(trip.notes, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
