import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/core/constants/firebase_constants.dart';
import 'package:campus_connect/core/providers/firebase_providers.dart';
import 'package:campus_connect/models/notification_model.dart';

final notificationsRepositoryProvider = Provider((ref) {
  return NotificationsRepository(firestore: ref.watch(firestoreProvider));
});

class NotificationsRepository {
  final FirebaseFirestore _firestore;
  NotificationsRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  CollectionReference _userNotifications(String uid) => _firestore
      .collection(FirebaseConstants.usersCollection)
      .doc(uid)
      .collection('notifications');

  Future<void> createNotification(NotificationModel notification) async {
    if (notification.recipientUid.isEmpty ||
        notification.recipientUid == notification.senderUid) {
      return;
    }
    await _userNotifications(notification.recipientUid)
        .doc(notification.id)
        .set(notification.toMap());
  }

  Stream<List<NotificationModel>> getUserNotifications(String uid) {
    return _userNotifications(uid).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) =>
              NotificationModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> markAsRead(String uid, String notificationId) async {
    await _userNotifications(uid).doc(notificationId).update({'isRead': true});
  }

  Future<void> markAllAsRead(
      String uid, List<NotificationModel> notifications) async {
    final batch = _firestore.batch();
    for (final n in notifications.where((item) => !item.isRead)) {
      batch.update(_userNotifications(uid).doc(n.id), {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> deleteNotification(String uid, String notificationId) async {
    await _userNotifications(uid).doc(notificationId).delete();
  }
}
