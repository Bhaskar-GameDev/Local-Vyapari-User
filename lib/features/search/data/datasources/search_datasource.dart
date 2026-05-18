import '../../../../core/cache/local_cache_store.dart';
import '../../../../core/constants/database_paths.dart';
import '../../../../core/firebase/catalog_rtdb_client.dart';
import '../../../../shared/models/location_context.dart';
import '../../../../shared/models/search_result_item.dart';

class SearchDataSource {
  const SearchDataSource(this._client, this._cacheStore);

  final CatalogRtdbClient _client;
  final LocalCacheStore _cacheStore;

  Future<List<SearchResultItem>> search(
    String query, {
    LocationContext? location,
  }) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.length < 2) {
      return const <SearchResultItem>[];
    }

    final prefixLength = normalized.length < 4 ? normalized.length : 4;
    final prefix = normalized.substring(0, prefixLength);
    final productIds = await _client.fetchRankedIds(
      '${DatabasePaths.searchPrefixes}/products/$prefix',
      limit: 12,
    );
    final shopIds = await _client.fetchRankedIds(
      '${DatabasePaths.searchPrefixes}/shops/$prefix',
      limit: 8,
    );

    final products = await _client.fetchProductCards(productIds);
    final shops = await _client.fetchShopCards(shopIds);

    final productResults = products
        .where((item) => item.name.toLowerCase().contains(normalized))
        .map(
          (item) => SearchResultItem(
            id: item.id,
            title: item.name,
            subtitle: item.shopName,
            type: SearchResultType.product,
            imageUrl: item.thumbUrl,
            price: item.actualPrice,
            offerPrice: item.offerPrice,
          ),
        );

    final shopResults = shops
        .where((item) => item.name.toLowerCase().contains(normalized))
        .map(
          (item) => SearchResultItem(
            id: item.id,
            title: item.name,
            subtitle: item.address,
            type: SearchResultType.shop,
            imageUrl: item.logoUrl,
          ),
        );

    return [...productResults, ...shopResults];
  }

  Future<List<String>> getRecentQueries() async {
    return _cacheStore.readStringList('search.recentQueries');
  }

  Future<void> saveRecentQuery(String query) async {
    final queries = _cacheStore.readStringList('search.recentQueries').toList();
    queries.remove(query);
    queries.insert(0, query);
    await _cacheStore.writeStringList(
      'search.recentQueries',
      queries.take(10).toList(growable: false),
    );
  }
}
