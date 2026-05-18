import '../../../../shared/models/location_context.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';

abstract class DiscoverRepository {
  Stream<List<ProductCard>> watchNearbyProducts(LocationContext location);
  Stream<List<ShopCard>> watchNearbyShops(LocationContext location);
}

