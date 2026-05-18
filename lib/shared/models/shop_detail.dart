class ShopDetail {
  const ShopDetail({
    required this.id,
    required this.name,
    required this.address,
    required this.logoUrl,
    required this.bannerUrl,
    required this.latitude,
    required this.longitude,
    required this.isOpen,
    required this.contactPhone,
    required this.whatsappPhone,
    required this.updatedAt,
  });

  factory ShopDetail.fromMap(String id, Map<Object?, Object?> map) {
    return ShopDetail(
      id: id,
      name: map['name']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      logoUrl: map['logoUrl']?.toString() ?? '',
      bannerUrl: map['bannerUrl']?.toString() ?? '',
      latitude: (map['lat'] as num?)?.toDouble() ?? 0,
      longitude: (map['lng'] as num?)?.toDouble() ?? 0,
      isOpen: map['isOpen'] as bool? ?? false,
      contactPhone: map['contactPhone']?.toString() ?? '',
      whatsappPhone: map['whatsappPhone']?.toString() ?? '',
      updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
    );
  }

  final String id;
  final String name;
  final String address;
  final String logoUrl;
  final String bannerUrl;
  final double latitude;
  final double longitude;
  final bool isOpen;
  final String contactPhone;
  final String whatsappPhone;
  final int updatedAt;
}
