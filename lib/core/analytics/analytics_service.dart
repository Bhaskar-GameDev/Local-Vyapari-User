import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  const AnalyticsService(this._analytics);

  final FirebaseAnalytics? _analytics;

  Future<void> logAppOpen() => _log('app_open');

  Future<void> logHomeFeedView({required String geohash5}) {
    return _log('home_feed_view', {'geohash5': geohash5});
  }

  Future<void> logProductView({
    required String productId,
    required String shopId,
  }) {
    return _log('product_view', {
      'product_id': productId,
      'shop_id': shopId,
    });
  }

  Future<void> logSearchQuery({
    required String query,
    required String geohash5,
  }) {
    return _log('search_query', {
      'query': query,
      'geohash5': geohash5,
    });
  }

  Future<void> logFavoriteToggle({
    required String targetType,
    required String targetId,
    required bool isFavorite,
  }) {
    return _log('favorite_toggle', {
      'target_type': targetType,
      'target_id': targetId,
      'is_favorite': isFavorite,
    });
  }

  Future<void> logNotificationOpen({
    required String notificationId,
    required String kind,
  }) {
    return _log('notification_open', {
      'notification_id': notificationId,
      'kind': kind,
    });
  }

  Future<void> _log(
    String name, [
    Map<String, Object?>? parameters,
  ]) async {
    final sanitizedParameters = <String, Object>{
      for (final entry in (parameters ?? const <String, Object?>{}).entries)
        if (entry.value != null) entry.key: entry.value!,
    };

    await _analytics?.logEvent(
      name: name,
      parameters: sanitizedParameters.isEmpty ? null : sanitizedParameters,
    );
  }
}
