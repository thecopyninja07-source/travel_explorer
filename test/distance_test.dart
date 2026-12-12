import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/utils/distance.dart';

void main() {
  group('distanceInKm', () {
    test('is zero for the same point', () {
      expect(distanceInKm(36.8, 10.2, 36.8, 10.2), closeTo(0, 0.001));
    });

    test('Tunis to Paris is about 1500 km', () {
      // Tunis 36.8 / 10.2, Paris 48.85 / 2.35
      final km = distanceInKm(36.8, 10.2, 48.85, 2.35);
      expect(km, greaterThan(1450));
      expect(km, lessThan(1550));
    });

    test('is the same in both directions', () {
      final a = distanceInKm(36.8, 10.2, 48.85, 2.35);
      final b = distanceInKm(48.85, 2.35, 36.8, 10.2);
      expect(a, closeTo(b, 0.001));
    });
  });

  group('Country', () {
    test('reads the REST Countries v5 fields', () {
      final country = Country.fromJson({
        'names': {'common': 'Tunisia'},
        'codes': {'alpha_2': 'TN'},
        'flag': {'url_png': 'https://flags.restcountries.com/v5/w320/tn.png'},
        'capitals': [
          {'name': 'Tunis'},
        ],
        'region': 'Africa',
        'population': 12200000,
        'currencies': [
          {'code': 'TND', 'name': 'Tunisian dinar'},
        ],
        'coordinates': {'lat': 34.0, 'lng': 9.0},
        'area': {'kilometers': 163610},
      });

      expect(country.name, 'Tunisia');
      expect(country.alpha2, 'tn');
      expect(country.capital, 'Tunis');
      expect(country.currencyCode, 'TND');
      expect(country.population, 12200000);
      expect(country.areaKm2, 163610);
    });

    test('does not crash when fields are missing', () {
      final country = Country.fromJson({'names': {'common': 'Test Land'}});

      expect(country.name, 'Test Land');
      expect(country.capital, '');
      expect(country.currencyCode, '');
      expect(country.lat, isNull);
      expect(country.distanceTo(country), isNull);
    });
  });
}
