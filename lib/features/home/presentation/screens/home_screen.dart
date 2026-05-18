import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers.dart';
import '../../../../shared/widgets/lv_offer_banner.dart';
import '../../../../shared/widgets/lv_product_card.dart';
import '../../../../shared/widgets/lv_section_header.dart';
import '../../../../shared/widgets/lv_shop_card.dart';
import '../../../../shared/widgets/lv_shimmer_tile.dart';
import '../../../favorites/presentation/controllers/favorites_controller.dart';
import '../controllers/home_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeFeed = ref.watch(homeFeedProvider);
    final location = ref.watch(locationContextProvider);
    final favoriteProductIds = ref.watch(favoriteProductIdsProvider).valueOrNull ?? const <String>{};
    final favoriteShopIds = ref.watch(favoriteShopIdsProvider).valueOrNull ?? const <String>{};
    final backendReady = ref.watch(backendReadyProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(homeFeedProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              _HomeHero(
                geohash: location.valueOrNull?.geohash5 ?? 'Detecting location',
                backendReady: backendReady,
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: () => context.go('/search'),
                child: AbsorbPointer(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search nearby products, shops, and offers',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: Icon(
                        Icons.tune_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    Chip(label: Text('Groceries')),
                    SizedBox(width: 8),
                    Chip(label: Text('Fresh Fruits')),
                    SizedBox(width: 8),
                    Chip(label: Text('Flash Offers')),
                    SizedBox(width: 8),
                    Chip(label: Text('Daily Essentials')),
                    SizedBox(width: 8),
                    Chip(label: Text('Trending Nearby')),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              homeFeed.when(
                data: (feed) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (feed.flashOffers.isNotEmpty) ...[
                      const LvSectionHeader(title: 'Flash Offers'),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 190,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: feed.flashOffers.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final offer = feed.flashOffers[index];
                            return LvOfferBanner(
                              offer: offer,
                              onTap: () => context.push('/product/${offer.linkedProductId}'),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    if (feed.nearbyShops.isNotEmpty) ...[
                      LvSectionHeader(
                        title: 'Nearby Vendors',
                        actionLabel: 'See all',
                        onActionTap: () => context.go('/discover'),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 174,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: feed.nearbyShops.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final shop = feed.nearbyShops[index];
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
                      const SizedBox(height: 24),
                    ],
                    if (feed.trendingProducts.isNotEmpty) ...[
                      const LvSectionHeader(title: 'Trending Near You'),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 330,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: feed.trendingProducts.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final product = feed.trendingProducts[index];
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
                      ),
                      const SizedBox(height: 24),
                    ],
                    if (feed.recommendedProducts.isNotEmpty) ...[
                      const LvSectionHeader(title: 'Recommended For You'),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 330,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: feed.recommendedProducts.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final product = feed.recommendedProducts[index];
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
                      ),
                      const SizedBox(height: 24),
                    ],
                    if (feed.recentlyViewedProducts.isNotEmpty) ...[
                      const LvSectionHeader(title: 'Recently Viewed'),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 330,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: feed.recentlyViewedProducts.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 14),
                          itemBuilder: (context, index) {
                            final product = feed.recentlyViewedProducts[index];
                            return LvProductCard(
                              product: product,
                              isFavorite: favoriteProductIds.contains(product.id),
                              onTap: () => context.push('/product/${product.id}'),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                error: (_, __) => const _SectionErrorState(),
                loading: () => const _HomeLoadingState(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({
    required this.geohash,
    required this.backendReady,
  });

  final String geohash;
  final bool backendReady;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D6F5F), Color(0xFF2C9A7A)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            blurRadius: 24,
            offset: const Offset(0, 12),
            color: const Color(0xFF1D6F5F).withValues(alpha: 0.22),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Serving cell $geohash',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  backendReady ? 'Realtime on' : 'Offline shell',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Nearby discovery built for live inventory and fast local commerce.',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Trending products, flash offers, and favorite vendors update from shallow realtime feeds.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeLoadingState extends StatelessWidget {
  const _HomeLoadingState();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LvShimmerTile(height: 190),
        SizedBox(height: 18),
        LvShimmerTile(height: 170),
        SizedBox(height: 18),
        LvShimmerTile(height: 320),
      ],
    );
  }
}

class _SectionErrorState extends StatelessWidget {
  const _SectionErrorState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 36),
        child: Text(
          'Feed unavailable right now. Cached sections will appear when data is available.',
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
