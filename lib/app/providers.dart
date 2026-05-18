import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/analytics/analytics_service.dart';
import '../core/cache/local_cache_store.dart';
import '../core/connectivity/connectivity_service.dart';
import '../core/firebase/catalog_rtdb_client.dart';
import '../core/location/location_service.dart';
import '../features/auth/data/datasources/auth_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/discover/data/datasources/discover_rtdb_datasource.dart';
import '../features/discover/data/repositories/discover_repository_impl.dart';
import '../features/discover/domain/repositories/discover_repository.dart';
import '../features/favorites/data/datasources/favorites_rtdb_datasource.dart';
import '../features/favorites/data/repositories/favorites_repository_impl.dart';
import '../features/favorites/domain/repositories/favorites_repository.dart';
import '../features/home/data/datasources/home_rtdb_datasource.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/domain/repositories/home_repository.dart';
import '../features/notifications/data/datasources/notifications_datasource.dart';
import '../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../features/notifications/domain/repositories/notifications_repository.dart';
import '../features/products/data/datasources/products_rtdb_datasource.dart';
import '../features/products/data/repositories/product_repository_impl.dart';
import '../features/products/domain/repositories/product_repository.dart';
import '../features/recent_views/data/datasources/recent_views_local_datasource.dart';
import '../features/recent_views/data/repositories/recent_views_repository_impl.dart';
import '../features/recent_views/domain/repositories/recent_views_repository.dart';
import '../features/search/data/datasources/search_datasource.dart';
import '../features/search/data/repositories/search_repository_impl.dart';
import '../features/search/domain/repositories/search_repository.dart';
import '../features/shops/data/datasources/shops_rtdb_datasource.dart';
import '../features/shops/data/repositories/shop_repository_impl.dart';
import '../features/shops/domain/repositories/shop_repository.dart';
import '../shared/models/location_context.dart';
import 'bootstrap.dart';

final bootstrapStateProvider = Provider<AppBootstrapState>(
  (ref) => throw UnimplementedError('Override bootstrapStateProvider in main.dart'),
);

final localCacheStoreProvider = Provider<LocalCacheStore>((ref) {
  final bootstrap = ref.watch(bootstrapStateProvider);
  return SharedPreferencesCacheStore(bootstrap.preferences);
});

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService(ref.watch(bootstrapStateProvider).analytics);
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService(Connectivity());
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return const LocationService();
});

final catalogRtdbClientProvider = Provider<CatalogRtdbClient>((ref) {
  return CatalogRtdbClient(ref.watch(bootstrapStateProvider).database);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    FirebaseAuthDataSource(ref.watch(bootstrapStateProvider).auth),
  );
});

final recentViewsRepositoryProvider = Provider<RecentViewsRepository>((ref) {
  return RecentViewsRepositoryImpl(
    RecentViewsLocalDataSource(ref.watch(localCacheStoreProvider)),
    ref.watch(catalogRtdbClientProvider),
  );
});

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(
    HomeRtdbDataSource(ref.watch(catalogRtdbClientProvider)),
    ref.watch(recentViewsRepositoryProvider),
  );
});

final discoverRepositoryProvider = Provider<DiscoverRepository>((ref) {
  return DiscoverRepositoryImpl(
    DiscoverRtdbDataSource(ref.watch(catalogRtdbClientProvider)),
  );
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepositoryImpl(
    SearchDataSource(
      ref.watch(catalogRtdbClientProvider),
      ref.watch(localCacheStoreProvider),
    ),
  );
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(
    ProductsRtdbDataSource(ref.watch(catalogRtdbClientProvider)),
  );
});

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  return ShopRepositoryImpl(
    ShopsRtdbDataSource(ref.watch(catalogRtdbClientProvider)),
  );
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FavoritesRepositoryImpl(
    FavoritesRtdbDataSource(ref.watch(catalogRtdbClientProvider)),
  );
});

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepositoryImpl(
    NotificationsDataSource(ref.watch(catalogRtdbClientProvider)),
  );
});

final backendReadyProvider = Provider<bool>((ref) {
  return ref.watch(bootstrapStateProvider).firebaseReady;
});

final onlineStatusProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityServiceProvider).watchOnlineStatus();
});

final locationContextProvider = StreamProvider<LocationContext?>((ref) async* {
  final locationService = ref.watch(locationServiceProvider);
  final lastKnown = await locationService.getLastKnownContext();
  yield lastKnown ?? await locationService.getCurrentContext();
  yield* locationService.watchSignificantLocationChanges();
});
