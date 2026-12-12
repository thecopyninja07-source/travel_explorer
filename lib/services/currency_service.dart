import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/currency_rate.dart';
import 'api_exception.dart';

/// Exchange rates from Frankfurter. No API key needed.
///
/// Frankfurter supports about 30 currencies only. TND, for example, is not
/// supported: the app must say so instead of crashing.
class CurrencyService {
  CurrencyService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// The supported currencies are the same all day, so they are loaded once
  /// and kept in memory for the whole app.
  Set<String>? _supportedCodes;

  Future<Set<String>> supportedCurrencies() async {
    if (_supportedCodes != null) return _supportedCodes!;

    try {
      final response = await _client
          .get(Uri.https('api.frankfurter.dev', '/v1/currencies'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw ApiException(
          'The currency service answered with error ${response.statusCode}.',
        );
      }

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const ApiException(
          'The currency service sent an unknown answer.',
        );
      }
      _supportedCodes = body.keys.toSet();
      return _supportedCodes!;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Cannot reach the currency service.');
    }
  }

  /// Rate for one unit of [from] in [to], for example EUR -> USD.
  Future<CurrencyRate> rate(String from, String to) async {
    if (from.isEmpty || to.isEmpty) {
      throw const ApiException('This country has no currency code.');
    }
    if (from == to) {
      return CurrencyRate(
        from: from,
        to: to,
        rate: 1,
        date: DateTime.now().toIso8601String().split('T').first,
      );
    }

    final supported = await supportedCurrencies();
    if (!supported.contains(from) || !supported.contains(to)) {
      throw ApiException(
        'Frankfurter does not support $from or $to. '
        'It covers about 30 major currencies only.',
        canRetry: false,
      );
    }

    final uri = Uri.https('api.frankfurter.dev', '/v1/latest', {
      'from': from,
      'to': to,
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 404) {
        throw ApiException(
          'No exchange rate for $from to $to.',
          canRetry: false,
        );
      }
      if (response.statusCode != 200) {
        throw ApiException(
          'The currency service answered with error ${response.statusCode}.',
        );
      }

      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) {
        throw const ApiException(
          'The currency service sent an unknown answer.',
        );
      }
      return CurrencyRate.fromJson(from, to, body);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Cannot reach the currency service.');
    }
  }
}
