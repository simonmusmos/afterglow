import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/daily_log.dart';
import '../models/user_profile.dart';
import 'auth_provider.dart';

final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final firebaseAvailable = ref.watch(firebaseAvailableProvider);
  final authState = ref.watch(authStateProvider);
  if (!firebaseAvailable) return const Stream<UserProfile?>.empty();
  final user = authState.valueOrNull;
  if (user == null) return const Stream<UserProfile?>.empty();
  return ref.watch(firestoreServiceProvider).watchUserProfile(user.uid);
});

final recentLogsProvider = StreamProvider<List<DailyLog>>((ref) {
  final firebaseAvailable = ref.watch(firebaseAvailableProvider);
  final authState = ref.watch(authStateProvider);
  if (!firebaseAvailable) return const Stream<List<DailyLog>>.empty();
  final user = authState.valueOrNull;
  if (user == null) return const Stream<List<DailyLog>>.empty();
  return ref.watch(firestoreServiceProvider).watchRecentLogs(user.uid);
});
