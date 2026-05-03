class OnboardingAnswers {
  const OnboardingAnswers({
    this.medication,
    this.currentDoseMg,
    this.durationCategory,
    this.currentWeightLb,
    this.goalWeightLb,
    this.stopTimeline,
    this.fears = const [],
    this.unitPreference = 'lbs',
  });

  final String? medication;
  final double? currentDoseMg;
  final String? durationCategory;
  final double? currentWeightLb;
  final double? goalWeightLb;
  final String? stopTimeline;
  final List<String> fears;
  final String unitPreference;

  bool get hasRequiredAnswers =>
      medication != null &&
      currentDoseMg != null &&
      durationCategory != null &&
      stopTimeline != null &&
      fears.isNotEmpty;

  OnboardingAnswers copyWith({
    String? medication,
    double? currentDoseMg,
    String? durationCategory,
    double? currentWeightLb,
    double? goalWeightLb,
    String? stopTimeline,
    List<String>? fears,
    String? unitPreference,
    bool clearWeights = false,
  }) {
    return OnboardingAnswers(
      medication: medication ?? this.medication,
      currentDoseMg: currentDoseMg ?? this.currentDoseMg,
      durationCategory: durationCategory ?? this.durationCategory,
      currentWeightLb: clearWeights ? null : currentWeightLb ?? this.currentWeightLb,
      goalWeightLb: clearWeights ? null : goalWeightLb ?? this.goalWeightLb,
      stopTimeline: stopTimeline ?? this.stopTimeline,
      fears: fears ?? this.fears,
      unitPreference: unitPreference ?? this.unitPreference,
    );
  }

  factory OnboardingAnswers.fromJson(Map<String, dynamic> json) {
    return OnboardingAnswers(
      medication: json['medication'] as String?,
      currentDoseMg: _toDouble(json['currentDoseMg']),
      durationCategory: json['durationCategory'] as String?,
      currentWeightLb: _toDouble(json['currentWeightLb']),
      goalWeightLb: _toDouble(json['goalWeightLb']),
      stopTimeline: json['stopTimeline'] as String?,
      fears: (json['fears'] as List<dynamic>? ?? const []).cast<String>(),
      unitPreference: json['unitPreference'] as String? ?? 'lbs',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medication': medication,
      'currentDoseMg': currentDoseMg,
      'durationCategory': durationCategory,
      'currentWeightLb': currentWeightLb,
      'goalWeightLb': goalWeightLb,
      'stopTimeline': stopTimeline,
      'fears': fears,
      'unitPreference': unitPreference,
    };
  }
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}
