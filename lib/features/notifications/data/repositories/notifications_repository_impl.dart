import '../../../../shared/models/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_datasource.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._dataSource);

  final NotificationsDataSource _dataSource;

  @override
  Future<void> markRead(String uid, String notificationId) {
    return _dataSource.markRead(uid, notificationId);
  }

  @override
  Stream<List<AppNotification>> watchNotifications(String uid) {
    return _dataSource.watchNotifications(uid);
  }
}
