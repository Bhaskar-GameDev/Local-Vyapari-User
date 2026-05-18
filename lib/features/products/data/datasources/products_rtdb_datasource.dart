import '../../../../core/firebase/catalog_rtdb_client.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/product_detail.dart';
import '../../../../shared/models/product_live.dart';

class ProductsRtdbDataSource {
  const ProductsRtdbDataSource(this._client);

  final CatalogRtdbClient _client;

  Future<ProductDetail?> getProductDetail(String productId) {
    return _client.fetchProductDetail(productId);
  }

  Stream<ProductLive?> watchProductLive(String productId) {
    return _client.watchProductLive(productId);
  }

  Future<List<ProductCard>> getCategoryProducts(String categoryId, {int limit = 12}) {
    return _client.fetchCategoryProducts(categoryId, limit: limit);
  }
}

