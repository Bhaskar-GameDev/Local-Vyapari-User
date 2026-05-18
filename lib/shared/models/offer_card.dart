class OfferCard {
  const OfferCard({
    required this.id,
    required this.shopId,
    required this.linkedProductId,
    required this.title,
    required this.bannerUrl,
    required this.discountValue,
    required this.endAt,
    required this.active,
    required this.updatedAt,
  });

  factory OfferCard.fromMap(String id, Map<Object?, Object?> map) {
    return OfferCard(
      id: id,
      shopId: map['shopId']?.toString() ?? '',
      linkedProductId: map['linkedProductId']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      bannerUrl: map['bannerUrl']?.toString() ?? '',
      discountValue: map['discountValue'] as num? ?? 0,
      endAt: (map['endAt'] as num?)?.toInt() ?? 0,
      active: map['active'] as bool? ?? false,
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String shopId;
  final String linkedProductId;
  final String title;
  final String bannerUrl;
  final num discountValue;
  final int endAt;
  final bool active;
  final int updatedAt;
}
