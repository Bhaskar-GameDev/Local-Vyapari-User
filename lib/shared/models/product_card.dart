class ProductCard {
  const ProductCard({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.name,
    required this.categoryId,
    required this.thumbUrl,
    required this.actualPrice,
    required this.offerPrice,
    required this.stockState,
    required this.geohash6,
    required this.updatedAt,
    this.shopLatitude,
    this.shopLongitude,
    this.badge,
    this.distanceKm,
  });

  factory ProductCard.fromMap(String id, Map<Object?, Object?> map) {
    return ProductCard(
      id: id,
      shopId: map['shopId']?.toString() ?? '',
      shopName: map['shopName']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      categoryId: map['categoryId']?.toString() ?? '',
      thumbUrl: map['thumbUrl']?.toString() ?? '',
      actualPrice: map['actualPrice'] as num? ?? 0,
      offerPrice: map['offerPrice'] as num? ?? 0,
      stockState: map['stockState']?.toString() ?? 'unknown',
      geohash6: map['geohash6']?.toString() ?? '',
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
      shopLatitude: (map['shopLat'] as num?)?.toDouble(),
      shopLongitude: (map['shopLng'] as num?)?.toDouble(),
      badge: map['badge']?.toString(),
    );
  }

  final String id;
  final String shopId;
  final String shopName;
  final String name;
  final String categoryId;
  final String thumbUrl;
  final num actualPrice;
  final num offerPrice;
  final String stockState;
  final String geohash6;
  final int updatedAt;
  final double? shopLatitude;
  final double? shopLongitude;
  final String? badge;
  final double? distanceKm;

  bool get hasOffer => offerPrice > 0 && offerPrice < actualPrice;
  bool get isInStock => stockState == 'in_stock';

  ProductCard copyWith({
    String? badge,
    double? distanceKm,
    num? actualPrice,
    num? offerPrice,
    String? stockState,
  }) {
    return ProductCard(
      id: id,
      shopId: shopId,
      shopName: shopName,
      name: name,
      categoryId: categoryId,
      thumbUrl: thumbUrl,
      actualPrice: actualPrice ?? this.actualPrice,
      offerPrice: offerPrice ?? this.offerPrice,
      stockState: stockState ?? this.stockState,
      geohash6: geohash6,
      updatedAt: updatedAt,
      shopLatitude: shopLatitude,
      shopLongitude: shopLongitude,
      badge: badge ?? this.badge,
      distanceKm: distanceKm ?? this.distanceKm,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'shopId': shopId,
      'shopName': shopName,
      'name': name,
      'categoryId': categoryId,
      'thumbUrl': thumbUrl,
      'actualPrice': actualPrice,
      'offerPrice': offerPrice,
      'stockState': stockState,
      'geohash6': geohash6,
      'updatedAt': updatedAt,
      'shopLat': shopLatitude,
      'shopLng': shopLongitude,
      'badge': badge,
      'distanceKm': distanceKm,
    };
  }
}
