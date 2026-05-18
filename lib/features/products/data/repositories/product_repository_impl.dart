import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/product_detail.dart';
import '../../../../shared/models/product_live.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/products_rtdb_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._dataSource);

  final ProductsRtdbDataSource _dataSource;

  @override
  Future<List<ProductCard>> getCategoryProducts(
    String categoryId, {
    int limit = 12,
  }) {
    return _dataSource.getCategoryProducts(categoryId, limit: limit);
  }

  @override
  Future<ProductDetail?> getProductDetail(String productId) {
    return _dataSource.getProductDetail(productId);
  }

  @override
  Stream<ProductLive?> watchProductLive(String productId) {
    return _dataSource.watchProductLive(productId);
  }
}

