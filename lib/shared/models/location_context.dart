class LocationContext {
  const LocationContext({
    required this.latitude,
    required this.longitude,
    required this.geohash5,
    required this.geohash6,
    required this.nearbyGeohash6,
  });

  final double latitude;
  final double longitude;
  final String geohash5;
  final String geohash6;
  final List<String> nearbyGeohash6;
}

