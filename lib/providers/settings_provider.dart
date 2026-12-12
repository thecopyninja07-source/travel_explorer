import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The home country of the student. This is the base of the personal twist:
/// every distance is measured from here.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs);

  final SharedPreferences _prefs;

  static const String _homeKey = 'home_country';

  String? _homeAlpha2;

  String? get homeAlpha2 => _homeAlpha2;

  bool get hasHome => _homeAlpha2 != null;

  /// Reads the saved home country. Synchronous: `prefs` is already loaded.
  /// A broken saved value is ignored, it must not crash the app.
  void load() {
    try {
      _homeAlpha2 = _prefs.getString(_homeKey);
    } catch (_) {
      _homeAlpha2 = null;
    }
    notifyListeners();
  }

  Future<void> setHome(String? alpha2) async {
    if (alpha2 == _homeAlpha2) return;
    _homeAlpha2 = alpha2;
    notifyListeners();
    if (alpha2 == null) {
      await _prefs.remove(_homeKey);
    } else {
      await _prefs.setString(_homeKey, alpha2);
    }
  }
}
