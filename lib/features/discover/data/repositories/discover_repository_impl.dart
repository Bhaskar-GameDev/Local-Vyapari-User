import 'dart:async';

import '../../../../app/env/app_env.dart';
import '../../../../core/utils/haversine.dart';
import '../../../../shared/models/location_context.dart';
import '../../../../shared/models/product_card.dart';
import '../../../../shared/models/shop_card.dart';
import '../../domain/repositories/discover_repository.dart';
import '../datasources/discover_rtdb_datasource.dart';

class DiscoverRepositoryImpl implements DiscoverRepository {
  const DiscoverRepositoryImpl(this._dataSource);

  final DiscoverRtdbDataSource _dataSource;

  @override
  Stream<List<ProductCard>> watchNearbyProducts(LocationContext location) {
    final controller = StreamController<List<ProductCard>>();
    final subscription =
        _dataSource.watchNearbyProductIds(location.nearbyGeohash6).listen((ids) async {
      final products = await _dataSource.fetchProducts(ids);
      final filtered = products
          .map(
            (product) => product.copyWith(
              distanceKm: product.shopLatitude != null && product.shopLongitude != null
                  ? haversineDistanceKm(
                      startLat: location.latitude,
                      startLng: location.longitude,
                      endLat: product.shopLatitude!,
                      endLng: product.shopLongitude!,
                    )
                  : null,
            ),
          )
          .where(
            (product) =>
                (product.distanceKm ?? AppEnv.defaultDiscoveryRadiusKm + 1) <=
                AppEnv.defaultDiscoveryRadiusKm,
          )
          .toList(growable: false);

      controller.add(filtered);
    });

    controller.onCancel = subscription.cancel;
    return controller.stream;
  }

  @override
  Stream<List<ShopCard>> watchNearbyShops(LocationContext location) {
    final controller = StreamController<List<ShopCard>>();
    final subscription =
        _dataSource.watchNearbyShopIds(location.nearbyGeohash6).listen((ids) async {
      final shops = await _dataSource.fetchShops(ids);
      final filtered = shops
          .map(
            (shop) => shop.copyWith(
              distanceKm: haversineDistanceKm(
                startLat: location.latitude,
                startLng: location.longitude,
                endLat: shop.latitude,
                endLng: shop.longitude,
              ),
            ),
          )
          .where(
            (shop) =>
                (shop.distanceKm ?? AppEnv.defaultDiscoveryRadiusKm + 1) <=
                AppEnv.defaultDiscoveryRadiusKm,
          )
          .toList(growable: false)
        ..sort((left, right) {
          final leftDistance = left.distanceKm ?? 999;
          final rightDistance = right.distanceKm ?? 999;
          return leftDistance.compareTo(rightDistance);
        });

      controller.add(filtered);
    });

    controller.onCancel = subscription.cancel;
    return controller.stream;
  }
}
