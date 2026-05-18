import 'offer_card.dart';
import 'product_card.dart';
import 'shop_card.dart';

class HomeFeedBundle {
  const HomeFeedBundle({
    required this.geohash5,
    required this.nearbyShops,
    required this.trendingProducts,
    required this.flashOffers,
    required this.recommendedProducts,
    required this.recentlyViewedProducts,
    required this.updatedAt,
  });

  final String geohash5;
  final List<ShopCard> nearbyShops;
  final List<ProductCard> trendingProducts;
  final List<OfferCard> flashOffers;
  final List<ProductCard> recommendedProducts;
  final List<ProductCard> recentlyViewedProducts;
  final int updatedAt;
}

