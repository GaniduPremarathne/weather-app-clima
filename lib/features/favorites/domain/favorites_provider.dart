import 'package:flutter/material.dart';
import '../../../core/models/location_model.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/dummy_data_service.dart';

class FavoritesProvider with ChangeNotifier {
  final StorageService _storageService;

  List<LocationModel> _favorites = [];
  bool _isLoading = false;
  Set<String> _dummyLocationKeys = {}; // Track dummy locations by key

  FavoritesProvider(this._storageService) {
    loadFavorites();
  }

  List<LocationModel> get favorites => _favorites;
  bool get isLoading => _isLoading;

  /// Check if a location is a dummy location (not from storage)
  bool isDummyLocation(LocationModel location) {
    final key = '${location.lat},${location.lon}';
    return _dummyLocationKeys.contains(key);
  }

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      _favorites = await _storageService.getFavorites();

      // If no favorites exist, initialize with dummy data
      if (_favorites.isEmpty) {
        _favorites = DummyDataService.getDummyLocations();
        // Mark all as dummy
        _dummyLocationKeys = _favorites
            .map((loc) => '${loc.lat},${loc.lon}')
            .toSet();
      } else {
        // No dummy locations when real favorites exist
        _dummyLocationKeys.clear();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addFavorite(LocationModel location) async {
    await _storageService.addFavorite(location);
    await loadFavorites();
  }

  Future<void> removeFavorite(double lat, double lon) async {
    final isDummy = _dummyLocationKeys.contains('$lat,$lon');

    if (isDummy) {
      // For dummy data, just remove from the list
      _favorites.removeWhere((loc) => loc.lat == lat && loc.lon == lon);
      _dummyLocationKeys.remove('$lat,$lon');
      notifyListeners();
    } else {
      // For real data, remove from storage
      await _storageService.removeFavorite(lat, lon);
      await loadFavorites();
    }
  }

  Future<void> updateFavorite(LocationModel updatedLocation) async {
    final isDummy = _dummyLocationKeys.contains(
      '${updatedLocation.lat},${updatedLocation.lon}',
    );

    if (isDummy) {
      // For dummy data, convert to real favorite and save to storage
      // Remove old dummy and add as real
      _favorites.removeWhere(
        (loc) =>
            loc.lat == updatedLocation.lat && loc.lon == updatedLocation.lon,
      );
      _dummyLocationKeys.remove(
        '${updatedLocation.lat},${updatedLocation.lon}',
      );
      await _storageService.addFavorite(updatedLocation);
      await loadFavorites();
    } else {
      // For real data, update in storage
      await _storageService.updateFavorite(updatedLocation);
      await loadFavorites();
    }
  }

  Future<void> reorderFavorites(List<LocationModel> reorderedFavorites) async {
    await _storageService.reorderFavorites(reorderedFavorites);
    await loadFavorites();
  }

  Future<bool> isFavorite(double lat, double lon) async {
    return await _storageService.isFavorite(lat, lon);
  }
}
