import '../../../../core/firebase/catalog_rtdb_client.dart';
import '../../../../shared/models/app_notification.dart';

class NotificationsDataSource {
  const NotificationsDataSource(this._client);

  final CatalogRtdbClient _client;

  Stream<List<AppNotification>> watchNotifications(String uid) {
    return _client.watchNotifications(uid);
  }

  Future<void> markRead(String uid, String notificationId) {
    return _client.markNotificationRead(uid: uid, notificationId: notificationId);
  }
}

