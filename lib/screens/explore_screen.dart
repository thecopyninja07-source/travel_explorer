import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/country_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import '../widgets/home_country_dialog.dart';
import '../widgets/loading_view.dart';
import 'detail_screen.dart';

/// The first screen: a grid of all countries with search, region filter,
/// sort, favorites and pull to refresh.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickHome(CountryProvider provider) async {
    if (provider.all.isEmpty) {
      _showMessage('The countries are still loading.');
      return;
    }
    final alpha2 = await showCountryPicker(
      context,
      countries: provider.all,
      title: 'Where do you live?',
    );
    if (alpha2 == null || !mounted) return;
    await context.read<SettingsProvider>().setHome(alpha2);
    if (mounted) {
      _showMessage('Home country saved. Distances are shown now.');
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _openDetail(Country country) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountryProvider>();
    final settings = context.watch<SettingsProvider>();
    final home = settings.homeAlpha2 == null
        ? null
        : provider.byAlpha2(settings.homeAlpha2!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Explorer'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 130),
                child: ActionChip(
                  avatar: Icon(
                    home == null ? Icons.home_outlined : Icons.home,
                    size: 16,
                  ),
                  label: Text(
                    home?.name ?? 'Set home',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  tooltip: 'Your home country (personal twist)',
                  onPressed: () => _pickHome(provider),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(context, provider, home),
    );
  }

  Widget _buildBody(
    BuildContext context,
    CountryProvider provider,
    Country? home,
  ) {
    if (provider.isLoading && provider.all.isEmpty) {
      return const LoadingView();
    }
    if (provider.error != null && provider.all.isEmpty) {
      return ErrorView(
        error: provider.error!,
        onRetry: () => provider.loadCountries(force: true),
      );
    }

    final visible = provider.visible(home: home);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: provider.setQuery,
            decoration: InputDecoration(
              hintText: 'Search a country or a capital',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: provider.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        provider.setQuery('');
                      },
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.regions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final region = provider.regions[index];
              return ChoiceChip(
                label: Text(region),
                selected: provider.region == region,
                onSelected: (_) => provider.setRegion(region),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Text(
                '${visible.length} countries',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey.shade700),
              ),
              const Spacer(),
              DropdownButton<SortMode>(
                value: provider.sort,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(12),
                items: SortMode.values
                    .map((mode) => DropdownMenuItem(
                          value: mode,
                          child: Text(mode.label,
                              style: const TextStyle(fontSize: 13)),
                        ))
                    .toList(),
                onChanged: (mode) {
                  if (mode == null) return;
                  provider.setSort(mode);
                  if (mode == SortMode.distance && home == null) {
                    _showMessage('Set your home country first to use distance.');
                    _pickHome(provider);
                  }
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => provider.loadCountries(force: true),
            child: visible.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 120),
                      Icon(Icons.search_off,
                          size: 48, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      const Center(
                        child: Text('No country matches your search.'),
                      ),
                    ],
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      // Card height = flag (3:2 of the card width) + text block.
                      // The text block is taller when the distance chip is shown.
                      const spacing = 12.0;
                      const sidePadding = 32.0; // 16 on each side
                      final available =
                          (constraints.maxWidth - sidePadding).clamp(0.0, 2000.0);
                      final columns = (available / 200).floor().clamp(2, 6);
                      final tileWidth =
                          (available - spacing * (columns - 1)) / columns;
                      final textHeight = home == null ? 74.0 : 98.0;

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        physics: const AlwaysScrollableScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: spacing,
                          crossAxisSpacing: spacing,
                          mainAxisExtent: tileWidth / 1.5 + textHeight,
                        ),
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final country = visible[index];
                          return CountryCard(
                            country: country,
                            isFavorite: provider.isFavorite(country.alpha2),
                            distanceKm:
                                home == null ? null : country.distanceTo(home),
                            isHome:
                                home != null && country.alpha2 == home.alpha2,
                            onTap: () => _openDetail(country),
                            onFavoriteTap: () =>
                                provider.toggleFavorite(country.alpha2),
                          );
                        },
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
