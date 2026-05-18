import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';

final favoriteProductIdsProvider = StreamProvider.autoDispose<Set<String>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) {
    return Stream.value(const <String>{});
  }
  return ref.watch(favoritesRepositoryProvider).watchProductFavoriteIds(user.uid);
});

final favoriteShopIdsProvider = StreamProvider.autoDispose<Set<String>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) {
    return Stream.value(const <String>{});
  }
  return ref.watch(favoritesRepositoryProvider).watchShopFavoriteIds(user.uid);
});

final favoriteProductsProvider = FutureProvider.autoDispose<List<ProductCard>>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) {
    return const <ProductCard>[];
  }

  return ref.watch(favoritesRepositoryProvider).getFavoriteProducts(user.uid);
});

final favoriteShopsProvider = FutureProvider.autoDispose<List<ShopCard>>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) {
    return const <ShopCard>[];
  }

  return ref.watch(favoritesRepositoryProvider).getFavoriteShops(user.uid);
});

