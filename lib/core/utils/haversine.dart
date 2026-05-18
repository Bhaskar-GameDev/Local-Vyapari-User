import 'dart:math' as math;

double haversineDistanceKm({
  required double startLat,
  required double startLng,
  required double endLat,
  required double endLng,
}) {
  const earthRadiusKm = 6371.0;
  final latDelta = _toRadians(endLat - startLat);
  final lngDelta = _toRadians(endLng - startLng);
  final startLatRad = _toRadians(startLat);
  final endLatRad = _toRadians(endLat);

  final a = math.pow(math.sin(latDelta / 2), 2) +
      math.cos(startLatRad) *
          math.cos(endLatRad) *
          math.pow(math.sin(lngDelta / 2), 2);
  final c = 2 * math.atan2(math.sqrt(a.toDouble()), math.sqrt(1 - a));

  return earthRadiusKm * c;
}

double _toRadians(double degrees) => degrees * math.pi / 180.0;

