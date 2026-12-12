import '../utils/distance.dart';

/// A country, built from the REST Countries v5 JSON.
///
/// Every field is optional in the API, so [Country.fromJson] is defensive:
/// a missing field becomes an empty string, 0 or null. The app must never
/// crash because one country has no capital.
class Country {
  const Country({
    required this.name,
    required this.alpha2,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.population,
    required this.currencyCode,
    required this.currencyName,
    required this.lat,
    required this.lng,
    required this.areaKm2,
  });

  final String name;
  final String alpha2;
  final String flagUrl;
  final String capital;
  final String region;
  final int population;
  final String currencyCode;
  final String currencyName;
  final double? lat;
  final double? lng;
  final double areaKm2;

  /// Reads one country object from the API.
  ///
  /// The JSON shape is:
  /// `names.common`, `codes.alpha_2`, `flag.url_png`, `capitals[0].name`,
  /// `region`, `population`, `currencies[0].code`, `coordinates.lat/lng`,
  /// `area.kilometers`.
  factory Country.fromJson(Map<String, dynamic> json) {
    final names = _map(json['names']);
    final codes = _map(json['codes']);
    final flag = _map(json['flag']);
    final coordinates = _map(json['coordinates']);
    final area = _map(json['area']);

    return Country(
      name: (names['common'] as String?) ?? 'Unknown',
      alpha2: ((codes['alpha_2'] as String?) ?? '').toLowerCase(),
      flagUrl: (flag['url_png'] as String?) ?? '',
      capital: _firstCapital(json['capitals']),
      region: (json['region'] as String?) ?? 'Unknown',
      population: (json['population'] as num?)?.toInt() ?? 0,
      currencyCode: _firstCurrencyCode(json['currencies']),
      currencyName: _firstCurrencyName(json['currencies']),
      lat: (coordinates['lat'] as num?)?.toDouble(),
      lng: (coordinates['lng'] as num?)?.toDouble(),
      areaKm2: (area['kilometers'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Distance in km between this country and [other], or null when the API
  /// did not give coordinates for one of them.
  double? distanceTo(Country other) {
    if (lat == null || lng == null || other.lat == null || other.lng == null) {
      return null;
    }
    return distanceInKm(lat!, lng!, other.lat!, other.lng!);
  }

  static Map<String, dynamic> _map(Object? value) {
    return value is Map<String, dynamic> ? value : const <String, dynamic>{};
  }

  static String _firstCapital(Object? capitals) {
    if (capitals is! List || capitals.isEmpty) return '';
    final first = capitals.first;
    if (first is Map && first['name'] is String) return first['name'] as String;
    return first?.toString() ?? '';
  }

  static Map<String, dynamic> _firstCurrency(Object? currencies) {
    if (currencies is! List || currencies.isEmpty) {
      return const <String, dynamic>{};
    }
    final first = currencies.first;
    return first is Map<String, dynamic> ? first : const <String, dynamic>{};
  }

  static String _firstCurrencyCode(Object? currencies) {
    return (_firstCurrency(currencies)['code'] as String?)?.toUpperCase() ?? '';
  }

  static String _firstCurrencyName(Object? currencies) {
    return (_firstCurrency(currencies)['name'] as String?) ?? '';
  }
}
