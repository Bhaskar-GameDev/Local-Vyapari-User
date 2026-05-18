import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_detail.dart';

final shopDetailProvider =
    FutureProvider.autoDispose.family<ShopDetail?, String>((ref, shopId) {
  return ref.watch(shopRepositoryProvider).getShopDetail(shopId);
});

final shopProductsProvider =
    FutureProvider.autoDispose.family<List<ProductCard>, String>((ref, shopId) {
  return ref.watch(shopRepositoryProvider).getShopProducts(shopId);
});

