import '../../../../core/constants/database_paths.dart';
import '../../../../core/firebase/catalog_rtdb_client.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';

class DiscoverRtdbDataSource {
  const DiscoverRtdbDataSource(this._client);

  final CatalogRtdbClient _client;

  Stream<List<String>> watchNearbyProductIds(List<String> geohash6Cells) {
    return _client.watchIdsFromCells(
      DatabasePaths.geoProducts,
      geohash6Cells,
      limit: 50,
    );
  }

  Stream<List<String>> watchNearbyShopIds(List<String> geohash6Cells) {
    return _client.watchIdsFromCells(
      DatabasePaths.geoShops,
      geohash6Cells,
      limit: 30,
    );
  }

  Future<List<ProductCard>> fetchProducts(List<String> ids) {
    return _client.fetchProductCards(ids);
  }

  Future<List<ShopCard>> fetchShops(List<String> ids) {
    return _client.fetchShopCards(ids);
  }
}

