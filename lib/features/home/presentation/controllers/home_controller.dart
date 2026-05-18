import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../shared/models/home_feed_bundle.dart';
import '../../../../shared/models/offer_card.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';

final homeFeedProvider = StreamProvider.autoDispose<HomeFeedBundle>((ref) async* {
  final location = await ref.watch(locationContextProvider.future);
  final user = ref.watch(authStateProvider).valueOrNull;

  if (location == null) {
    yield const HomeFeedBundle(
      geohash5: '',
      nearbyShops: <ShopCard>[],
      trendingProducts: <ProductCard>[],
      flashOffers: <OfferCard>[],
      recommendedProducts: <ProductCard>[],
      recentlyViewedProducts: <ProductCard>[],
      updatedAt: 0,
    );
    return;
  }

  yield* ref.watch(homeRepositoryProvider).watchHomeFeed(
        location: location,
        uid: user?.uid,
      );
});
