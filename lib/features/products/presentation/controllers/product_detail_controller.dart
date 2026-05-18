import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/product_detail.dart';
import '../../../../shared/models/product_live.dart';

final productDetailProvider =
    FutureProvider.autoDispose.family<ProductDetail?, String>((ref, productId) {
  return ref.watch(productRepositoryProvider).getProductDetail(productId);
});

final productLiveProvider =
    StreamProvider.autoDispose.family<ProductLive?, String>((ref, productId) {
  return ref.watch(productRepositoryProvider).watchProductLive(productId);
});

final categoryProductsProvider =
    FutureProvider.autoDispose.family<List<ProductCard>, String>((ref, categoryId) {
  return ref.watch(productRepositoryProvider).getCategoryProducts(categoryId);
});

