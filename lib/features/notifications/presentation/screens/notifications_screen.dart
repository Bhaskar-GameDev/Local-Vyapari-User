import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers.dart';
import '../../../../features/auth/presentation/controllers/auth_controller.dart';
import '../controllers/notifications_controller.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final user = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notifications.when(
        data: (items) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  child: Icon(
                    Icons.notifications_active_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: Text(item.title),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(item.body),
                ),
                trailing: item.isRead ? null : const Icon(Icons.fiber_manual_record_rounded, size: 12),
                onTap: () {
                  if (user != null) {
                    ref.read(notificationsRepositoryProvider).markRead(user.uid, item.id);
                  }
                  final route = item.targetRoute;
                  if (route != null && route.isNotEmpty) {
                    context.push(route);
                  }
                },
              ),
            );
          },
        ),
        error: (_, __) => const Center(child: Text('Unable to load notifications.')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
