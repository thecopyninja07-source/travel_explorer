/// Current weather for a place, built from the Open-Meteo JSON.
class Weather {
  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.code,
    required this.time,
  });

  final double temperature;
  final double windSpeed;

  /// WMO weather code: 0 is clear sky, 61 is rain, 95 is a thunderstorm.
  final int code;
  final String time;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current_weather'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('No current_weather in the response');
    }
    return Weather(
      temperature: (current['temperature'] as num?)?.toDouble() ?? 0,
      windSpeed: (current['windspeed'] as num?)?.toDouble() ?? 0,
      code: (current['weathercode'] as num?)?.toInt() ?? -1,
      time: (current['time'] as String?) ?? '',
    );
  }

  /// A short text for the WMO code, written for a traveller.
  String get description {
    switch (code) {
      case 0:
        return 'Clear sky';
      case 1:
        return 'Mainly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Fog';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 56:
      case 57:
        return 'Freezing drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 77:
        return 'Snow grains';
      case 80:
      case 81:
      case 82:
        return 'Rain showers';
      case 85:
      case 86:
        return 'Snow showers';
      case 95:
        return 'Thunderstorm';
      case 96:
      case 99:
        return 'Thunderstorm with hail';
      default:
        return 'Unknown weather';
    }
  }
}
