import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class DummyDataService {
  // Dummy locations for initial testing
  static List<LocationModel> getDummyLocations() {
    return [
      LocationModel(name: 'London', lat: 51.5074, lon: -0.1278, country: 'GB'),
      LocationModel(
        name: 'New York',
        lat: 40.7128,
        lon: -74.0060,
        country: 'US',
      ),
      LocationModel(name: 'Tokyo', lat: 35.6762, lon: 139.6503, country: 'JP'),
      LocationModel(name: 'Paris', lat: 48.8566, lon: 2.3522, country: 'FR'),
      LocationModel(
        name: 'Sydney',
        lat: -33.8688,
        lon: 151.2093,
        country: 'AU',
      ),
    ];
  }

  // Dummy weather data for testing
  static WeatherModel getDummyWeather() {
    final now = DateTime.now();
    return WeatherModel(
      cityName: 'London',
      temperature: 15.5,
      feelsLike: 14.2,
      humidity: 72,
      windSpeed: 4.5,
      description: 'Partly Cloudy',
      pressure: 1013,
      visibility: 10000,
      lat: 51.5074,
      lon: -0.1278,
      sunrise: now.millisecondsSinceEpoch ~/ 1000,
      sunset:
          (now.add(const Duration(hours: 9)).millisecondsSinceEpoch ~/ 1000),
      condition: 'Clouds',
      icon: '02d',
      timestamp: now,
    );
  }

  // Dummy forecast data for testing
  static ForecastModel getDummyForecast() {
    final now = DateTime.now();
    final timestamps = List.generate(7, (i) {
      final date = now.add(Duration(days: i));
      return date.millisecondsSinceEpoch ~/ 1000;
    });

    return ForecastModel(
      cityName: 'London',
      hourlyForecasts: [],
      dailyForecasts: [
        DailyForecast(
          dt: timestamps[0],
          maxTemp: 18.0,
          minTemp: 12.0,
          humidity: 70,
          description: 'Partly Cloudy',
          condition: 'Clouds',
          icon: '02d',
          windSpeed: 4.5,
          pop: 0.1,
        ),
        DailyForecast(
          dt: timestamps[1],
          maxTemp: 20.0,
          minTemp: 14.0,
          humidity: 65,
          description: 'Sunny',
          condition: 'Clear',
          icon: '01d',
          windSpeed: 3.2,
          pop: 0.0,
        ),
        DailyForecast(
          dt: timestamps[2],
          maxTemp: 17.0,
          minTemp: 11.0,
          humidity: 80,
          description: 'Rainy',
          condition: 'Rain',
          icon: '10d',
          windSpeed: 6.5,
          pop: 0.8,
        ),
        DailyForecast(
          dt: timestamps[3],
          maxTemp: 19.0,
          minTemp: 13.0,
          humidity: 72,
          description: 'Cloudy',
          condition: 'Clouds',
          icon: '04d',
          windSpeed: 5.1,
          pop: 0.3,
        ),
        DailyForecast(
          dt: timestamps[4],
          maxTemp: 21.0,
          minTemp: 15.0,
          humidity: 60,
          description: 'Sunny',
          condition: 'Clear',
          icon: '01d',
          windSpeed: 2.8,
          pop: 0.0,
        ),
        DailyForecast(
          dt: timestamps[5],
          maxTemp: 22.0,
          minTemp: 16.0,
          humidity: 55,
          description: 'Sunny',
          condition: 'Clear',
          icon: '01d',
          windSpeed: 2.5,
          pop: 0.0,
        ),
        DailyForecast(
          dt: timestamps[6],
          maxTemp: 18.0,
          minTemp: 12.0,
          humidity: 75,
          description: 'Partly Cloudy',
          condition: 'Clouds',
          icon: '02d',
          windSpeed: 4.0,
          pop: 0.2,
        ),
      ],
    );
  }
}
