import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';

final firebaseAvailableProvider = Provider<bool>((ref) => false);
final revenueCatAvailableProvider = Provider<bool>((ref) => false);

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(firestoreService: ref.watch(firestoreServiceProvider));
});

final authStateProvider = StreamProvider<User?>((ref) {
  if (!ref.watch(firebaseAvailableProvider)) {
    return const Stream<User?>.empty();
  }
  return ref.watch(authServiceProvider).authStateChanges;
});
