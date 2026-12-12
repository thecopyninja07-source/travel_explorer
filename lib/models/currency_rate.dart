/// An exchange rate between two currencies, from the Frankfurter API.
class CurrencyRate {
  const CurrencyRate({
    required this.from,
    required this.to,
    required this.rate,
    required this.date,
  });

  final String from;
  final String to;

  /// For example 1 EUR = 1.08 USD, then rate is 1.08.
  final double rate;
  final String date;

  factory CurrencyRate.fromJson(String from, String to, Map<String, dynamic> json) {
    final rates = json['rates'];
    if (rates is! Map<String, dynamic>) {
      throw const FormatException('No rates in the response');
    }
    final value = rates[to];
    if (value is! num) {
      throw FormatException('No rate for $to');
    }
    return CurrencyRate(
      from: from,
      to: to,
      rate: value.toDouble(),
      date: (json['date'] as String?) ?? '',
    );
  }
}
