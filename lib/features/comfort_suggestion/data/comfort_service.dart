import '../../../core/models/weather_model.dart';
import '../domain/comfort_model.dart';

class ComfortService {
  ComfortSuggestion generateSuggestion(WeatherModel weather) {
    final temp = weather.temperature;
    final humidity = weather.humidity;
    final windSpeed = weather.windSpeed;
    final condition = weather.condition.toLowerCase();

    if (condition.contains('rain') || condition.contains('drizzle')) {
      return ComfortSuggestion(
        title: 'Rainy Day',
        suggestion: 'Take an umbrella and wear waterproof jacket.',
        icon: '☔',
        level: ComfortLevel.moderate,
      );
    }

    if (condition.contains('snow')) {
      return ComfortSuggestion(
        title: 'Snowy Weather',
        suggestion: 'Bundle up! Heavy coat, gloves, and boots recommended.',
        icon: '❄️',
        level: ComfortLevel.uncomfortable,
      );
    }

    if (condition.contains('thunder')) {
      return ComfortSuggestion(
        title: 'Stormy Weather',
        suggestion: 'Stay indoors if possible. Heavy rain gear if going out.',
        icon: '⛈️',
        level: ComfortLevel.uncomfortable,
      );
    }

    if (temp >= 30) {
      if (humidity > 70) {
        return ComfortSuggestion(
          title: 'Hot & Humid',
          suggestion:
              'Very hot! Light, breathable clothing. Stay hydrated.',
          icon: '🥵',
          level: ComfortLevel.uncomfortable,
        );
      } else {
        return ComfortSuggestion(
          title: 'Hot Day',
          suggestion:
              'Wear light clothes, sunglasses, and use sunscreen.',
          icon: '☀️',
          level: ComfortLevel.moderate,
        );
      }
    }

    if (temp >= 25) {
      return ComfortSuggestion(
        title: 'Warm & Pleasant',
        suggestion: 'Perfect weather! T-shirt and shorts recommended.',
        icon: '😎',
        level: ComfortLevel.comfortable,
      );
    }

    if (temp >= 20) {
      if (windSpeed > 5) {
        return ComfortSuggestion(
          title: 'Mild & Breezy',
          suggestion: 'Light jacket recommended due to wind.',
          icon: '🍃',
          level: ComfortLevel.comfortable,
        );
      }
      return ComfortSuggestion(
        title: 'Comfortable',
        suggestion: 'Great weather! Long sleeves or light layers.',
        icon: '👕',
        level: ComfortLevel.comfortable,
      );
    }

    if (temp >= 15) {
      return ComfortSuggestion(
        title: 'Cool Weather',
        suggestion: 'Bring a jacket or hoodie. Comfortable layers.',
        icon: '🧥',
        level: ComfortLevel.comfortable,
      );
    }

    if (temp >= 10) {
      return ComfortSuggestion(
        title: 'Chilly',
        suggestion: 'Wear a warm jacket. Consider a scarf.',
        icon: '🧣',
        level: ComfortLevel.moderate,
      );
    }

    if (temp >= 0) {
      return ComfortSuggestion(
        title: 'Cold',
        suggestion: 'Heavy jacket, warm layers, and gloves recommended.',
        icon: '🧤',
        level: ComfortLevel.uncomfortable,
      );
    }

    return ComfortSuggestion(
      title: 'Very Cold',
      suggestion: 'Bundle up! Winter coat, gloves, hat, and scarf essential.',
      icon: '🥶',
      level: ComfortLevel.uncomfortable,
    );
  }
}
