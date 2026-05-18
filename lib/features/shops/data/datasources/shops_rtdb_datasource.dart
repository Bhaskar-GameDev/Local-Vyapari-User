import '../../../../core/firebase/catalog_rtdb_client.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_detail.dart';

class ShopsRtdbDataSource {
  const ShopsRtdbDataSource(this._client);

  final CatalogRtdbClient _client;

  Future<ShopDetail?> getShopDetail(String shopId) => _client.fetchShopDetail(shopId);

  Future<List<ProductCard>> getShopProducts(String shopId, {int limit = 20}) {
    return _client.fetchShopProducts(shopId, limit: limit);
  }
}

