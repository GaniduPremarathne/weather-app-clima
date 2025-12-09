import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';

class SettingsProvider with ChangeNotifier {
  final StorageService _storageService;

  Map<String, bool> _visibleMetrics = {
    'feels_like': true,
    'humidity': true,
    'wind': true,
    'pressure': true,
    'visibility': true,
    'sunrise_sunset': true,
  };

  SettingsProvider(this._storageService) {
    loadSettings();
  }

  Map<String, bool> get visibleMetrics => _visibleMetrics;

  Future<void> loadSettings() async {
    _visibleMetrics = await _storageService.getVisibleMetrics();
    notifyListeners();
  }

  Future<void> toggleMetric(String key) async {
    _visibleMetrics[key] = !(_visibleMetrics[key] ?? true);
    await _storageService.saveVisibleMetrics(_visibleMetrics);
    notifyListeners();
  }

  bool isMetricVisible(String key) {
    return _visibleMetrics[key] ?? true;
  }
}
