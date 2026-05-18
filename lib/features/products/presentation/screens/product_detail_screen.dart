import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/providers.dart';
import '../../../../core/image/cloudinary_image.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/widgets/lv_product_card.dart';
import '../../../../shared/widgets/lv_realtime_badge.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../favorites/presentation/controllers/favorites_controller.dart';
import '../../../shops/presentation/controllers/shop_controller.dart';
import '../controllers/product_detail_controller.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    required this.productId,
    super.key,
  });

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  bool _trackedView = false;

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(productDetailProvider(widget.productId));
    final live = ref.watch(productLiveProvider(widget.productId)).valueOrNull;
    final favoriteIds = ref.watch(favoriteProductIdsProvider).valueOrNull ?? const <String>{};
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs ', decimalDigits: 0);

    return Scaffold(
      body: detail.when(
        data: (product) {
          if (product == null) {
            return const Center(child: Text('Product not found.'));
          }

          if (!_trackedView) {
            _trackedView = true;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              final authUser = ref.read(authStateProvider).valueOrNull;
              final productCard = ProductCard(
                id: product.id,
                shopId: product.shopId,
                shopName: '',
                name: product.name,
                categoryId: product.categoryId,
                thumbUrl: product.imageUrls.isNotEmpty ? product.imageUrls.first : '',
                actualPrice: product.actualPrice,
                offerPrice: product.offerPrice,
                stockState: product.stockState,
                geohash6: '',
                updatedAt: product.updatedAt,
              );
              await ref.read(recentViewsRepositoryProvider).addProductView(
                    productCard,
                    uid: authUser?.uid,
                  );
              await ref.read(analyticsServiceProvider).logProductView(
                    productId: product.id,
                    shopId: product.shopId,
                  );
            });
          }

          final activePrice = live?.offerPrice ?? product.offerPrice;
          final comparePrice = live?.actualPrice ?? product.actualPrice;
          final stockState = live?.stockState ?? product.stockState;
          final stockLabel = stockState == 'in_stock' ? 'In stock' : 'Out of stock';

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 360,
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(
                      child: IconButton.filledTonal(
                        onPressed: () {
                          final authUser = ref.read(authRepositoryProvider).currentUser;
                          if (authUser == null) {
                            return;
                          }
                          ref.read(favoritesRepositoryProvider).toggleProductFavorite(
                                uid: authUser.uid,
                                product: ProductCard(
                                  id: product.id,
                                  shopId: product.shopId,
                                  shopName: '',
                                  name: product.name,
                                  categoryId: product.categoryId,
                                  thumbUrl: product.imageUrls.isNotEmpty ? product.imageUrls.first : '',
                                  actualPrice: product.actualPrice,
                                  offerPrice: product.offerPrice,
                                  stockState: product.stockState,
                                  geohash6: '',
                                  updatedAt: product.updatedAt,
                                ),
                                isFavorite: !favoriteIds.contains(product.id),
                              );
                        },
                        icon: Icon(
                          favoriteIds.contains(product.id)
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                        ),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: product.imageUrls.isEmpty
                      ? const ColoredBox(color: Color(0xFFF0EEE8))
                      : PageView(
                          children: product.imageUrls.map((imageUrl) {
                            return CachedNetworkImage(
                              imageUrl: CloudinaryImage.build(
                                imageUrl,
                                CloudinaryImagePreset.productHero,
                              ),
                              fit: BoxFit.cover,
                            );
                          }).toList(growable: false),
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
                        product.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            formatter.format(activePrice > 0 ? activePrice : comparePrice),
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(width: 10),
                          if (activePrice > 0 && activePrice < comparePrice)
                            Text(
                              formatter.format(comparePrice),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    color: Theme.of(context).colorScheme.secondary,
                                  ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      LvRealtimeBadge(
                        label: stockLabel,
                        color: stockState == 'in_stock' ? const Color(0xFF1D9A6C) : Colors.redAccent,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        product.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 24),
                      _ActionStrip(shopId: product.shopId),
                      const SizedBox(height: 26),
                      const Text(
                        'More from this category',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 14),
                      Consumer(
                        builder: (context, ref, _) {
                          final related = ref.watch(categoryProductsProvider(product.categoryId));
                          return related.when(
                            data: (items) => SizedBox(
                              height: 330,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: items.where((item) => item.id != product.id).length,
                                separatorBuilder: (_, __) => const SizedBox(width: 14),
                                itemBuilder: (context, index) {
                                  final filtered = items.where((item) => item.id != product.id).toList();
                                  final relatedProduct = filtered[index];
                                  return LvProductCard(
                                    product: relatedProduct,
                                    onTap: () => context.push('/product/${relatedProduct.id}'),
                                  );
                                },
                              ),
                            ),
                            error: (_, __) => const SizedBox.shrink(),
                            loading: () => const SizedBox(
                              height: 80,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        error: (_, __) => const Center(child: Text('Unable to load product details.')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _ActionStrip extends ConsumerWidget {
  const _ActionStrip({
    required this.shopId,
  });

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopDetailProvider(shopId)).valueOrNull;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        FilledButton.icon(
          onPressed: () => context.push('/shop/$shopId'),
          icon: const Icon(Icons.storefront_rounded),
          label: const Text('View Shop'),
        ),
        OutlinedButton.icon(
          onPressed: shop == null ? null : () {},
          icon: const Icon(Icons.call_rounded),
          label: const Text('Call'),
        ),
        OutlinedButton.icon(
          onPressed: shop == null ? null : () {},
          icon: const Icon(Icons.chat_rounded),
          label: const Text('WhatsApp'),
        ),
      ],
    );
  }
}
