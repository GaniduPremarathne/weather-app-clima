import 'package:flutter/material.dart';
import '../models/weather_model.dart';

class AppColors {
  static const Color primaryOrange = Color(0xFFFF8C42);
  static const Color deepOrange = Color(0xFFFF6B35);
  static const Color warmYellow = Color(0xFFFFC845);
  static const Color paleYellow = Color(0xFFFFE5B4);

  static const Color backgroundDark = Color(0xFF1A1A1A);
  static const Color surfaceDark = Color(0xFF2A2A2A);
  static const Color cardDark = Color(0xFF353535);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textTertiary = Color(0xFF808080);

  static const Color error = Color(0xFFFF5252);
  static const Color success = Color(0xFF4CAF50);

  static LinearGradient getWeatherGradient(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.sunny:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFF8C42),
            Color(0xFFFFC845),
          ],
        );
      case WeatherCondition.clearNight:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2C2C54),
            Color(0xFF3B3B6B),
          ],
        );
      case WeatherCondition.cloudy:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF6B7280),
            Color(0xFF9CA3AF),
          ],
        );
      case WeatherCondition.rainy:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF4B5563),
            Color(0xFF6B7280),
          ],
        );
      case WeatherCondition.snowy:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD1D5DB),
            Color(0xFFE5E7EB),
          ],
        );
      case WeatherCondition.thunderstorm:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF374151),
            Color(0xFF4B5563),
          ],
        );
    }
  }

  static Color getWeatherAccent(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.sunny:
        return warmYellow;
      case WeatherCondition.clearNight:
        return const Color(0xFF8B8BC7);
      case WeatherCondition.cloudy:
        return const Color(0xFF9CA3AF);
      case WeatherCondition.rainy:
        return const Color(0xFF60A5FA);
      case WeatherCondition.snowy:
        return const Color(0xFFE0E7FF);
      case WeatherCondition.thunderstorm:
        return const Color(0xFFFBBF24);
    }
  }
}
