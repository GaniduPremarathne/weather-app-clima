import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/location_model.dart';
import 'dummy_data_service.dart';

class LocationService {
  Future<LocationModel> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Location services are disabled.';
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Location permissions are denied.';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Location permissions are permanently denied.';
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          return LocationModel(
            name: place.locality ?? 'Unknown',
            lat: position.latitude,
            lon: position.longitude,
            country: place.country ?? '',
            state: place.administrativeArea,
          );
        }
      } catch (e) {
        print('Geocoding failed - Using fallback location');
      }

      return LocationModel(
        name: 'Current Location',
        lat: position.latitude,
        lon: position.longitude,
        country: '',
      );
    } catch (e) {
      print('Location error (non-permission): $e - Using dummy location');
      return DummyDataService.getDummyLocations().first;
    }
  }
}
