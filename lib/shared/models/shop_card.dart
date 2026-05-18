class ShopCard {
  const ShopCard({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.geohash6,
    required this.isOpen,
    required this.updatedAt,
    this.distanceKm,
    this.rating,
  });

  factory ShopCard.fromMap(String id, Map<Object?, Object?> map) {
    return ShopCard(
      id: id,
      name: map['name']?.toString() ?? '',
      logoUrl: map['logoUrl']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      latitude: (map['lat'] as num?)?.toDouble() ?? 0,
      longitude: (map['lng'] as num?)?.toDouble() ?? 0,
      geohash6: map['geohash6']?.toString() ?? '',
      isOpen: map['isOpen'] as bool? ?? false,
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
      rating: (map['rating'] as num?)?.toDouble(),
    );
  }

  final String id;
  final String name;
  final String logoUrl;
  final String address;
  final double latitude;
  final double longitude;
  final String geohash6;
  final bool isOpen;
  final int updatedAt;
  final double? distanceKm;
  final double? rating;

  ShopCard copyWith({double? distanceKm}) {
    return ShopCard(
      id: id,
      name: name,
      logoUrl: logoUrl,
      address: address,
      latitude: latitude,
      longitude: longitude,
      geohash6: geohash6,
      isOpen: isOpen,
      updatedAt: updatedAt,
      distanceKm: distanceKm ?? this.distanceKm,
      rating: rating,
    );
  }
}
