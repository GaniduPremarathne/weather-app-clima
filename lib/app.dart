import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/services/api_service.dart';
import 'core/services/location_service.dart';
import 'core/services/storage_service.dart';
import 'features/current_weather/domain/weather_provider.dart';
import 'features/search/domain/search_provider.dart';
import 'features/favorites/domain/favorites_provider.dart';
import 'features/settings/domain/settings_provider.dart';
import 'features/current_weather/presentation/home_screen.dart';

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    final locationService = LocationService();
    final storageService = StorageService();

    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        Provider<LocationService>.value(value: locationService),
        Provider<StorageService>.value(value: storageService),
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(apiService, locationService),
        ),
        ChangeNotifierProvider(
          create: (_) => SearchProvider(apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(storageService),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(storageService),
        ),
      ],
      child: MaterialApp(
        title: 'Weather',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const HomeScreen(),
      ),
    );
  }
}
