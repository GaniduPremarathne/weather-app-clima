import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/sharp_card.dart';
import '../domain/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceDark,
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'VISIBLE METRICS',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'Toggle which metrics appear on your dashboard',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _buildMetricToggle(
                    context,
                    'Feels Like',
                    'feels_like',
                    Icons.thermostat_rounded,
                    settings,
                  ),
                  _buildMetricToggle(
                    context,
                    'Humidity',
                    'humidity',
                    Icons.water_drop_rounded,
                    settings,
                  ),
                  _buildMetricToggle(
                    context,
                    'Wind Speed',
                    'wind',
                    Icons.air_rounded,
                    settings,
                  ),
                  _buildMetricToggle(
                    context,
                    'Pressure',
                    'pressure',
                    Icons.compress_rounded,
                    settings,
                  ),
                  _buildMetricToggle(
                    context,
                    'Visibility',
                    'visibility',
                    Icons.visibility_rounded,
                    settings,
                  ),
                  _buildMetricToggle(
                    context,
                    'Sun Times',
                    'sunrise_sunset',
                    Icons.wb_sunny_rounded,
                    settings,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMetricToggle(
    BuildContext context,
    String title,
    String key,
    IconData icon,
    SettingsProvider settings,
  ) {
    final isVisible = settings.isMetricVisible(key);

    return GestureDetector(
      onTap: () => settings.toggleMetric(key),
      child: SharpCard(
        color: isVisible ? AppColors.primaryOrange.withValues(alpha: 0.2) : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: isVisible ? AppColors.primaryOrange : AppColors.textSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: isVisible ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Container(
              width: 40,
              height: 3,
              color: isVisible ? AppColors.primaryOrange : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}
