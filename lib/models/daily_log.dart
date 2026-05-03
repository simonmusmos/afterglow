class DailyLog {
  const DailyLog({
    required this.date,
    this.weightLb,
    this.proteinG,
    this.waterCups,
    this.hungerLevel,
    this.exerciseCompleted = false,
    this.notes,
    required this.createdAt,
  });

  final DateTime date;
  final double? weightLb;
  final int? proteinG;
  final int? waterCups;
  final int? hungerLevel;
  final bool exerciseCompleted;
  final String? notes;
  final DateTime createdAt;

  String get id =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  bool get hasAnyEntry =>
      weightLb != null ||
      proteinG != null ||
      waterCups != null ||
      hungerLevel != null ||
      exerciseCompleted ||
      (notes?.trim().isNotEmpty ?? false);

  DailyLog copyWith({
    DateTime? date,
    double? weightLb,
    int? proteinG,
    int? waterCups,
    int? hungerLevel,
    bool? exerciseCompleted,
    String? notes,
    DateTime? createdAt,
  }) {
    return DailyLog(
      date: date ?? this.date,
      weightLb: weightLb ?? this.weightLb,
      proteinG: proteinG ?? this.proteinG,
      waterCups: waterCups ?? this.waterCups,
      hungerLevel: hungerLevel ?? this.hungerLevel,
      exerciseCompleted: exerciseCompleted ?? this.exerciseCompleted,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory DailyLog.fromJson(Map<String, dynamic> json) {
    return DailyLog(
      date: _dateFromJson(json['date']),
      weightLb: _toDouble(json['weightLb']),
      proteinG: _toInt(json['proteinG']),
      waterCups: _toInt(json['waterCups']),
      hungerLevel: _toInt(json['hungerLevel']),
      exerciseCompleted: json['exerciseCompleted'] as bool? ?? false,
      notes: json['notes'] as String?,
      createdAt: _dateFromJson(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'weightLb': weightLb,
      'proteinG': proteinG,
      'waterCups': waterCups,
      'hungerLevel': hungerLevel,
      'exerciseCompleted': exerciseCompleted,
      'notes': notes,
      'createdAt': createdAt,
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

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.round();
  if (value is String) return int.tryParse(value);
  return null;
}
