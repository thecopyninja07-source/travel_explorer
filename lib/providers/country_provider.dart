import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';

/// The order of the country grid.
enum SortMode { name, population, distance }

extension SortModeLabel on SortMode {
  String get label {
    switch (this) {
      case SortMode.name:
        return 'Name (A-Z)';
      case SortMode.population:
        return 'Population';
      case SortMode.distance:
        return 'Distance from home';
    }
  }
}

/// Holds the country list, the search/filter/sort state and the favorites.
///
/// This is the single place where a widget asks for country data. A widget
/// never calls the API and never keeps the list in its own State.
class CountryProvider extends ChangeNotifier {
  CountryProvider(this._prefs, {CountryService? service})
      : _service = service ?? CountryService();

  final SharedPreferences _prefs;
  final CountryService _service;

  static const String _favoritesKey = 'favorite_countries';

  List<Country> _all = const [];
  bool _isLoading = false;
  ApiException? _error;
  String _query = '';
  String _region = 'All';
  SortMode _sort = SortMode.name;
  Set<String> _favorites = <String>{};

  List<Country> get all => List.unmodifiable(_all);
  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  String get query => _query;
  String get region => _region;
  SortMode get sort => _sort;

  /// Favorites as a set of ISO codes, for example {'tn', 'fr'}.
  Set<String> get favorites => Set.unmodifiable(_favorites);

  int get favoriteCount => _favorites.length;

  bool isFavorite(String alpha2) => _favorites.contains(alpha2);

  /// Regions that exist in the loaded list, for the filter chips.
  List<String> get regions {
    final values = _all.map((c) => c.region).where((r) => r.isNotEmpty).toSet().toList();
    values.sort();
    return ['All', ...values];
  }

  Country? byAlpha2(String alpha2) {
    for (final country in _all) {
      if (country.alpha2 == alpha2) return country;
    }
    return null;
  }

  /// The countries the Explore grid must show, after search, filter and sort.
  ///
  /// [home] is needed only for the distance sort.
  List<Country> visible({Country? home}) {
    final search = _query.trim().toLowerCase();

    final list = _all.where((country) {
      if (_region != 'All' && country.region != _region) return false;
      if (search.isEmpty) return true;
      return country.name.toLowerCase().contains(search) ||
          country.capital.toLowerCase().contains(search);
    }).toList();

    switch (_sort) {
      case SortMode.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case SortMode.population:
        list.sort((a, b) => b.population.compareTo(a.population));
      case SortMode.distance:
        list.sort((a, b) {
          if (home == null) return a.name.compareTo(b.name);
          final da = a.distanceTo(home);
          final db = b.distanceTo(home);
          if (da == null && db == null) return a.name.compareTo(b.name);
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
    }
    return list;
  }

  /// Loads the list once. A running load is never started twice.
  Future<void> loadCountries({bool force = false}) async {
    if (_isLoading) return;
    if (!force && _all.isNotEmpty) return;

    _readFavorites();
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _all = await _service.fetchAll();
    } on ApiException catch (error) {
      _error = error;
      if (force) _all = const [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void setRegion(String value) {
    if (value == _region) return;
    _region = value;
    notifyListeners();
  }

  void setSort(SortMode value) {
    if (value == _sort) return;
    _sort = value;
    notifyListeners();
  }

  /// Adds or removes a favorite. Explore, Detail and My Trips all rebuild,
  /// because they all listen to this provider.
  Future<void> toggleFavorite(String alpha2) async {
    if (alpha2.isEmpty) return;
    if (!_favorites.add(alpha2)) _favorites.remove(alpha2);
    notifyListeners();
    await _prefs.setStringList(_favoritesKey, _favorites.toList());
  }

  void _readFavorites() {
    try {
      final saved = _prefs.getStringList(_favoritesKey);
      if (saved != null) _favorites = saved.toSet();
    } catch (_) {
      // A broken saved value must not stop the countries from loading.
      _favorites = <String>{};
    }
  }
}
