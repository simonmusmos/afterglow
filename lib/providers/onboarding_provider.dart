import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/onboarding_answers.dart';
import '../services/onboarding_service.dart';
import 'auth_provider.dart';

class OnboardingState {
  const OnboardingState({
    this.step = 0,
    this.answers = const OnboardingAnswers(),
    this.isSaving = false,
  });

  final int step;
  final OnboardingAnswers answers;
  final bool isSaving;

  OnboardingState copyWith({
    int? step,
    OnboardingAnswers? answers,
    bool? isSaving,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      answers: answers ?? this.answers,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier(this._service) : super(const OnboardingState());

  final OnboardingService _service;

  void goToStep(int step) => state = state.copyWith(step: step.clamp(0, 8));

  void next() => goToStep(state.step + 1);

  void back() => goToStep(state.step - 1);

  void setMedication(String value) {
    state = state.copyWith(answers: state.answers.copyWith(medication: value));
  }

  void setDose(double? value) {
    state = state.copyWith(answers: state.answers.copyWith(currentDoseMg: value));
  }

  void setDuration(String value) {
    state =
        state.copyWith(answers: state.answers.copyWith(durationCategory: value));
  }

  void setWeights({
    double? currentWeightLb,
    double? goalWeightLb,
    String? unitPreference,
    bool clear = false,
  }) {
    state = state.copyWith(
      answers: state.answers.copyWith(
        currentWeightLb: currentWeightLb,
        goalWeightLb: goalWeightLb,
        unitPreference: unitPreference,
        clearWeights: clear,
      ),
    );
  }

  void setStopTimeline(String value) {
    state = state.copyWith(answers: state.answers.copyWith(stopTimeline: value));
  }

  void toggleFear(String value) {
    final fears = [...state.answers.fears];
    if (fears.contains(value)) {
      fears.remove(value);
    } else {
      fears.add(value);
    }
    state = state.copyWith(answers: state.answers.copyWith(fears: fears));
  }

  int proteinTargetPreview() {
    final goal = state.answers.goalWeightLb ?? state.answers.currentWeightLb;
    if (goal == null || goal <= 0) return 0;
    return _service.calculateProteinTarget(goal);
  }

  DateTime? stopDatePreview() {
    final timeline = state.answers.stopTimeline;
    if (timeline == null) return null;
    return _service.calculateStopDate(timeline);
  }
}

final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  return OnboardingService(
    firestoreService: ref.watch(firestoreServiceProvider),
  );
});

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier(ref.watch(onboardingServiceProvider));
});
