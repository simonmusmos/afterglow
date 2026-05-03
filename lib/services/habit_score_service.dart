import '../models/daily_log.dart';

class HabitScoreBreakdown {
  const HabitScoreBreakdown({
    required this.protein,
    required this.exercise,
    required this.noBinge,
    required this.sleepProxy,
    required this.logStreak,
    required this.water,
  });

  final int protein;
  final int exercise;
  final int noBinge;
  final int sleepProxy;
  final int logStreak;
  final int water;

  int get total =>
      protein + exercise + noBinge + sleepProxy + logStreak + water;

  Map<String, int> toJson() {
    return {
      'protein': protein,
      'exercise': exercise,
      'noBinge': noBinge,
      'sleepProxy': sleepProxy,
      'logStreak': logStreak,
      'water': water,
      'total': total,
    };
  }
}

class HabitScoreService {
  const HabitScoreService();

  int calculateScore({
    required List<DailyLog> logs,
    required int proteinTargetG,
  }) {
    return calculateBreakdown(
      logs: logs,
      proteinTargetG: proteinTargetG,
    ).total.clamp(0, 100);
  }

  HabitScoreBreakdown calculateBreakdown({
    required List<DailyLog> logs,
    required int proteinTargetG,
  }) {
    final weekLogs = _dedupeByDay(logs).take(7).toList();
    final loggedDays = weekLogs.where((log) => log.hasAnyEntry).length;
    final proteinHits = proteinTargetG <= 0
        ? 0
        : weekLogs.where((log) => (log.proteinG ?? 0) >= proteinTargetG).length;
    final exerciseHits =
        weekLogs.where((log) => log.exerciseCompleted).length;
    final bingeDays =
        weekLogs.where((log) => log.hungerLevel == 5).length;
    final stableHungerDays = weekLogs
        .where((log) => log.hungerLevel != null && log.hungerLevel! < 5)
        .length;
    final waterHits =
        weekLogs.where((log) => (log.waterCups ?? 0) >= 8).length;

    return HabitScoreBreakdown(
      protein: _points(proteinHits, target: 5, max: 20),
      exercise: _points(exerciseHits, target: 3, max: 20),
      noBinge: _points(7 - bingeDays, target: 7, max: 20),
      sleepProxy: _points(stableHungerDays, target: 7, max: 10),
      logStreak: _points(loggedDays, target: 7, max: 20),
      water: _points(waterHits, target: 6, max: 10),
    );
  }

  bool hasReboundRisk({
    required List<DailyLog> logs,
    required double reboundThresholdLb,
  }) {
    final weights = _recentWeights(logs, limit: 5);
    if (weights.length < 5) return false;
    final slope = _linearSlope(weights.map((entry) => entry.value).toList());
    final projectedGain = slope * 5;
    return projectedGain > reboundThresholdLb;
  }

  bool shouldClearReboundAlert(List<DailyLog> logs) {
    final weights = _recentWeights(logs, limit: 4);
    if (weights.length < 4) return false;
    return weights[0].value < weights[1].value &&
        weights[1].value < weights[2].value &&
        weights[2].value < weights[3].value;
  }

  List<DailyLog> _dedupeByDay(List<DailyLog> logs) {
    final sorted = [...logs]..sort((a, b) => b.date.compareTo(a.date));
    final byDay = <String, DailyLog>{};
    for (final log in sorted) {
      byDay.putIfAbsent(log.id, () => log);
    }
    return byDay.values.toList();
  }

  List<_WeightEntry> _recentWeights(List<DailyLog> logs, {required int limit}) {
    final weighted = logs
        .where((log) => log.weightLb != null)
        .map((log) => _WeightEntry(log.date, log.weightLb!))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return weighted.take(limit).toList();
  }

  double _linearSlope(List<double> valuesNewestFirst) {
    final values = valuesNewestFirst.reversed.toList();
    final n = values.length;
    final xMean = (n - 1) / 2;
    final yMean = values.reduce((a, b) => a + b) / n;
    var numerator = 0.0;
    var denominator = 0.0;
    for (var i = 0; i < n; i++) {
      numerator += (i - xMean) * (values[i] - yMean);
      denominator += (i - xMean) * (i - xMean);
    }
    return denominator == 0 ? 0 : numerator / denominator;
  }

  int _points(int hits, {required int target, required int max}) {
    return ((hits.clamp(0, target) / target) * max).round();
  }
}

class _WeightEntry {
  const _WeightEntry(this.date, this.value);

  final DateTime date;
  final double value;
}
