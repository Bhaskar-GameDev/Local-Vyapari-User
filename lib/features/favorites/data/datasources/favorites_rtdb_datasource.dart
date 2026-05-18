import '../../../../core/firebase/catalog_rtdb_client.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';

class FavoritesRtdbDataSource {
  const FavoritesRtdbDataSource(this._client);

  final CatalogRtdbClient _client;

  Stream<Set<String>> watchProductFavoriteIds(String uid) {
    return _client.watchFavoriteIds(uid: uid, targetType: 'products');
  }

  Stream<Set<String>> watchShopFavoriteIds(String uid) {
    return _client.watchFavoriteIds(uid: uid, targetType: 'shops');
  }

  Future<List<ProductCard>> getFavoriteProducts(String uid) async {
    final ids = await _client.fetchFavoriteIds(uid: uid, targetType: 'products');
    return _client.fetchProductCards(ids);
  }

  Future<List<ShopCard>> getFavoriteShops(String uid) async {
    final ids = await _client.fetchFavoriteIds(uid: uid, targetType: 'shops');
    return _client.fetchShopCards(ids);
  }

  Future<void> toggleProductFavorite({
    required String uid,
    required ProductCard product,
    required bool isFavorite,
  }) {
    return _client.setFavorite(
      uid: uid,
      targetType: 'products',
      targetId: product.id,
      isFavorite: isFavorite,
      payload: {
        'shopId': product.shopId,
        'addedAt': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  Future<void> toggleShopFavorite({
    required String uid,
    required ShopCard shop,
    required bool isFavorite,
  }) {
    return _client.setFavorite(
      uid: uid,
      targetType: 'shops',
      targetId: shop.id,
      isFavorite: isFavorite,
      payload: {
        'addedAt': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }
}

