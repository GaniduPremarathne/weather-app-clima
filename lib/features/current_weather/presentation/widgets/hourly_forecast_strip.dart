import 'package:flutter/material.dart';
import '../../../../core/models/forecast_model.dart';
import '../../../../core/widgets/sharp_card.dart';
import '../../../../core/widgets/weather_icon.dart';
import '../../../../core/utils/date_formatter.dart';

class HourlyForecastStrip extends StatelessWidget {
  final List<HourlyForecast> hours;

  const HourlyForecastStrip({
    super.key,
    required this.hours,
  });

  @override
  Widget build(BuildContext context) {
    return SharpCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'HOURLY FORECAST',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: hours.length,
              itemBuilder: (context, index) {
                final hour = hours[index];
                return Container(
                  width: 70,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormatter.formatHour(hour.dt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                      WeatherIcon(
                        iconCode: hour.icon,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${hour.temperature.round()}°',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
