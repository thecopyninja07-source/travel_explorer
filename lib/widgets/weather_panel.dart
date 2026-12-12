import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/api_exception.dart';
import '../services/weather_service.dart';

/// Weather of the country, from Open-Meteo: the first second API.
///
/// The HTTP call is made in [initState] and on Retry, never in build().
class WeatherPanel extends StatefulWidget {
  const WeatherPanel({super.key, required this.country});

  final Country country;

  @override
  State<WeatherPanel> createState() => _WeatherPanelState();
}

class _WeatherPanelState extends State<WeatherPanel> {
  final WeatherService _service = WeatherService();

  Weather? _weather;
  ApiException? _error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final lat = widget.country.lat;
    final lng = widget.country.lng;
    if (lat == null || lng == null) {
      setState(() {
        _error = const ApiException(
          'No coordinates for this country, so no weather.',
          canRetry: false,
        );
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final weather = await _service.fetch(lat, lng);
      if (!mounted) return;
      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  IconData get _icon {
    final code = _weather?.code ?? -1;
    if (code == 0 || code == 1) return Icons.wb_sunny_rounded;
    if (code == 2) return Icons.wb_cloudy_rounded;
    if (code == 3 || code == 45 || code == 48) return Icons.cloud_rounded;
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return Icons.ac_unit_rounded;
    }
    if (code >= 95) return Icons.thunderstorm_rounded;
    if (code >= 51) return Icons.umbrella_rounded;
    return Icons.thermostat_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.wb_cloudy_outlined,
                    size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Current weather',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('Open-Meteo',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Text('Loading weather...'),
                  ],
                ),
              )
            else if (_error != null)
              _ErrorLine(error: _error!, onRetry: _error!.canRetry ? _load : null)
            else if (_weather != null)
              Row(
                children: [
                  Icon(_icon, size: 44, color: theme.colorScheme.primary),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_weather!.temperature.round()} °C',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(_weather!.description,
                          style: theme.textTheme.bodyMedium),
                      Text(
                        'Wind ${_weather!.windSpeed.round()} km/h',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine({required this.error, this.onRetry});

  final ApiException error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(error.message,
            style: TextStyle(color: Theme.of(context).colorScheme.error)),
        if (onRetry != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
            ),
          ),
      ],
    );
  }
}
