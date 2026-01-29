import 'dart:async';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:random_vid_caller/models/user_model.dart';
import 'package:uuid/uuid.dart';

class MatchingServices {
  static final MatchingServices instance = MatchingServices._();

  factory MatchingServices() => instance;

  MatchingServices._();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = Uuid();
  StreamSubscription? matchSubscription;
  CollectionReference get _waitingUserCollection =>
      _firestore.collection('waiting_users');
  CollectionReference get _activeCallsCollection =>
      _firestore.collection('active_calls');

  String generateCallId() {
    return _uuid.v4().replaceAll('-', '').substring(0, 10);
  }

  Future<void> addToWaitingPool(UserModel user) async {
    try {
      await _waitingUserCollection.doc(user.id).set({
        'id': user.id,
        'username': user.username,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'waiting',
      });
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  Future<void> removeFromWaitingPool(UserModel user) async {
    try {
      await _waitingUserCollection.doc(user.id).delete();
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  Future<UserModel?> findMatch(String currentUserId) async {
    try {
      final querySnapshot = await _waitingUserCollection
          .where('status', isEqualTo: 'waiting')
          .where('id', isNotEqualTo: currentUserId)
          .limit(1)
          .get();
      if (querySnapshot.docs.isEmpty) return null;
      final matchDoc = querySnapshot.docs.first;
      final matchData = matchDoc.data() as Map<String, dynamic>;
      final callId = generateCallId();
      final batch = _firestore.batch();
      batch.update(matchDoc.reference, {
        'status': 'matched',
        'callId': callId,
        'matchedWith': currentUserId,
      });
      batch.update(_waitingUserCollection.doc(currentUserId), {
        'status': 'matched',
        'callId': callId,
        'matchedWith': matchData['id'],
      });
      await batch.commit();
      return UserModel.fromMap(matchData);
    } catch (e) {
      log(e.toString());
      return null;
    }
  }

  Stream<UserModel?> listenForMatch(String id) {
    return _waitingUserCollection.doc(id).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      final data = snapshot.data() as Map<String, dynamic>;
      if (data['status'] == 'matched' && data['callId'] != null) {
        return UserModel(
          id: data['matchedWith'] as String,
          username: data['username'] as String,
          callId: data['callId'] as String,
        );
      }
      return null;
    });
  }

  Future<UserModel?> startMatching(
    String currentUserId,
    String currentUsername,
  ) async {
    try {
      final currentUser = UserModel(
        id: currentUserId,
        username: currentUsername,
        callId: '',
      );
      await addToWaitingPool(currentUser);
      final match = await findMatch(currentUserId);
      return match;
    } catch (e) {
      log(e.toString());
      return null;
    }
  }

  Future<void> cancelMatching(String userId) async {
    try {
      await removeFromWaitingPool(
        UserModel(id: userId, username: '', callId: ''),
      );
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  Future<void> addActiveCall(
    String callId,
    String userId,
    String user2Id,
  ) async {
    try {
      await _activeCallsCollection.doc(callId).set({
        'callId': callId,
        'user1Id': userId,
        'user2Id': user2Id,
        'startTime': FieldValue.serverTimestamp(),
        'status': 'active',
      });
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  Future<void> endActiveCall(String callId) async {
    try {
      await _activeCallsCollection.doc(callId).update({
        'status': 'ended',
        'endTime': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  String generateUsername(String userId) {
    return 'user_ ${_uuid.v4().replaceAll('-', '').substring(0, 6)}';
  }

  Future<void> cleanUp() async {
    try {
      final fiveMinutesAgo = DateTime.now().subtract(
        const Duration(minutes: 5),
      );
      final oldUsers = await _waitingUserCollection
          .where('timestamp', isLessThan: fiveMinutesAgo)
          .get();
      final batch = _firestore.batch();
      for (var doc in oldUsers.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }

  void dispose() {
    matchSubscription?.cancel();
  }
}
