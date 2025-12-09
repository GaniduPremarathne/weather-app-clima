import 'package:flutter/material.dart';
import '../../../core/models/weather_model.dart';
import '../../../core/models/forecast_model.dart';
import '../../../core/models/location_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/location_service.dart';

class WeatherProvider with ChangeNotifier {
  final ApiService _apiService;
  final LocationService _locationService;

  WeatherModel? _weather;
  ForecastModel? _forecast;
  LocationModel? _currentLocation;
  bool _isLoading = false;
  String? _error;

  WeatherProvider(this._apiService, this._locationService);

  WeatherModel? get weather => _weather;
  ForecastModel? get forecast => _forecast;
  LocationModel? get currentLocation => _currentLocation;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load weather using the device's current location (GPS + reverse geocode)
  Future<void> loadCurrentLocationWeather() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get current location as a LocationModel (with name, country, etc.)
      _currentLocation = await _locationService.getCurrentLocation();

      await _loadWeatherForCoordinates(
        _currentLocation!.lat,
        _currentLocation!.lon,
      );
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load weather for specific coordinates.
  /// If [location] is provided, it becomes the active currentLocation.
  Future<void> loadWeatherForLocation(
    double lat,
    double lon, {
    LocationModel? location,
  }) async {
    _isLoading = true;
    _error = null;

    // IMPORTANT: when user selects from Search/Favorites,
    // we update the currentLocation used for display on Home.
    if (location != null) {
      _currentLocation = location;
    }

    notifyListeners();

    try {
      await _loadWeatherForCoordinates(lat, lon);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadWeatherForCoordinates(double lat, double lon) async {
    try {
      final results = await Future.wait([
        _apiService.getCurrentWeather(lat, lon),
        _apiService.getForecast(lat, lon),
      ]);

      _weather = results[0] as WeatherModel;
      _forecast = results[1] as ForecastModel;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      // Let outer methods handle error & state
      rethrow;
    }
  }

  /// Refresh weather for the currently active location.
  ///
  /// Priority:
  /// 1. If _currentLocation exists (from GPS or Search/Favorites), use that.
  /// 2. Else if we only have weather, use its lat/lon.
  /// 3. Else fall back to device current location.
  Future<void> refreshWeather() async {
    if (_currentLocation != null) {
      await loadWeatherForLocation(
        _currentLocation!.lat,
        _currentLocation!.lon,
        location: _currentLocation,
      );
    } else if (_weather != null) {
      await loadWeatherForLocation(
        _weather!.lat,
        _weather!.lon,
      );
    } else {
      await loadCurrentLocationWeather();
    }
  }
}
