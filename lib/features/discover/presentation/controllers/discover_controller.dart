import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';

final nearbyProductsProvider = StreamProvider.autoDispose<List<ProductCard>>((ref) async* {
  final location = await ref.watch(locationContextProvider.future);
  if (location == null) {
    yield const <ProductCard>[];
    return;
  }

  yield* ref.watch(discoverRepositoryProvider).watchNearbyProducts(location);
});

final nearbyShopsProvider = StreamProvider.autoDispose<List<ShopCard>>((ref) async* {
  final location = await ref.watch(locationContextProvider.future);
  if (location == null) {
    yield const <ShopCard>[];
    return;
  }

  yield* ref.watch(discoverRepositoryProvider).watchNearbyShops(location);
});

