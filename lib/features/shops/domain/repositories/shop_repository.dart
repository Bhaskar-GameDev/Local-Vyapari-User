import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_detail.dart';

abstract class ShopRepository {
  Future<ShopDetail?> getShopDetail(String shopId);
  Future<List<ProductCard>> getShopProducts(String shopId, {int limit = 20});
}

