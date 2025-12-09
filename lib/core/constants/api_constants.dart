class ApiConstants {
  static const String apiKey = 'fbc216c32c587af84890e6f8a5beb1d5';
  static const String baseUrl = 'https://api.openweathermap.org';

  static const String currentWeather = '/data/2.5/weather';
  static const String forecast = '/data/2.5/forecast';
  static const String geocoding = '/geo/1.0/direct';

  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
