import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';

abstract class FavoritesRepository {
  Stream<Set<String>> watchProductFavoriteIds(String uid);
  Stream<Set<String>> watchShopFavoriteIds(String uid);
  Future<void> toggleProductFavorite({
    required String uid,
    required ProductCard product,
    required bool isFavorite,
  });
  Future<void> toggleShopFavorite({
    required String uid,
    required ShopCard shop,
    required bool isFavorite,
  });
  Future<List<ProductCard>> getFavoriteProducts(String uid);
  Future<List<ShopCard>> getFavoriteShops(String uid);
}

