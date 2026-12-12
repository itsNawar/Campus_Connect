import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/core/common/error_text.dart';
import 'package:campus_connect/core/common/loader.dart';
import 'package:campus_connect/features/notifications/controller/notifications_controller.dart';
import 'package:campus_connect/models/notification_model.dart';
import 'package:routemaster/routemaster.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(String type) {
    switch (type) {
      case 'friend_request':
        return Icons.person_add;
      case 'friend_accept':
        return Icons.people;
      case 'comment':
        return Icons.comment;
      case 'upvote':
        return Icons.arrow_upward;
      case 'award':
        return Icons.emoji_events;
      default:
        return Icons.notifications;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'friend_request':
      case 'friend_accept':
        return Colors.blue;
      case 'comment':
        return Colors.green;
      case 'upvote':
        return Colors.orange;
      case 'award':
        return Colors.amber;
      default:
        return Colors.purple;
    }
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _handleTap(
    BuildContext context,
    WidgetRef ref,
    NotificationModel notification,
  ) {
    if (!notification.isRead) {
      ref
          .read(notificationsControllerProvider.notifier)
          .markAsRead(notification.id);
    }

    if (notification.type == 'friend_request') {
      Routemaster.of(context).push('/friends');
    } else if (notification.type == 'friend_accept') {
      Routemaster.of(context).push('/u/${notification.senderUid}');
    } else if (notification.postId != null && notification.postId!.isNotEmpty) {
      Routemaster.of(context).push('/post/${notification.postId}/comments');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          ref.watch(userNotificationsProvider).maybeWhen(
                data: (notifications) {
                  final hasUnread = notifications.any((n) => !n.isRead);
                  if (!hasUnread) return const SizedBox.shrink();
                  return TextButton(
                    onPressed: () => ref
                        .read(notificationsControllerProvider.notifier)
                        .markAllAsRead(notifications),
                    child: const Text('Mark all read'),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
        ],
      ),
      body: ref.watch(userNotificationsProvider).when(
            data: (notifications) {
              if (notifications.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.notifications_none,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'No notifications yet',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                itemCount: notifications.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return Dismissible(
                    key: Key(item.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => ref
                        .read(notificationsControllerProvider.notifier)
                        .deleteNotification(item.id),
                    child: ListTile(
                      tileColor:
                          item.isRead ? null : Colors.blue.withOpacity(0.08),
                      leading: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            backgroundImage:
                                NetworkImage(item.senderProfilePic),
                          ),
                          Positioned(
                            right: -4,
                            bottom: -4,
                            child: CircleAvatar(
                              radius: 10,
                              backgroundColor: _colorForType(item.type),
                              child: Icon(
                                _iconForType(item.type),
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      title: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight:
                              item.isRead ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.body),
                          const SizedBox(height: 4),
                          Text(
                            _timeAgo(item.createdAt),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                      trailing: item.isRead
                          ? null
                          : const Icon(Icons.circle,
                              size: 10, color: Colors.blue),
                      onTap: () => _handleTap(context, ref, item),
                    ),
                  );
                },
              );
            },
            error: (error, _) => ErrorText(error: error.toString()),
            loading: () => const Loader(),
          ),
    );
  }
}
