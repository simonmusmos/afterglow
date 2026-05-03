import '../models/onboarding_answers.dart';
import '../models/user_profile.dart';
import 'firestore_service.dart';

typedef Clock = DateTime Function();

class OnboardingService {
  OnboardingService({
    FirestoreService? firestoreService,
    Clock? clock,
  })  : _firestoreService = firestoreService,
        _clock = clock ?? DateTime.now;

  final FirestoreService? _firestoreService;
  final Clock _clock;

  int calculateProteinTarget(double goalWeightLb) {
    return ((goalWeightLb * 0.7) / 5).round() * 5;
  }

  DateTime calculateStopDate(String stopTimeline) {
    final now = _clock();
    return switch (stopTimeline) {
      '3_months' => now.add(const Duration(days: 84)),
      '1_2_months' => now.add(const Duration(days: 49)),
      'already_stopped' => now,
      _ => now.add(const Duration(days: 84)),
    };
  }

  int calculatePlanWeeks(String stopTimeline) {
    return switch (stopTimeline) {
      '3_months' => 12,
      '1_2_months' => 8,
      'already_stopped' => 0,
      _ => 12,
    };
  }

  double calculateReboundThreshold(double goalWeightLb) {
    return 3.0;
  }

  UserProfile buildUserProfile(String uid, OnboardingAnswers answers) {
    final now = _clock();
    final goalWeight = answers.goalWeightLb ?? answers.currentWeightLb ?? 0;
    final stopTimeline = answers.stopTimeline ?? '3_months';
    return UserProfile(
      uid: uid,
      medication: answers.medication ?? '',
      currentDoseMg: answers.currentDoseMg ?? 0,
      durationCategory: answers.durationCategory ?? '',
      currentWeightLb: answers.currentWeightLb,
      goalWeightLb: answers.goalWeightLb,
      stopTimeline: stopTimeline,
      fears: answers.fears,
      unitPreference: answers.unitPreference,
      proteinTargetG: goalWeight > 0 ? calculateProteinTarget(goalWeight) : 0,
      stopDate: calculateStopDate(stopTimeline),
      planPhase: stopTimeline == 'already_stopped' ? 'maintenance' : 'taper',
      planStartDate: now,
      planWeeks: calculatePlanWeeks(stopTimeline),
      reboundThresholdLb: calculateReboundThreshold(goalWeight),
      onboardingComplete: true,
      subscriptionStatus: 'trial',
      habitLockScore: 0,
      createdAt: now,
    );
  }

  Future<void> saveOnboarding(String uid, OnboardingAnswers answers) async {
    final service = _firestoreService;
    if (service == null) {
      throw StateError('FirestoreService is required to save onboarding.');
    }
    await service.saveUserProfile(buildUserProfile(uid, answers));
  }
}
