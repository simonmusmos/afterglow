import 'package:afterglow/models/onboarding_answers.dart';
import 'package:afterglow/services/onboarding_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OnboardingService', () {
    final fixedNow = DateTime(2026, 5, 2, 12);
    late OnboardingService service;

    setUp(() {
      service = OnboardingService(clock: () => fixedNow);
    });

    test('calculates protein target rounded to nearest 5g', () {
      expect(service.calculateProteinTarget(180), 125);
      expect(service.calculateProteinTarget(155), 110);
    });

    test('calculates stop date from timeline', () {
      expect(
        service.calculateStopDate('3_months'),
        fixedNow.add(const Duration(days: 84)),
      );
      expect(
        service.calculateStopDate('1_2_months'),
        fixedNow.add(const Duration(days: 49)),
      );
      expect(service.calculateStopDate('already_stopped'), fixedNow);
    });

    test('calculates plan weeks from timeline', () {
      expect(service.calculatePlanWeeks('3_months'), 12);
      expect(service.calculatePlanWeeks('1_2_months'), 8);
      expect(service.calculatePlanWeeks('already_stopped'), 0);
    });

    test('builds user profile from onboarding answers', () {
      final profile = service.buildUserProfile(
        'uid-1',
        const OnboardingAnswers(
          medication: 'ozempic_wegovy',
          currentDoseMg: 1,
          durationCategory: '3_to_12',
          currentWeightLb: 190,
          goalWeightLb: 170,
          stopTimeline: '1_2_months',
          fears: ['regain_weight'],
        ),
      );

      expect(profile.uid, 'uid-1');
      expect(profile.proteinTargetG, 120);
      expect(profile.planWeeks, 8);
      expect(profile.planPhase, 'taper');
      expect(profile.reboundThresholdLb, 3.0);
      expect(profile.onboardingComplete, isTrue);
      expect(profile.subscriptionStatus, 'trial');
    });
  });
}
