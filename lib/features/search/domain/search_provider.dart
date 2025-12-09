import 'package:flutter/material.dart';
import '../../../core/models/location_model.dart';
import '../../../core/services/api_service.dart';

class SearchProvider with ChangeNotifier {
  final ApiService _apiService;

  List<LocationModel> _searchResults = [];
  bool _isSearching = false;
  String? _error;

  SearchProvider(this._apiService);

  List<LocationModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String? get error => _error;

  Future<void> searchLocations(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    _error = null;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchLocation(query);
      _isSearching = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _error = null;
    notifyListeners();
  }
}
