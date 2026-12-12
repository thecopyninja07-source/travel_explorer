import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip.dart';

/// Holds the planned trips and saves them with `shared_preferences`,
/// so they survive an app restart.
class TripProvider extends ChangeNotifier {
  TripProvider(this._prefs);

  final SharedPreferences _prefs;

  static const String _tripsKey = 'trips';

  List<Trip> _trips = const [];

  /// Trips sorted by start date: the nearest trip comes first.
  List<Trip> get trips {
    final sorted = [..._trips]..sort((a, b) => a.startDate.compareTo(b.startDate));
    return List.unmodifiable(sorted);
  }

  int get count => _trips.length;

  void load() {
    try {
      final raw = _prefs.getString(_tripsKey);
      if (raw == null || raw.isEmpty) return;
      final list = jsonDecode(raw);
      if (list is List) {
        _trips = list
            .whereType<Map<String, dynamic>>()
            .map(Trip.fromJson)
            .toList();
      }
    } catch (_) {
      // A broken saved value must not crash the app: start with no trips.
      _trips = const [];
    }
    notifyListeners();
  }

  Future<void> addTrip(Trip trip) async {
    _trips = [..._trips, trip];
    notifyListeners();
    await _save();
  }

  Future<void> updateTrip(Trip trip) async {
    _trips = _trips.map((t) => t.id == trip.id ? trip : t).toList();
    notifyListeners();
    await _save();
  }

  Future<void> deleteTrip(String id) async {
    _trips = _trips.where((t) => t.id != id).toList();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final raw = jsonEncode(_trips.map((t) => t.toJson()).toList());
    await _prefs.setString(_tripsKey, raw);
  }
}
