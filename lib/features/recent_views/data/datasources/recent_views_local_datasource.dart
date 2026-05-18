import '../../../../core/cache/local_cache_store.dart';

class RecentViewsLocalDataSource {
  const RecentViewsLocalDataSource(this._cacheStore);

  final LocalCacheStore _cacheStore;

  List<String> getRecentProductIds() {
    return _cacheStore.readStringList('recentViews.productIds');
  }

  Future<void> saveRecentProductIds(List<String> ids) async {
    await _cacheStore.writeStringList(
      'recentViews.productIds',
      ids.take(50).toList(growable: false),
    );
  }
}

