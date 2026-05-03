import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/daily_log.dart';
import '../models/user_profile.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> userRef(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  Stream<UserProfile?> watchUserProfile(String uid) {
    return userRef(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return UserProfile.fromJson(snapshot.id, data);
    });
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final snapshot = await userRef(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return UserProfile.fromJson(snapshot.id, data);
  }

  Future<void> createUserIfMissing(String uid) async {
    final ref = userRef(uid);
    final snapshot = await ref.get();
    if (snapshot.exists) return;
    await ref.set({
      'onboardingComplete': false,
      'subscriptionStatus': 'trial',
      'habitLockScore': 0,
      'reboundAlert': false,
      'createdAt': DateTime.now(),
    }, SetOptions(merge: true));
  }

  Future<void> saveUserProfile(UserProfile profile) {
    return userRef(profile.uid).set(profile.toJson(), SetOptions(merge: true));
  }

  Stream<List<DailyLog>> watchRecentLogs(String uid, {int limit = 14}) {
    return userRef(uid)
        .collection('logs')
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DailyLog.fromJson(doc.data()))
            .toList());
  }

  Future<List<DailyLog>> getRecentLogs(String uid, {int limit = 14}) async {
    final snapshot = await userRef(uid)
        .collection('logs')
        .orderBy('date', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs.map((doc) => DailyLog.fromJson(doc.data())).toList();
  }

  Future<void> upsertDailyLog(String uid, DailyLog log) {
    return userRef(uid)
        .collection('logs')
        .doc(log.id)
        .set(log.toJson(), SetOptions(merge: true));
  }

  Future<void> updateHabitScore(String uid, int score) {
    return userRef(uid).set({'habitLockScore': score}, SetOptions(merge: true));
  }

  Future<void> setReboundAlert(String uid, bool value) {
    return userRef(uid).set({'reboundAlert': value}, SetOptions(merge: true));
  }

  Future<void> setSubscriptionStatus(String uid, String status) {
    return userRef(uid)
        .set({'subscriptionStatus': status}, SetOptions(merge: true));
  }
}
