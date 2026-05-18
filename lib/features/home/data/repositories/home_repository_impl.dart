import 'dart:async';

import '../../../../core/firebase/rtdb_helpers.dart';
import '../../../../shared/models/home_feed_bundle.dart';
import '../../../../shared/models/location_context.dart';
import '../../../recent_views/domain/repositories/recent_views_repository.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_rtdb_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  const HomeRepositoryImpl(
    this._dataSource,
    this._recentViewsRepository,
  );

  final HomeRtdbDataSource _dataSource;
  final RecentViewsRepository _recentViewsRepository;

  @override
  Stream<HomeFeedBundle> watchHomeFeed({
    required LocationContext location,
    String? uid,
  }) {
    final controller = StreamController<HomeFeedBundle>();
    Map<Object?, Object?> currentFeedNode = const <Object?, Object?>{};
    List<String> recommendationIds = const <String>[];

    Future<void> emit() async {
      final nearbyShopMap = currentFeedNode['nearbyShopIds'];
      final trendingProductMap = currentFeedNode['trendingProductIds'];
      final flashOfferMap = currentFeedNode['flashOfferIds'];

      final nearbyShopIds = childKeysByScore(
        nearbyShopMap is Map<Object?, Object?>
            ? nearbyShopMap
            : nearbyShopMap is Map
                ? nearbyShopMap.map((key, value) => MapEntry(key, value))
                : const <Object?, Object?>{},
      ).take(10).toList(growable: false);
      final trendingProductIds = childKeysByScore(
        trendingProductMap is Map<Object?, Object?>
            ? trendingProductMap
            : trendingProductMap is Map
                ? trendingProductMap.map((key, value) => MapEntry(key, value))
                : const <Object?, Object?>{},
      ).take(12).toList(growable: false);
      final flashOfferIds = childKeysByScore(
        flashOfferMap is Map<Object?, Object?>
            ? flashOfferMap
            : flashOfferMap is Map
                ? flashOfferMap.map((key, value) => MapEntry(key, value))
                : const <Object?, Object?>{},
      ).take(8).toList(growable: false);

      final nearbyShops = await _dataSource.fetchShops(nearbyShopIds);
      final trendingProducts = await _dataSource.fetchProducts(trendingProductIds);
      final flashOffers = await _dataSource.fetchOffers(flashOfferIds);
      final recommendedProducts = await _dataSource.fetchProducts(
        recommendationIds.take(10).toList(growable: false),
      );
      final recentlyViewedProducts = await _recentViewsRepository.getRecentProducts(
        uid: uid,
        limit: 10,
      );

      controller.add(
        HomeFeedBundle(
          geohash5: location.geohash5,
          nearbyShops: nearbyShops,
          trendingProducts: trendingProducts,
          flashOffers: flashOffers,
          recommendedProducts: recommendedProducts,
          recentlyViewedProducts: recentlyViewedProducts,
          updatedAt: (currentFeedNode['updatedAt'] as num?)?.toInt() ?? 0,
        ),
      );
    }

    final feedSubscription =
        _dataSource.watchHomeFeedNode(location.geohash5).listen((node) {
      currentFeedNode = node;
      emit();
    });

    StreamSubscription<List<String>>? recommendationSubscription;
    if (uid != null && uid.isNotEmpty) {
      recommendationSubscription = _dataSource.watchRecommendationIds(uid).listen((ids) {
        recommendationIds = ids;
        emit();
      });
    }

    controller.onCancel = () async {
      await feedSubscription.cancel();
      await recommendationSubscription?.cancel();
    };

    return controller.stream;
  }
}
