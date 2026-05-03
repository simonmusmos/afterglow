import 'onboarding_answers.dart';

class UserProfile extends OnboardingAnswers {
  const UserProfile({
    required this.uid,
    required super.medication,
    required super.currentDoseMg,
    required super.durationCategory,
    required super.stopTimeline,
    required super.fears,
    required super.unitPreference,
    super.currentWeightLb,
    super.goalWeightLb,
    required this.proteinTargetG,
    required this.stopDate,
    required this.planPhase,
    required this.planStartDate,
    required this.planWeeks,
    required this.reboundThresholdLb,
    required this.onboardingComplete,
    required this.subscriptionStatus,
    required this.habitLockScore,
    required this.createdAt,
    this.reboundAlert = false,
  });

  final String uid;
  final int proteinTargetG;
  final DateTime stopDate;
  final String planPhase;
  final DateTime planStartDate;
  final int planWeeks;
  final double reboundThresholdLb;
  final bool onboardingComplete;
  final String subscriptionStatus;
  final int habitLockScore;
  final DateTime createdAt;
  final bool reboundAlert;

  UserProfile copyProfileWith({
    int? proteinTargetG,
    DateTime? stopDate,
    String? planPhase,
    DateTime? planStartDate,
    int? planWeeks,
    double? reboundThresholdLb,
    bool? onboardingComplete,
    String? subscriptionStatus,
    int? habitLockScore,
    bool? reboundAlert,
  }) {
    return UserProfile(
      uid: uid,
      medication: medication,
      currentDoseMg: currentDoseMg,
      durationCategory: durationCategory,
      currentWeightLb: currentWeightLb,
      goalWeightLb: goalWeightLb,
      stopTimeline: stopTimeline,
      fears: fears,
      unitPreference: unitPreference,
      proteinTargetG: proteinTargetG ?? this.proteinTargetG,
      stopDate: stopDate ?? this.stopDate,
      planPhase: planPhase ?? this.planPhase,
      planStartDate: planStartDate ?? this.planStartDate,
      planWeeks: planWeeks ?? this.planWeeks,
      reboundThresholdLb: reboundThresholdLb ?? this.reboundThresholdLb,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      habitLockScore: habitLockScore ?? this.habitLockScore,
      createdAt: createdAt,
      reboundAlert: reboundAlert ?? this.reboundAlert,
    );
  }

  factory UserProfile.fromJson(String uid, Map<String, dynamic> json) {
    final answers = OnboardingAnswers.fromJson(json);
    return UserProfile(
      uid: uid,
      medication: answers.medication ?? '',
      currentDoseMg: answers.currentDoseMg ?? 0,
      durationCategory: answers.durationCategory ?? '',
      currentWeightLb: answers.currentWeightLb,
      goalWeightLb: answers.goalWeightLb,
      stopTimeline: answers.stopTimeline ?? '',
      fears: answers.fears,
      unitPreference: answers.unitPreference,
      proteinTargetG: json['proteinTargetG'] as int? ?? 0,
      stopDate: _dateFromJson(json['stopDate']),
      planPhase: json['planPhase'] as String? ?? 'taper',
      planStartDate: _dateFromJson(json['planStartDate']),
      planWeeks: json['planWeeks'] as int? ?? 12,
      reboundThresholdLb: _toDouble(json['reboundThresholdLb']) ?? 3.0,
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      subscriptionStatus: json['subscriptionStatus'] as String? ?? 'trial',
      habitLockScore: json['habitLockScore'] as int? ?? 0,
      createdAt: _dateFromJson(json['createdAt']),
      reboundAlert: json['reboundAlert'] as bool? ?? false,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'proteinTargetG': proteinTargetG,
      'stopDate': stopDate,
      'planPhase': planPhase,
      'planStartDate': planStartDate,
      'planWeeks': planWeeks,
      'reboundThresholdLb': reboundThresholdLb,
      'onboardingComplete': onboardingComplete,
      'subscriptionStatus': subscriptionStatus,
      'habitLockScore': habitLockScore,
      'createdAt': createdAt,
      'reboundAlert': reboundAlert,
    };
  }
}

DateTime _dateFromJson(dynamic value) {
  if (value == null) return DateTime.fromMillisecondsSinceEpoch(0);
  if (value is DateTime) return value;
  if (value is String) return DateTime.parse(value);
  final toDate = value.toDate;
  if (toDate is Function) return toDate() as DateTime;
  return DateTime.fromMillisecondsSinceEpoch(0);
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
