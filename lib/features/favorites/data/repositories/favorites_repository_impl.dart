import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_rtdb_datasource.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl(this._dataSource);

  final FavoritesRtdbDataSource _dataSource;

  @override
  Future<List<ProductCard>> getFavoriteProducts(String uid) {
    return _dataSource.getFavoriteProducts(uid);
  }

  @override
  Future<List<ShopCard>> getFavoriteShops(String uid) {
    return _dataSource.getFavoriteShops(uid);
  }

  @override
  Future<void> toggleProductFavorite({
    required String uid,
    required ProductCard product,
    required bool isFavorite,
  }) {
    return _dataSource.toggleProductFavorite(
      uid: uid,
      product: product,
      isFavorite: isFavorite,
    );
  }

  @override
  Future<void> toggleShopFavorite({
    required String uid,
    required ShopCard shop,
    required bool isFavorite,
  }) {
    return _dataSource.toggleShopFavorite(
      uid: uid,
      shop: shop,
      isFavorite: isFavorite,
    );
  }

  @override
  Stream<Set<String>> watchProductFavoriteIds(String uid) {
    return _dataSource.watchProductFavoriteIds(uid);
  }

  @override
  Stream<Set<String>> watchShopFavoriteIds(String uid) {
    return _dataSource.watchShopFavoriteIds(uid);
  }
}

