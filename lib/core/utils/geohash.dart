import 'dart:math' as math;

class GeoHash {
  const GeoHash._();

  static const _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';
  static const _bits = [16, 8, 4, 2, 1];

  static String encode({
    required double latitude,
    required double longitude,
    int precision = 6,
  }) {
    var latRange = [-90.0, 90.0];
    var lngRange = [-180.0, 180.0];
    final geohash = StringBuffer();
    var isEven = true;
    var bit = 0;
    var ch = 0;

    while (geohash.length < precision) {
      if (isEven) {
        final mid = (lngRange[0] + lngRange[1]) / 2;
        if (longitude > mid) {
          ch |= _bits[bit];
          lngRange[0] = mid;
        } else {
          lngRange[1] = mid;
        }
      } else {
        final mid = (latRange[0] + latRange[1]) / 2;
        if (latitude > mid) {
          ch |= _bits[bit];
          latRange[0] = mid;
        } else {
          latRange[1] = mid;
        }
      }

      isEven = !isEven;
      if (bit < 4) {
        bit++;
      } else {
        geohash.write(_base32[ch]);
        bit = 0;
        ch = 0;
      }
    }

    return geohash.toString();
  }

  static List<String> neighborhood({
    required double latitude,
    required double longitude,
    int precision = 6,
    double radiusKm = 5,
  }) {
    final latOffset = radiusKm / 111.0;
    final lngOffset =
        radiusKm / (111.320 * math.cos(latitude * math.pi / 180).abs().clamp(0.2, 1.0));

    final points = <({double lat, double lng})>[
      (lat: latitude, lng: longitude),
      (lat: latitude + latOffset, lng: longitude),
      (lat: latitude - latOffset, lng: longitude),
      (lat: latitude, lng: longitude + lngOffset),
      (lat: latitude, lng: longitude - lngOffset),
      (lat: latitude + latOffset, lng: longitude + lngOffset),
      (lat: latitude + latOffset, lng: longitude - lngOffset),
      (lat: latitude - latOffset, lng: longitude + lngOffset),
      (lat: latitude - latOffset, lng: longitude - lngOffset),
    ];

    return {
      for (final point in points)
        encode(
          latitude: point.lat,
          longitude: point.lng,
          precision: precision,
        ),
    }.toList();
  }
}

