class ProductLive {
  const ProductLive({
    required this.actualPrice,
    required this.offerPrice,
    required this.stockQuantity,
    required this.stockState,
    required this.visible,
    required this.updatedAt,
    this.offerId,
  });

  factory ProductLive.fromMap(Map<Object?, Object?> map) {
    return ProductLive(
      actualPrice: map['actualPrice'] as num? ?? 0,
      offerPrice: map['offerPrice'] as num? ?? 0,
      stockQuantity: (map['stockQuantity'] as num?)?.toInt() ?? 0,
      stockState: map['stockState']?.toString() ?? 'unknown',
      visible: map['visible'] as bool? ?? false,
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
      offerId: map['offerId']?.toString(),
    );
  }

  final num actualPrice;
  final num offerPrice;
  final int stockQuantity;
  final String stockState;
  final bool visible;
  final int updatedAt;
  final String? offerId;

  bool get isAvailable => visible && stockState == 'in_stock' && stockQuantity > 0;
}
