import 'package:geolocator/geolocator.dart';

import '../../app/env/app_env.dart';
import '../../shared/models/location_context.dart';
import '../utils/geohash.dart';

class LocationService {
  const LocationService();

  Future<LocationContext?> getCurrentContext() async {
    final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isServiceEnabled) {
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition();
    return _buildContext(position);
  }

  Future<LocationContext?> getLastKnownContext() async {
    final position = await Geolocator.getLastKnownPosition();
    if (position == null) {
      return null;
    }

    return _buildContext(position);
  }

  Stream<LocationContext?> watchSignificantLocationChanges() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(distanceFilter: 300),
    ).map(_buildContext);
  }

  LocationContext _buildContext(Position position) {
    return LocationContext(
      latitude: position.latitude,
      longitude: position.longitude,
      geohash5: GeoHash.encode(
        latitude: position.latitude,
        longitude: position.longitude,
        precision: 5,
      ),
      geohash6: GeoHash.encode(
        latitude: position.latitude,
        longitude: position.longitude,
        precision: 6,
      ),
      nearbyGeohash6: GeoHash.neighborhood(
        latitude: position.latitude,
        longitude: position.longitude,
        precision: 6,
        radiusKm: AppEnv.defaultDiscoveryRadiusKm,
      ),
    );
  }
}

