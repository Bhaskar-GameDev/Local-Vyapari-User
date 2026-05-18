import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_detail.dart';
import '../../domain/repositories/shop_repository.dart';
import '../datasources/shops_rtdb_datasource.dart';

class ShopRepositoryImpl implements ShopRepository {
  const ShopRepositoryImpl(this._dataSource);

  final ShopsRtdbDataSource _dataSource;

  @override
  Future<ShopDetail?> getShopDetail(String shopId) => _dataSource.getShopDetail(shopId);

  @override
  Future<List<ProductCard>> getShopProducts(String shopId, {int limit = 20}) {
    return _dataSource.getShopProducts(shopId, limit: limit);
  }
}

