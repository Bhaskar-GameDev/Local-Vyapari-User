import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers.dart';
import '../../../../shared/widgets/lv_product_card.dart';
import '../../../../shared/widgets/lv_section_header.dart';
import '../../../../shared/widgets/lv_shop_card.dart';
import '../../../favorites/presentation/controllers/favorites_controller.dart';
import '../controllers/discover_controller.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shops = ref.watch(nearbyShopsProvider);
    final products = ref.watch(nearbyProductsProvider);
    final favoriteProductIds = ref.watch(favoriteProductIdsProvider).valueOrNull ?? const <String>{};
    final favoriteShopIds = ref.watch(favoriteShopIdsProvider).valueOrNull ?? const <String>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Discover Nearby')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const LvSectionHeader(title: 'Closest Vendors'),
          const SizedBox(height: 14),
          shops.when(
            data: (items) => SizedBox(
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
                      final user = ref.read(authRepositoryProvider).currentUser;
                      if (user == null) {
                        return;
                      }
                      ref.read(favoritesRepositoryProvider).toggleShopFavorite(
                            uid: user.uid,
                            shop: shop,
                            isFavorite: !favoriteShopIds.contains(shop.id),
                          );
                    },
                  );
                },
              ),
            ),
            error: (_, __) => const Text('Unable to load nearby shops.'),
            loading: () => const LinearProgressIndicator(),
          ),
          const SizedBox(height: 26),
          const LvSectionHeader(title: 'Nearby Products'),
          const SizedBox(height: 14),
          products.when(
            data: (items) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.66,
              ),
              itemBuilder: (context, index) {
                final product = items[index];
                return LvProductCard(
                  product: product,
                  isFavorite: favoriteProductIds.contains(product.id),
                  onTap: () => context.push('/product/${product.id}'),
                  onFavoriteTap: () {
                    final user = ref.read(authRepositoryProvider).currentUser;
                    if (user == null) {
                      return;
                    }
                    ref.read(favoritesRepositoryProvider).toggleProductFavorite(
                          uid: user.uid,
                          product: product,
                          isFavorite: !favoriteProductIds.contains(product.id),
                        );
                  },
                );
              },
            ),
            error: (_, __) => const Text('Unable to load nearby products.'),
            loading: () => const LinearProgressIndicator(),
          ),
        ],
      ),
    );
  }
}

