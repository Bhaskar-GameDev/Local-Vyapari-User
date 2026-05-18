import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/product_detail.dart';
import '../../../../shared/models/product_live.dart';

abstract class ProductRepository {
  Future<ProductDetail?> getProductDetail(String productId);
  Stream<ProductLive?> watchProductLive(String productId);
  Future<List<ProductCard>> getCategoryProducts(
    String categoryId, {
    int limit = 12,
  });
}

