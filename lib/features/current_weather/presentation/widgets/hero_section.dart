import 'package:flutter/material.dart';
import '../../../../core/models/weather_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/weather_icon.dart';

class HeroSection extends StatelessWidget {
  final WeatherModel weather;

  /// Optional override for the city name.
  /// This will usually come from LocationModel.displayName
  /// (e.g. "Tokyo, Japan") instead of the raw API "name".
  final String? displayNameOverride;

  const HeroSection({
    super.key,
    required this.weather,
    this.displayNameOverride,
  });

  @override
  Widget build(BuildContext context) {
    final gradient =
        AppColors.getWeatherGradient(weather.getWeatherCondition());

    // Prefer override (LocationModel.displayName) if provided,
    // otherwise fall back to the weather.cityName from API.
    final String cityToShow;
    if (displayNameOverride != null &&
        displayNameOverride!.trim().isNotEmpty) {
      cityToShow = displayNameOverride!;
    } else {
      cityToShow = weather.cityName;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              cityToShow,
              style: Theme.of(context).textTheme.headlineMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperature.round()}°',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WeatherIcon(
                        iconCode: weather.icon,
                        size: 60,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        weather.description.toUpperCase(),
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
