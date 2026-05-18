import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../../../../shared/models/app_notification.dart';

final notificationsProvider = StreamProvider.autoDispose<List<AppNotification>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) {
    return Stream.value(const <AppNotification>[]);
  }

  return ref.watch(notificationsRepositoryProvider).watchNotifications(user.uid);
});

