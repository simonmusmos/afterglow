import 'package:afterglow/models/daily_log.dart';
import 'package:afterglow/services/habit_score_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HabitScoreService', () {
    const service = HabitScoreService();
    final start = DateTime(2026, 5, 1);

    DailyLog log(
      int day, {
      double? weight,
      int protein = 120,
      int water = 8,
      int hunger = 3,
      bool exercise = false,
    }) {
      return DailyLog(
        date: start.add(Duration(days: day)),
        weightLb: weight,
        proteinG: protein,
        waterCups: water,
        hungerLevel: hunger,
        exerciseCompleted: exercise,
        createdAt: start.add(Duration(days: day)),
      );
    }

    test('calculates full score for target week', () {
      final logs = [
        for (var i = 0; i < 7; i++)
          log(i, exercise: i < 3),
      ];

      expect(service.calculateScore(logs: logs, proteinTargetG: 120), 100);
    });

    test('gives partial category credit', () {
      final logs = [
        log(0, protein: 120, water: 8, exercise: true),
        log(1, protein: 120, water: 0, exercise: true),
        log(2, protein: 0, water: 0),
      ];

      final breakdown =
          service.calculateBreakdown(logs: logs, proteinTargetG: 120);

      expect(breakdown.protein, 8);
      expect(breakdown.exercise, 13);
      expect(breakdown.logStreak, 9);
    });

    test('detects rebound risk from 5-day weight trend', () {
      final logs = [
        log(0, weight: 180),
        log(1, weight: 181),
        log(2, weight: 182),
        log(3, weight: 183),
        log(4, weight: 184),
      ];

      expect(
        service.hasReboundRisk(logs: logs, reboundThresholdLb: 3.0),
        isTrue,
      );
    });

    test('clears rebound alert after 3 consecutive decreases', () {
      final logs = [
        log(0, weight: 184),
        log(1, weight: 183),
        log(2, weight: 182),
        log(3, weight: 181),
      ];

      expect(service.shouldClearReboundAlert(logs), isTrue);
    });
  });
}
