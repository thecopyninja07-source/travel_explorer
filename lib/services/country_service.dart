import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';
import 'api_exception.dart';

/// One page of the country list.
class CountryPage {
  const CountryPage(this.countries, this.more);

  final List<Country> countries;

  /// True when the API has another page after this one.
  final bool more;
}

/// All HTTP code for REST Countries v5 lives here, never in a widget.
class CountryService {
  CountryService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Can be overridden at build time to test without using the quota:
  /// `--dart-define=RC_BASE_URL=http://127.0.0.1:8089/countries/v5`
  static const String _baseUrl = String.fromEnvironment(
    'RC_BASE_URL',
    defaultValue: 'https://api.restcountries.com/countries/v5',
  );
  static const int _pageSize = 100;
  static const int _maxCountries = 300;

  /// Ask the API for only the fields the app uses. Smaller response, less
  /// bandwidth, and no surprises when the API adds a field.
  static const String _fields = 'names.common,codes.alpha_2,flag.url_png,'
      'capitals,region,subregion,population,currencies,coordinates,'
      'area.kilometers';

  /// The key is given at run time, never written in the code:
  /// `flutter run --dart-define=RC_API_KEY=your_key`
  static const String _apiKey = String.fromEnvironment('RC_API_KEY');

  /// Loads every country, page by page (100 per request on the free plan).
  ///
  /// This is called once by the provider, not by a widget.
  Future<List<Country>> fetchAll() async {
    if (_apiKey.isEmpty) {
      throw const ApiException(
        'No API key found.\n'
        'Start the app with --dart-define=RC_API_KEY=your_key.\n'
        'See the README for the exact command.',
        canRetry: false,
      );
    }

    final countries = <Country>[];
    var offset = 0;
    var more = true;

    while (more && offset < _maxCountries) {
      final page = await _fetchPage(offset);
      countries.addAll(page.countries);
      more = page.more;
      offset += _pageSize;
    }

    if (countries.isEmpty) {
      throw const ApiException(
        'The API returned no countries. Please try again.',
        canRetry: true,
      );
    }

    // Remove doubles: two pages can overlap when data changes between calls.
    final seen = <String>{};
    final unique = <Country>[];
    for (final country in countries) {
      if (country.alpha2.isEmpty) continue;
      if (seen.add(country.alpha2)) unique.add(country);
    }
    unique.sort((a, b) => a.name.compareTo(b.name));
    return unique;
  }

  Future<CountryPage> _fetchPage(int offset) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'limit': '$_pageSize',
      'offset': '$offset',
      'response_fields': _fields,
    });

    try {
      final response = await _client.get(
        uri,
        headers: {'Authorization': 'Bearer $_apiKey'},
      ).timeout(const Duration(seconds: 20));

      _check(response);

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const ApiException('The API sent an unknown answer.');
      }
      final data = body['data'];
      if (data is! Map<String, dynamic>) {
        throw const ApiException('The API sent an unknown answer.');
      }

      final objects = data['objects'];
      final list = objects is List ? objects : const <dynamic>[];
      final countries = list
          .whereType<Map<String, dynamic>>()
          .map(Country.fromJson)
          .toList();

      final meta = data['meta'];
      final more = meta is Map && meta['more'] == true;
      return CountryPage(countries, more);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('The API sent data the app cannot read.');
    } catch (_) {
      throw const ApiException(
        'Cannot reach the country service.\nCheck your connection.',
        canRetry: true,
      );
    }
  }

  /// Turns an HTTP status into a message a student can understand.
  void _check(http.Response response) {
    final code = response.statusCode;
    if (code == 200) return;

    if (code == 401) {
      throw const ApiException(
        'API key problem. Check that your key is correct and active.',
        canRetry: false,
      );
    }
    if (code == 429) {
      throw const ApiException(
        'Monthly request limit reached. Try again later.',
        canRetry: false,
      );
    }
    if (code >= 400 && code < 500) {
      throw ApiException(
        'The request was refused (error $code). '
        'The app code must be fixed, a retry will not help.',
        canRetry: false,
      );
    }
    throw ApiException(
      'The country service has a problem (error $code). Please try again.',
      canRetry: true,
    );
  }
}
