import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../shared/widgets/lv_product_card.dart';
import '../../../../shared/widgets/lv_section_header.dart';
import '../../../../shared/widgets/lv_shop_card.dart';
import '../controllers/favorites_controller.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final products = ref.watch(favoriteProductsProvider);
    final shops = ref.watch(favoriteShopsProvider);
    final favoriteProductIds = ref.watch(favoriteProductIdsProvider).valueOrNull ?? const <String>{};
    final favoriteShopIds = ref.watch(favoriteShopIdsProvider).valueOrNull ?? const <String>{};

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Text(
              'Sign in to sync favorite products and shops across devices.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const LvSectionHeader(title: 'Favorite Products'),
          const SizedBox(height: 14),
          products.when(
            data: (items) => items.isEmpty
                ? const Text('No favorite products yet.')
                : SizedBox(
                    height: 330,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final product = items[index];
                        return LvProductCard(
                          product: product,
                          isFavorite: favoriteProductIds.contains(product.id),
                          onTap: () => context.push('/product/${product.id}'),
                          onFavoriteTap: () {
                            ref.read(favoritesRepositoryProvider).toggleProductFavorite(
                                  uid: user.uid,
                                  product: product,
                                  isFavorite: false,
                                );
                          },
                        );
                      },
                    ),
                  ),
            error: (_, __) => const Text('Unable to load favorite products.'),
            loading: () => const LinearProgressIndicator(),
          ),
          const SizedBox(height: 26),
          const LvSectionHeader(title: 'Favorite Shops'),
          const SizedBox(height: 14),
          shops.when(
            data: (items) => items.isEmpty
                ? const Text('No favorite shops yet.')
                : SizedBox(
                    height: 174,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final shop = items[index];
                        return LvShopCard(
                          shop: shop,
                          isFavorite: favoriteShopIds.contains(shop.id),
                          onTap: () => context.push('/shop/${shop.id}'),
                          onFavoriteTap: () {
                            ref.read(favoritesRepositoryProvider).toggleShopFavorite(
                                  uid: user.uid,
                                  shop: shop,
                                  isFavorite: false,
                                );
                          },
                        );
                      },
                    ),
                  ),
            error: (_, __) => const Text('Unable to load favorite shops.'),
            loading: () => const LinearProgressIndicator(),
          ),
        ],
      ),
    );
  }
}

