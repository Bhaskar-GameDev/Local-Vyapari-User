import '../../../../shared/models/app_notification.dart';

abstract class NotificationsRepository {
  Stream<List<AppNotification>> watchNotifications(String uid);
  Future<void> markRead(String uid, String notificationId);
}

