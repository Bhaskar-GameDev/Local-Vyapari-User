import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/lv_product_card.dart';
import '../controllers/recent_views_controller.dart';

class RecentViewsScreen extends ConsumerWidget {
  const RecentViewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Recently Viewed')),
      body: recent.when(
        data: (items) => GridView.builder(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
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
        error: (_, __) => const Center(child: Text('Unable to load recent views.')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

