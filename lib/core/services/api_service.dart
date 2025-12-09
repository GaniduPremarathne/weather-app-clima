import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../models/weather_model.dart';
import '../models/location_model.dart';
import '../models/forecast_model.dart';
import 'dummy_data_service.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectionTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        queryParameters: {'appid': ApiConstants.apiKey, 'units': 'metric'},
      ),
    );
  }

  Future<WeatherModel> getCurrentWeather(double lat, double lon) async {
    try {
      final response = await _dio.get(
        ApiConstants.currentWeather,
        queryParameters: {'lat': lat, 'lon': lon},
      );
      return WeatherModel.fromJson(response.data);
    } on DioException catch (e) {
      print('API Error: ${_handleError(e)} - Using dummy data as fallback');
      return DummyDataService.getDummyWeather();
    }
  }

  Future<ForecastModel> getForecast(double lat, double lon) async {
    try {
      final response = await _dio.get(
        ApiConstants.forecast,
        queryParameters: {'lat': lat, 'lon': lon},
      );
      return ForecastModel.fromJson(response.data);
    } on DioException catch (e) {
      print('API Error: ${_handleError(e)} - Using dummy data as fallback');
      return DummyDataService.getDummyForecast();
    }
  }

  Future<List<LocationModel>> searchLocation(String query) async {
    try {
      final trimmed = query.trim();
      if (trimmed.isEmpty) {
        return [];
      }

      final response = await _dio.get(
        ApiConstants.geocoding,
        queryParameters: {'q': trimmed, 'limit': 20},
      );

      final List<dynamic> data = response.data;
      final allLocations = data
          .map((json) => LocationModel.fromJson(json))
          .toList();

      // 1) Prefer exact name matches (case-insensitive)
      final queryLower = trimmed.toLowerCase();
      final exactMatches = allLocations.where((location) {
        return location.name.toLowerCase() == queryLower;
      }).toList();

      final List<LocationModel> baseList = exactMatches.isNotEmpty
          ? exactMatches
          : allLocations;

      // 2) Deduplicate: keep at most one location per (name + country)
      final Map<String, LocationModel> uniqueByNameAndCountry = {};

      for (final loc in baseList) {
        final key = '${loc.name.toLowerCase()}_${loc.country.toLowerCase()}';

        if (!uniqueByNameAndCountry.containsKey(key)) {
          // First time we see this (name, country)
          uniqueByNameAndCountry[key] = loc;
        } else {
          final existing = uniqueByNameAndCountry[key]!;
          final existingIsMain =
              existing.state == null || existing.state!.isEmpty;
          final currentIsMain = loc.state == null || loc.state!.isEmpty;

          // Prefer entries where state is empty (often the main city)
          if (!existingIsMain && currentIsMain) {
            uniqueByNameAndCountry[key] = loc;
          }
        }
      }

      final deduped = uniqueByNameAndCountry.values.toList();

      return deduped;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          return 'Invalid API key.';
        } else if (statusCode == 404) {
          return 'Location not found.';
        } else if (statusCode == 429) {
          return 'Too many requests. Please try again later.';
        }
        return 'Server error. Please try again later.';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'An unexpected error occurred.';
    }
  }
}
