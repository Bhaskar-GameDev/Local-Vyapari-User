import '../../../../core/firebase/catalog_rtdb_client.dart';
import '../../../../shared/models/product_card.dart';
import '../../domain/repositories/recent_views_repository.dart';
import '../datasources/recent_views_local_datasource.dart';

class RecentViewsRepositoryImpl implements RecentViewsRepository {
  const RecentViewsRepositoryImpl(
    this._localDataSource,
    this._client,
  );

  final RecentViewsLocalDataSource _localDataSource;
  final CatalogRtdbClient _client;

  @override
  Future<void> addProductView(ProductCard card, {String? uid}) async {
    final ids = _localDataSource.getRecentProductIds().toList();
    ids.remove(card.id);
    ids.insert(0, card.id);
    await _localDataSource.saveRecentProductIds(ids);

    if (uid != null && uid.isNotEmpty) {
      await _client.upsertRecentView(
        uid: uid,
        card: card,
        viewedAt: DateTime.now().millisecondsSinceEpoch,
      );
    }
  }

  @override
  Future<List<ProductCard>> getRecentProducts({String? uid, int limit = 10}) async {
    final ids = _localDataSource
        .getRecentProductIds()
        .take(limit)
        .toList(growable: false);
    return _client.fetchProductCards(ids);
  }
}

