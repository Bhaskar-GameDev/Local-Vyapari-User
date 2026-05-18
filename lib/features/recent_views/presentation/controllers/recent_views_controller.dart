import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../shared/models/product_card.dart';

final recentProductsProvider = FutureProvider.autoDispose<List<ProductCard>>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  return ref.watch(recentViewsRepositoryProvider).getRecentProducts(uid: user?.uid);
});

