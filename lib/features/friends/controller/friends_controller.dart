import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/core/utils.dart';
import 'package:campus_connect/features/auth/controlller/auth_controller.dart';
import 'package:campus_connect/features/friends/repository/friends_repository.dart';
import 'package:campus_connect/features/notifications/controller/notifications_controller.dart';
import 'package:campus_connect/models/user_model.dart';

final allCampusUsersProvider = StreamProvider.autoDispose((ref) {
  final user = ref.watch(userProvider);
  if (user == null) {
    return Stream.value(<UserModel>[]);
  }
  return ref.watch(friendsControllerProvider.notifier).getAllCampusUsers();
});

final friendsControllerProvider =
    StateNotifierProvider<FriendsController, bool>((ref) {
  return FriendsController(
    friendsRepository: ref.watch(friendsRepositoryProvider),
    ref: ref,
  );
});

class FriendsController extends StateNotifier<bool> {
  final FriendsRepository _friendsRepository;
  final Ref _ref;

  FriendsController({
    required FriendsRepository friendsRepository,
    required Ref ref,
  })  : _friendsRepository = friendsRepository,
        _ref = ref,
        super(false);

  Stream<List<UserModel>> getAllCampusUsers() {
    final currentUid = _ref.read(userProvider)!.uid;
    return _friendsRepository.getAllCampusUsers(currentUid);
  }

  void sendFriendRequest(BuildContext context, String targetUid) async {
    final currentUser = _ref.read(userProvider)!;
    final res = await _friendsRepository.sendFriendRequest(
      currentUid: currentUser.uid,
      targetUid: targetUid,
    );
    res.fold(
      (l) => showSnackBar(context, l.message),
      (_) {
        _ref.read(notificationsControllerProvider.notifier).sendNotification(
              recipientUid: targetUid,
              type: 'friend_request',
              title: 'New Friend Request',
              body: '${currentUser.name} wants to connect with you.',
            );
        showSnackBar(context, 'Friend request sent!');
      },
    );
  }

  void cancelFriendRequest(BuildContext context, String targetUid) async {
    final currentUid = _ref.read(userProvider)!.uid;
    final res = await _friendsRepository.cancelFriendRequest(
      currentUid: currentUid,
      targetUid: targetUid,
    );
    res.fold(
      (l) => showSnackBar(context, l.message),
      (_) => showSnackBar(context, 'Friend request cancelled.'),
    );
  }

  void acceptFriendRequest(BuildContext context, String senderUid) async {
    final currentUser = _ref.read(userProvider)!;
    final res = await _friendsRepository.acceptFriendRequest(
      currentUid: currentUser.uid,
      senderUid: senderUid,
    );
    res.fold(
      (l) => showSnackBar(context, l.message),
      (_) {
        _ref.read(notificationsControllerProvider.notifier).sendNotification(
              recipientUid: senderUid,
              type: 'friend_accept',
              title: 'Friend Request Accepted',
              body: '${currentUser.name} accepted your connection request.',
            );
        showSnackBar(context, 'You are now connected!');
      },
    );
  }

  void declineFriendRequest(BuildContext context, String senderUid) async {
    final currentUid = _ref.read(userProvider)!.uid;
    final res = await _friendsRepository.declineFriendRequest(
      currentUid: currentUid,
      senderUid: senderUid,
    );
    res.fold(
      (l) => showSnackBar(context, l.message),
      (_) => showSnackBar(context, 'Request declined.'),
    );
  }

  void removeFriend(BuildContext context, String friendUid) async {
    final currentUid = _ref.read(userProvider)!.uid;
    final res = await _friendsRepository.removeFriend(
      currentUid: currentUid,
      friendUid: friendUid,
    );
    res.fold(
      (l) => showSnackBar(context, l.message),
      (_) => showSnackBar(context, 'Removed from friends.'),
    );
  }
}
