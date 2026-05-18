import '../enums/notification_kind.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.createdAt,
    this.targetId,
    this.targetRoute,
    this.isRead = false,
  });

  factory AppNotification.fromMap(String id, Map<Object?, Object?> map) {
    return AppNotification(
      id: id,
      title: map['title']?.toString() ?? '',
      body: map['body']?.toString() ?? '',
      kind: _parseKind(map['kind']?.toString()),
      createdAt: (map['createdAt'] as num?)?.toInt() ?? 0,
      targetId: map['targetId']?.toString(),
      targetRoute: map['targetRoute']?.toString(),
      isRead: map['isRead'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final String body;
  final NotificationKind kind;
  final int createdAt;
  final String? targetId;
  final String? targetRoute;
  final bool isRead;

  static NotificationKind _parseKind(String? value) {
    return NotificationKind.values.firstWhere(
      (kind) => kind.name == value,
      orElse: () => NotificationKind.nearbyOffer,
    );
  }
}
