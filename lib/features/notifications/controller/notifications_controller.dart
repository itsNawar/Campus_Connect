import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/core/services/local_notification_service.dart';
import 'package:campus_connect/features/auth/controlller/auth_controller.dart';
import 'package:campus_connect/features/notifications/repository/notifications_repository.dart';
import 'package:campus_connect/models/notification_model.dart';
import 'package:uuid/uuid.dart';

final _shownNotificationIds = <String>{};
String? _initializedForUid;

final userNotificationsProvider = StreamProvider.autoDispose((ref) {
  final user = ref.watch(userProvider);
  if (user == null || !user.isAuthenticated) {
    return Stream.value(<NotificationModel>[]);
  }

  return ref
      .watch(notificationsControllerProvider.notifier)
      .getUserNotifications(user.uid)
      .map((notifications) {
    if (_initializedForUid != user.uid) {
      _initializedForUid = user.uid;
      for (final n in notifications) {
        _shownNotificationIds.add(n.id);
      }
      return notifications;
    }

    for (final n in notifications) {
      if (!n.isRead && !_shownNotificationIds.contains(n.id)) {
        _shownNotificationIds.add(n.id);
        LocalNotificationService.showNotification(
          id: n.id.hashCode,
          title: n.title,
          body: n.body,
        );
      }
    }
    return notifications;
  });
});

final notificationsControllerProvider =
    StateNotifierProvider<NotificationsController, bool>((ref) {
  return NotificationsController(
    repository: ref.watch(notificationsRepositoryProvider),
    ref: ref,
  );
});

class NotificationsController extends StateNotifier<bool> {
  final NotificationsRepository _repository;
  final Ref _ref;

  NotificationsController({
    required NotificationsRepository repository,
    required Ref ref,
  })  : _repository = repository,
        _ref = ref,
        super(false);

  Stream<List<NotificationModel>> getUserNotifications(String uid) {
    return _repository.getUserNotifications(uid);
  }

  Future<void> sendNotification({
    required String recipientUid,
    required String type,
    required String title,
    required String body,
    String? postId,
  }) async {
    final sender = _ref.read(userProvider);
    if (sender == null || recipientUid == sender.uid) return;

    final notification = NotificationModel(
      id: const Uuid().v1(),
      recipientUid: recipientUid,
      senderUid: sender.uid,
      senderName: sender.name,
      senderProfilePic: sender.profilePic,
      type: type,
      title: title,
      body: body,
      postId: postId,
      isRead: false,
      createdAt: DateTime.now(),
    );

    await _repository.createNotification(notification);
  }

  Future<void> markAsRead(String notificationId) async {
    final uid = _ref.read(userProvider)?.uid;
    if (uid == null) return;
    await _repository.markAsRead(uid, notificationId);
  }

  Future<void> markAllAsRead(List<NotificationModel> notifications) async {
    final uid = _ref.read(userProvider)?.uid;
    if (uid == null) return;
    await _repository.markAllAsRead(uid, notifications);
  }

  Future<void> deleteNotification(String notificationId) async {
    final uid = _ref.read(userProvider)?.uid;
    if (uid == null) return;
    await _repository.deleteNotification(uid, notificationId);
  }
}
