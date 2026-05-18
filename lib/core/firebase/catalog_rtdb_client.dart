import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import '../../shared/models/app_notification.dart';
import '../../shared/models/offer_card.dart';
import '../../shared/models/product_card.dart';
import '../../shared/models/product_detail.dart';
import '../../shared/models/product_live.dart';
import '../../shared/models/shop_card.dart';
import '../../shared/models/shop_detail.dart';
import '../constants/database_paths.dart';
import 'rtdb_helpers.dart';

class CatalogRtdbClient {
  const CatalogRtdbClient(this._database);

  final FirebaseDatabase? _database;

  bool get isReady => _database != null;

  DatabaseReference _ref(String path) => _database!.ref(path);

  Stream<Map<Object?, Object?>> watchMap(String path) {
    if (!isReady) {
      return Stream.value(const <Object?, Object?>{});
    }

    return _ref(path).onValue.map((event) => snapshotMap(event.snapshot));
  }

  Future<Map<Object?, Object?>> fetchMap(String path) async {
    if (!isReady) {
      return const <Object?, Object?>{};
    }

    final snapshot = await _ref(path).get();
    return snapshotMap(snapshot);
  }

  Future<List<String>> fetchRankedIds(String path, {int limit = 20}) async {
    final map = await fetchMap(path);
    return childKeysByScore(map).take(limit).toList(growable: false);
  }

  Stream<List<String>> watchRankedIds(String path, {int limit = 20}) {
    return watchMap(path).map(
      (map) => childKeysByScore(map).take(limit).toList(growable: false),
    );
  }

  Future<List<String>> fetchIdsFromCells(
    String root,
    List<String> cells, {
    int limit = 40,
  }) async {
    if (!isReady || cells.isEmpty) {
      return const <String>[];
    }

    final scoreById = <String, int>{};
    for (final cell in cells) {
      final map = await fetchMap('$root/$cell');
      for (final entry in map.entries) {
        final id = entry.key.toString();
        final score = entry.value is num ? (entry.value as num).toInt() : 0;
        final previous = scoreById[id];
        if (previous == null || score > previous) {
          scoreById[id] = score;
        }
      }
    }

    final ids = scoreById.entries.toList()
      ..sort((left, right) => right.value.compareTo(left.value));

    return ids.take(limit).map((entry) => entry.key).toList(growable: false);
  }

  Stream<List<String>> watchIdsFromCells(
    String root,
    List<String> cells, {
    int limit = 40,
  }) {
    if (!isReady || cells.isEmpty) {
      return Stream.value(const <String>[]);
    }

    final controller = StreamController<List<String>>();
    final maps = <String, Map<Object?, Object?>>{};
    final subscriptions = <StreamSubscription<DatabaseEvent>>[];

    void emit() {
      final scoreById = <String, int>{};
      for (final map in maps.values) {
        for (final entry in map.entries) {
          final id = entry.key.toString();
          final score = entry.value is num ? (entry.value as num).toInt() : 0;
          final previous = scoreById[id];
          if (previous == null || score > previous) {
            scoreById[id] = score;
          }
        }
      }

      final ids = scoreById.entries.toList()
        ..sort((left, right) => right.value.compareTo(left.value));
      controller.add(
        ids.take(limit).map((entry) => entry.key).toList(growable: false),
      );
    }

    for (final cell in cells) {
      final subscription = _ref('$root/$cell').onValue.listen((event) {
        maps[cell] = snapshotMap(event.snapshot);
        emit();
      });
      subscriptions.add(subscription);
    }

    controller.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    };

