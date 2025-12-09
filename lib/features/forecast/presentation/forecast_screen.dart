import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/sharp_card.dart';
import '../../../core/widgets/weather_icon.dart';
import '../../current_weather/domain/weather_provider.dart';

class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceDark,
        title: const Text('7-Day Forecast'),
        elevation: 0,
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, _) {
          final forecast = weatherProvider.forecast;

          if (forecast == null || forecast.dailyForecasts.isEmpty) {
            return const Center(
              child: Text('No forecast data available'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: forecast.dailyForecasts.length,
            itemBuilder: (context, index) {
              final day = forecast.dailyForecasts[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SharpCard(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          day.getDayName(),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      WeatherIcon(
                        iconCode: day.icon,
                        size: 50,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${day.maxTemp.round()}°',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${day.minTemp.round()}°',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(color: AppColors.textTertiary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              day.description,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(day.pop * 100).round()}% rain',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall!
                                  .copyWith(color: AppColors.textTertiary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
