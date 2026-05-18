import '../../../../shared/models/product_card.dart';

abstract class RecentViewsRepository {
  Future<void> addProductView(ProductCard card, {String? uid});
  Future<List<ProductCard>> getRecentProducts({String? uid, int limit = 10});
}

