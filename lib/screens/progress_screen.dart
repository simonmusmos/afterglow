import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/daily_log.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/ag_widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    this.profile,
    this.logs = const [],
  });

  final UserProfile? profile;
  final List<DailyLog> logs;

  @override
  Widget build(BuildContext context) {
    final points = logs
        .where((log) => log.weightLb != null)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final latestWeight = points.isNotEmpty ? points.last.weightLb : null;
    final firstWeight = points.isNotEmpty ? points.first.weightLb : null;
    final delta = (latestWeight != null && firstWeight != null)
        ? latestWeight - firstWeight
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        const AGSectionHeader('Progress'),
        const SizedBox(height: 16),
        if (points.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  label: 'Latest',
                  value: '${latestWeight!.toStringAsFixed(1)} lb',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  label: 'Change',
                  value: delta == null
                      ? '--'
                      : '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} lb',
                  valueColor:
                      delta == null || delta > 0 ? AppColors.amber : AppColors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatBox(
                  label: 'Days logged',
                  value: '${points.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        AGCard(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
          child: SizedBox(
            height: 220,
            child: points.length < 2
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.show_chart_rounded,
                            size: 40,
                            color: AppColors.textMuted.withValues(alpha: 0.5)),
                        const SizedBox(height: 10),
                        const Text(
                          'Log weight on at least 2 days\nto see your trend.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.textSecondary, height: 1.5),
                        ),
                      ],
                    ),
                  )
                : LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: _chartInterval(points),
                        getDrawingHorizontalLine: (_) => const FlLine(
                          color: AppColors.border,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 42,
                            getTitlesWidget: (value, meta) => Text(
                              value.toStringAsFixed(0),
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 10),
                            ),
                          ),
                        ),
                        bottomTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          curveSmoothness: 0.35,
                          barWidth: 3,
                          color: AppColors.purple,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, bar, index) =>
                                FlDotCirclePainter(
                              radius: 3,
                              color: AppColors.purple,
                              strokeWidth: 0,
                            ),
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.purple.withValues(alpha: 0.18),
                                AppColors.purple.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                          spots: [
                            for (var i = 0; i < points.length; i++)
                              FlSpot(i.toDouble(), points[i].weightLb!),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        AGCard(
          color: AppColors.amber.withValues(alpha: 0.08),
          borderColor: AppColors.amber.withValues(alpha: 0.28),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.trending_up_rounded,
                    color: AppColors.amber, size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Rebound threshold: +${(profile?.reboundThresholdLb ?? 3.0).toStringAsFixed(1)} lb over projected 5-day trend.',
                  style: const TextStyle(
                      color: AppColors.amber, fontSize: 13, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  double _chartInterval(List<DailyLog> points) {
    final weights = points.map((p) => p.weightLb!).toList();
    final min = weights.reduce((a, b) => a < b ? a : b);
    final max = weights.reduce((a, b) => a > b ? a : b);
    final range = (max - min).clamp(1.0, double.infinity);
    return (range / 4).ceilToDouble().clamp(1.0, 50.0);
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return AGCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
