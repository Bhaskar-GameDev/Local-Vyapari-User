import '../../../../core/firebase/catalog_rtdb_client.dart';
import '../../../../shared/models/offer_card.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';

class HomeRtdbDataSource {
  const HomeRtdbDataSource(this._client);

  final CatalogRtdbClient _client;

  Stream<Map<Object?, Object?>> watchHomeFeedNode(String geohash5) {
    return _client.watchMap('homeFeeds/$geohash5');
  }

  Stream<List<String>> watchRecommendationIds(String uid) {
    return _client.watchRankedIds('userRecommendations/$uid/home', limit: 12);
  }

  Future<List<ProductCard>> fetchProducts(List<String> ids) {
    return _client.fetchProductCards(ids);
  }

  Future<List<ShopCard>> fetchShops(List<String> ids) {
    return _client.fetchShopCards(ids);
  }

  Future<List<OfferCard>> fetchOffers(List<String> ids) {
    return _client.fetchOfferCards(ids);
  }
}

