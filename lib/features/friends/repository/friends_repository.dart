import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:campus_connect/core/constants/firebase_constants.dart';
import 'package:campus_connect/core/failure.dart';
import 'package:campus_connect/core/providers/firebase_providers.dart';
import 'package:campus_connect/core/type_defs.dart';
import 'package:campus_connect/models/user_model.dart';

final friendsRepositoryProvider = Provider((ref) {
  return FriendsRepository(firestore: ref.watch(firestoreProvider));
});

class FriendsRepository {
  final FirebaseFirestore _firestore;
  FriendsRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  CollectionReference get _users =>
      _firestore.collection(FirebaseConstants.usersCollection);

  Stream<List<UserModel>> getAllCampusUsers(String currentUid) {
    return _users.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
          .where((user) => user.uid != currentUid && user.isAuthenticated)
          .toList();
    });
  }

  FutureVoid sendFriendRequest({
    required String currentUid,
    required String targetUid,
  }) async {
    try {
      await _users.doc(targetUid).update({
        'friendRequests': FieldValue.arrayUnion([currentUid]),
      });
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Failed to send friend request.'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureVoid cancelFriendRequest({
    required String currentUid,
    required String targetUid,
  }) async {
    try {
      await _users.doc(targetUid).update({
        'friendRequests': FieldValue.arrayRemove([currentUid]),
      });
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Failed to cancel request.'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureVoid acceptFriendRequest({
    required String currentUid,
    required String senderUid,
  }) async {
    try {
      final batch = _firestore.batch();
      batch.update(_users.doc(currentUid), {
        'friendRequests': FieldValue.arrayRemove([senderUid]),
        'friends': FieldValue.arrayUnion([senderUid]),
      });
      batch.update(_users.doc(senderUid), {
        'friendRequests': FieldValue.arrayRemove([currentUid]),
        'friends': FieldValue.arrayUnion([currentUid]),
      });
      await batch.commit();
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Failed to accept request.'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureVoid declineFriendRequest({
    required String currentUid,
    required String senderUid,
  }) async {
    try {
      await _users.doc(currentUid).update({
        'friendRequests': FieldValue.arrayRemove([senderUid]),
      });
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Failed to decline request.'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureVoid removeFriend({
    required String currentUid,
    required String friendUid,
  }) async {
    try {
      final batch = _firestore.batch();
      batch.update(_users.doc(currentUid), {
        'friends': FieldValue.arrayRemove([friendUid]),
      });
      batch.update(_users.doc(friendUid), {
        'friends': FieldValue.arrayRemove([currentUid]),
      });
      await batch.commit();
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Failed to remove friend.'));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
