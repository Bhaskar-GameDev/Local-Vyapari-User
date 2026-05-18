class ProductDetail {
  const ProductDetail({
    required this.id,
    required this.shopId,
    required this.name,
    required this.description,
    required this.actualPrice,
    required this.offerPrice,
    required this.stockQuantity,
    required this.stockState,
    required this.categoryId,
    required this.imageUrls,
    required this.visible,
    required this.updatedAt,
  });

  factory ProductDetail.fromMap(String id, Map<Object?, Object?> map) {
    return ProductDetail(
      id: id,
      shopId: map['shopId']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      actualPrice: map['actualPrice'] as num? ?? 0,
      offerPrice: map['offerPrice'] as num? ?? 0,
      stockQuantity: (map['stockQuantity'] as num?)?.toInt() ?? 0,
      stockState: map['stockState']?.toString() ?? 'unknown',
      categoryId: map['categoryId']?.toString() ?? '',
      imageUrls: _parseImageUrls(map['imageUrls']),
      visible: map['visible'] as bool? ?? false,
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String shopId;
  final String name;
  final String description;
  final num actualPrice;
  final num offerPrice;
  final int stockQuantity;
  final String stockState;
  final String categoryId;
  final List<String> imageUrls;
  final bool visible;
  final int updatedAt;

  static List<String> _parseImageUrls(Object? raw) {
    if (raw is List) {
      return raw.map((value) => value.toString()).toList(growable: false);
    }

    if (raw is Map<Object?, Object?>) {
      return raw.values.map((value) => value.toString()).toList(growable: false);
    }

    return const <String>[];
  }
}
