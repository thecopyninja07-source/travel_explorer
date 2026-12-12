import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'api_exception.dart';

/// Current weather from Open-Meteo. No API key needed.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Weather at one latitude/longitude pair.
  Future<Weather> fetch(double latitude, double longitude) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current_weather': 'true',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw ApiException(
          'The weather service answered with error ${response.statusCode}.',
        );
      }

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const ApiException('The weather service sent an unknown answer.');
      }
      return Weather.fromJson(body);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException(
        'This place has no weather data. Try another country.',
      );
    } catch (_) {
      throw const ApiException('Cannot reach the weather service.');
    }
  }
}
