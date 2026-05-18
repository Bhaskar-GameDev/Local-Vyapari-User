import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/image/cloudinary_image.dart';
import '../../../../shared/widgets/lv_product_card.dart';
import '../../../../shared/widgets/lv_realtime_badge.dart';
import '../controllers/shop_controller.dart';

class ShopDetailScreen extends ConsumerWidget {
  const ShopDetailScreen({
    required this.shopId,
    super.key,
  });

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(shopDetailProvider(shopId));
    final products = ref.watch(shopProductsProvider(shopId));

    return Scaffold(
      body: detail.when(
        data: (shop) {
          if (shop == null) {
            return const Center(child: Text('Shop not found.'));
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 260,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(shop.name),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (shop.bannerUrl.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: CloudinaryImage.build(
                            shop.bannerUrl,
                            CloudinaryImagePreset.offerBanner,
                          ),
                          fit: BoxFit.cover,
                        )
                      else
                        const ColoredBox(color: Color(0xFF1D6F5F)),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.55),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop.address,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 12),
                      LvRealtimeBadge(
                        label: shop.isOpen ? 'Open now' : 'Closed',
                        color: shop.isOpen ? const Color(0xFF1D9A6C) : Colors.redAccent,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Available Products',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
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
                              onTap: () => context.push('/product/${product.id}'),
                            );
                          },
                        ),
                        error: (_, __) => const Text('Unable to load shop products.'),
                        loading: () => const Center(child: CircularProgressIndicator()),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        error: (_, __) => const Center(child: Text('Unable to load shop details.')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