    return controller.stream;
  }

  Future<List<ProductCard>> fetchProductCards(List<String> ids) async {
    if (!isReady || ids.isEmpty) {
      return const <ProductCard>[];
    }

    final futures = ids.map((id) => _ref('${DatabasePaths.productCards}/$id').get());
    final snapshots = await Future.wait(futures);

    final cards = <ProductCard>[];
    for (var index = 0; index < ids.length; index++) {
      final map = snapshotMap(snapshots[index]);
      if (map.isEmpty) {
        continue;
      }
      cards.add(ProductCard.fromMap(ids[index], map));
    }
    return cards;
  }

  Future<List<ShopCard>> fetchShopCards(List<String> ids) async {
    if (!isReady || ids.isEmpty) {
      return const <ShopCard>[];
    }

    final futures = ids.map((id) => _ref('${DatabasePaths.shopCards}/$id').get());
    final snapshots = await Future.wait(futures);
    final cards = <ShopCard>[];
    for (var index = 0; index < ids.length; index++) {
      final map = snapshotMap(snapshots[index]);
      if (map.isEmpty) {
        continue;
      }
      cards.add(ShopCard.fromMap(ids[index], map));
    }
    return cards;
  }

  Future<List<OfferCard>> fetchOfferCards(List<String> ids) async {
    if (!isReady || ids.isEmpty) {
      return const <OfferCard>[];
    }

    final futures = ids.map((id) => _ref('${DatabasePaths.offerCards}/$id').get());
    final snapshots = await Future.wait(futures);
    final cards = <OfferCard>[];
    for (var index = 0; index < ids.length; index++) {
      final map = snapshotMap(snapshots[index]);
      if (map.isEmpty) {
        continue;
      }
      cards.add(OfferCard.fromMap(ids[index], map));
    }
    return cards;
  }

  Future<ProductDetail?> fetchProductDetail(String productId) async {
    if (!isReady) {
      return null;
    }

    final snapshot = await _ref('${DatabasePaths.products}/$productId').get();
    final map = snapshotMap(snapshot);
    if (map.isEmpty) {
      return null;
    }

    return ProductDetail.fromMap(productId, map);
  }

  Stream<ProductLive?> watchProductLive(String productId) {
    if (!isReady) {
      return Stream.value(null);
    }

    return _ref('${DatabasePaths.productLive}/$productId').onValue.map((event) {
      final map = snapshotMap(event.snapshot);
      if (map.isEmpty) {
        return null;
      }
      return ProductLive.fromMap(map);
    });
  }

  Future<ShopDetail?> fetchShopDetail(String shopId) async {
    if (!isReady) {
      return null;
    }

    final snapshot = await _ref('${DatabasePaths.shop}/$shopId').get();
    final map = snapshotMap(snapshot);
    if (map.isEmpty) {
      return null;
    }

    return ShopDetail.fromMap(shopId, map);
  }

  Future<List<ProductCard>> fetchShopProducts(
    String shopId, {
    int limit = 20,
  }) async {
    final ids = await fetchRankedIds('${DatabasePaths.shopProducts}/$shopId', limit: limit);
    return fetchProductCards(ids);
  }

  Future<List<ProductCard>> fetchCategoryProducts(
    String categoryId, {
    int limit = 20,
  }) async {
    final ids = await fetchRankedIds(
      '${DatabasePaths.categoryProducts}/$categoryId',
      limit: limit,
    );
    return fetchProductCards(ids);
  }

  Stream<Set<String>> watchFavoriteIds({
    required String uid,
    required String targetType,
  }) {
    if (!isReady || uid.isEmpty) {
      return Stream.value(const <String>{});
    }

    return _ref('${DatabasePaths.userFavorites}/$targetType/$uid').onValue.map(
      (event) => childKeys(snapshotMap(event.snapshot)).toSet(),
    );
  }

  Future<List<String>> fetchFavoriteIds({
    required String uid,
    required String targetType,
  }) async {
    if (!isReady || uid.isEmpty) {
      return const <String>[];
    }

    final map = await fetchMap('${DatabasePaths.userFavorites}/$targetType/$uid');
    return childKeys(map);
  }

  Future<void> setFavorite({
    required String uid,
    required String targetType,
    required String targetId,
    required Map<String, dynamic> payload,
    required bool isFavorite,
  }) async {
    if (!isReady || uid.isEmpty || targetId.isEmpty) {
      return;
    }

    final reference = _ref('${DatabasePaths.userFavorites}/$targetType/$uid/$targetId');
    if (isFavorite) {
      await reference.set(payload);
    } else {
      await reference.remove();
    }
  }

  Stream<List<AppNotification>> watchNotifications(String uid) {
    if (!isReady || uid.isEmpty) {
      return Stream.value(const <AppNotification>[]);
    }

    return _ref('${DatabasePaths.userNotifications}/$uid').onValue.map((event) {
      final map = snapshotMap(event.snapshot);
      final notifications = <AppNotification>[];
      for (final entry in map.entries) {
        final value = entry.value;
        if (value is Map<Object?, Object?>) {
          notifications.add(AppNotification.fromMap(entry.key.toString(), value));
        }
      }
      notifications.sort((left, right) => right.createdAt.compareTo(left.createdAt));
      return notifications;
    });
  }

  Future<void> markNotificationRead({
    required String uid,
    required String notificationId,
  }) async {
    if (!isReady || uid.isEmpty || notificationId.isEmpty) {
      return;
    }

    await _ref('${DatabasePaths.userNotifications}/$uid/$notificationId').update({
      'isRead': true,
    });
  }

  Future<void> upsertRecentView({
    required String uid,
    required ProductCard card,
    required int viewedAt,
  }) async {
    if (!isReady || uid.isEmpty) {
      return;
    }

    await _ref('${DatabasePaths.userRecentViews}/$uid/${card.id}').set({
      'shopId': card.shopId,
      'viewedAt': viewedAt,
    });
  }
}

