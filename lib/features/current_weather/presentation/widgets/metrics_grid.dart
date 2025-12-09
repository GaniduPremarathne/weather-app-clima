import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/models/weather_model.dart';
import '../../../../core/widgets/sharp_card.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../settings/domain/settings_provider.dart';

class MetricsGrid extends StatelessWidget {
  final WeatherModel weather;

  const MetricsGrid({
    super.key,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return Column(
          children: [
            if (settings.isMetricVisible('feels_like'))
              _buildMetricCard(
                context,
                'Feels Like',
                '${weather.feelsLike.round()}°',
                Icons.thermostat_rounded,
              ),
            if (settings.isMetricVisible('humidity'))
              _buildMetricCard(
                context,
                'Humidity',
                '${weather.humidity}%',
                Icons.water_drop_rounded,
              ),
            if (settings.isMetricVisible('wind'))
              _buildMetricCard(
                context,
                'Wind Speed',
                '${weather.windSpeed.toStringAsFixed(1)} m/s',
                Icons.air_rounded,
              ),
            if (settings.isMetricVisible('pressure'))
              _buildMetricCard(
                context,
                'Pressure',
                '${weather.pressure} hPa',
                Icons.compress_rounded,
              ),
            if (settings.isMetricVisible('visibility'))
              _buildMetricCard(
                context,
                'Visibility',
                '${(weather.visibility / 1000).toStringAsFixed(1)} km',
                Icons.visibility_rounded,
              ),
            if (settings.isMetricVisible('sunrise_sunset'))
              _buildSunriseSunsetCard(context),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SharpCard(
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSunriseSunsetCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SharpCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  const Icon(Icons.wb_sunny_rounded, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    'Sunrise',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    DateFormatter.formatTimeFromTimestamp(weather.sunrise),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 60,
              color: Colors.white24,
            ),
            Expanded(
              child: Column(
                children: [
                  const Icon(Icons.nightlight_round, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    'Sunset',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    DateFormatter.formatTimeFromTimestamp(weather.sunset),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
