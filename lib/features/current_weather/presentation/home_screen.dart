import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/comfort_suggestion/data/comfort_service.dart';
import '../../../features/comfort_suggestion/presentation/comfort_card.dart';
import '../domain/weather_provider.dart';
import '../../search/presentation/search_screen.dart';
import '../../forecast/presentation/forecast_screen.dart';
import '../../favorites/presentation/favorites_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import 'widgets/hero_section.dart';
import 'widgets/metrics_grid.dart';
import 'widgets/hourly_forecast_strip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ComfortService _comfortService = ComfortService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WeatherProvider>().loadCurrentLocationWeather();
    });
  }

  void _openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchScreen()),
    );
  }

  void _openForecast() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForecastScreen()),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  void _openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, _) {
          if (weatherProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryOrange),
            );
          }

          if (weatherProvider.error != null) {
            return _buildErrorState(weatherProvider.error!);
          }

          if (weatherProvider.weather == null) {
            return const Center(child: Text('No weather data available'));
          }

          final weather = weatherProvider.weather!;
          final forecast = weatherProvider.forecast;
          final comfortSuggestion = _comfortService.generateSuggestion(weather);

          // NEW: decide what city name to display
          final cityDisplayName =
              weatherProvider.currentLocation?.displayName ??
                  weather.cityName;

          return RefreshIndicator(
            onRefresh: () => weatherProvider.refreshWeather(),
            color: AppColors.primaryOrange,
            backgroundColor: AppColors.surfaceDark,
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          Expanded(child: _buildSearchButton()),
                          const SizedBox(width: 12),
                          _buildIconButton(
                            Icons.view_list_rounded,
                            _openForecast,
                          ),
                          const SizedBox(width: 12),
                          _buildIconButton(
                            Icons.favorite_rounded,
                            _openFavorites,
                          ),
                          const SizedBox(width: 12),
                          _buildIconButton(
                            Icons.settings_rounded,
                            _openSettings,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        // UPDATED: pass displayNameOverride to HeroSection
                        HeroSection(
                          weather: weather,
                          displayNameOverride: cityDisplayName,
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: ComfortCard(suggestion: comfortSuggestion),
                        ),
                        const SizedBox(height: 20),
                        if (forecast != null &&
                            forecast.hourlyForecasts.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: HourlyForecastStrip(
                              hours: forecast.hourlyForecasts,
                            ),
                          ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MetricsGrid(weather: weather),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchButton() {
    return GestureDetector(
      onTap: _openSearch,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: AppColors.cardDark),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Text(
              'Search city...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.cardDark),
        child: Icon(icon, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final isLocationError =
        error.toLowerCase().contains('location') ||
        error.toLowerCase().contains('permission');

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isLocationError
                  ? Icons.location_off_rounded
                  : Icons.error_outline_rounded,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 24),
            Text(
              isLocationError
                  ? 'Location Access Required'
                  : 'Something went wrong',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isLocationError) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDark,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'This app needs access to your location to display weather for your area.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      context
                          .read<WeatherProvider>()
                          .loadCurrentLocationWeather();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryOrange,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 14,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.refresh_rounded),
                        const SizedBox(width: 8),
                        Text(
                          isLocationError ? 'Enable Location' : 'Try Again',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Or search for a city below',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
