import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/location_model.dart';

class StorageService {
  static const String _favoritesKey = 'favorites';
  static const String _metricsKey = 'visible_metrics';

  Future<List<LocationModel>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];
    return favoritesJson
        .map((json) => LocationModel.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> addFavorite(LocationModel location) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    bool exists = favorites.any(
      (loc) => loc.lat == location.lat && loc.lon == location.lon,
    );

    if (!exists) {
      favorites.add(location);
      final favoritesJson = favorites
          .map((loc) => jsonEncode(loc.toJson()))
          .toList();
      await prefs.setStringList(_favoritesKey, favoritesJson);
    }
  }

  Future<void> removeFavorite(double lat, double lon) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    favorites.removeWhere((loc) => loc.lat == lat && loc.lon == lon);
    final favoritesJson = favorites
        .map((loc) => jsonEncode(loc.toJson()))
        .toList();
    await prefs.setStringList(_favoritesKey, favoritesJson);
  }

  Future<void> updateFavorite(LocationModel updatedLocation) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();

    final index = favorites.indexWhere(
      (loc) => loc.lat == updatedLocation.lat && loc.lon == updatedLocation.lon,
    );

    if (index != -1) {
      favorites[index] = updatedLocation;
      final favoritesJson = favorites
          .map((loc) => jsonEncode(loc.toJson()))
          .toList();
      await prefs.setStringList(_favoritesKey, favoritesJson);
    }
  }

  Future<void> reorderFavorites(List<LocationModel> reorderedFavorites) async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = reorderedFavorites
        .map((loc) => jsonEncode(loc.toJson()))
        .toList();
    await prefs.setStringList(_favoritesKey, favoritesJson);
  }

  Future<bool> isFavorite(double lat, double lon) async {
    final favorites = await getFavorites();
    return favorites.any((loc) => loc.lat == lat && loc.lon == lon);
  }

  Future<Map<String, bool>> getVisibleMetrics() async {
    final prefs = await SharedPreferences.getInstance();
    final metricsJson = prefs.getString(_metricsKey);
    if (metricsJson != null) {
      final Map<String, dynamic> decoded = jsonDecode(metricsJson);
      return decoded.map((key, value) => MapEntry(key, value as bool));
    }
    return {
      'feels_like': true,
      'humidity': true,
      'wind': true,
      'pressure': true,
      'visibility': true,
      'sunrise_sunset': true,
    };
  }

  Future<void> saveVisibleMetrics(Map<String, bool> metrics) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_metricsKey, jsonEncode(metrics));
  }
}
