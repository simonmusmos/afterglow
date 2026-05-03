import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/daily_log.dart';
import '../models/user_profile.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../services/habit_score_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ag_widgets.dart';
import 'checkin_screen.dart';
import 'progress_screen.dart';

// Teal for water pillar — one-off decorative, not a semantic color
const _waterColor = Color(0xFF0F766E);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _index = 0;
  bool _notificationsRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_notificationsRequested || !ref.read(firebaseAvailableProvider)) return;
    _notificationsRequested = true;
    NotificationService().initialize().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final logs =
        ref.watch(recentLogsProvider).valueOrNull ?? const <DailyLog>[];
    final body = switch (_index) {
      0 => _HomeTab(profile: profile, logs: logs),
      1 => ProgressScreen(profile: profile, logs: logs),
      2 => const _PlaceholderTab(title: 'Plan'),
      3 => const _PlaceholderTab(title: 'Compare'),
      _ => const _ProfileTab(),
    };
    return Scaffold(
      body: SafeArea(child: body),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CheckinScreen()),
              ),
              backgroundColor: AppColors.purple,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              label: const Text('Check in',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              icon: const Icon(Icons.add, size: 18),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.show_chart_rounded), label: 'Progress'),
          NavigationDestination(
              icon: Icon(Icons.route_rounded), label: 'Plan'),
          NavigationDestination(
              icon: Icon(Icons.compare_arrows_rounded), label: 'Compare'),
          NavigationDestination(
              icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.profile, required this.logs});

  final UserProfile? profile;
  final List<DailyLog> logs;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = logs
        .where((l) =>
            l.date.year == now.year &&
            l.date.month == now.month &&
            l.date.day == now.day)
        .firstOrNull;
    final score = profile?.habitLockScore ?? 0;
    final breakdown = const HabitScoreService().calculateBreakdown(
      logs: logs,
      proteinTargetG: profile?.proteinTargetG ?? 0,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
      children: [
        _buildHeader(now),
        if (profile?.reboundAlert ?? false) ...[
          const SizedBox(height: 14),
          AGAlert(
            title: 'Rebound trend detected',
            body: 'Your recent weight trend is above your threshold.',
            onTap: () {},
          ),
        ],
        const _Divider(),

        // ── Score ────────────────────────────────────────────────────────
        _ScoreSection(score: score, breakdown: breakdown),
        const _Divider(),

        // ── Today's metrics ──────────────────────────────────────────────
        _label('TODAY'),
        const SizedBox(height: 10),
        _TodayMetrics(today: today, profile: profile),

        const SizedBox(height: 16),

        // ── Plan strip ───────────────────────────────────────────────────
        _TimelineStrip(profile: profile),
        const _Divider(),

        // ── Daily habits ─────────────────────────────────────────────────
        _habitsHeader(today),
        const SizedBox(height: 2),
        _Task('Log protein', today?.proteinG != null),
        _Task('Drink 8 cups of water', (today?.waterCups ?? 0) >= 8),
        _Task('Track hunger', today?.hungerLevel != null),
        _Task('Log weight', today?.weightLb != null),
        _Task('Exercise', today?.exerciseCompleted ?? false),
      ],
    );
  }

  Widget _buildHeader(DateTime now) {
    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          greeting,
          style: GoogleFonts.lora(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const Spacer(),
        Text(
          DateFormat('EEE, MMM d').format(now),
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
        ),
      );

  Widget _habitsHeader(DailyLog? today) {
    final done = [
      today?.proteinG != null,
      (today?.waterCups ?? 0) >= 8,
      today?.hungerLevel != null,
      today?.weightLb != null,
      today?.exerciseCompleted ?? false,
    ].where((v) => v).length;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        _label('TODAY\'S HABITS'),
        const Spacer(),
        if (done > 0)
          Text(
            '$done of 5',
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

String _scoreStatus(int score) => switch (score) {
      >= 85 => 'Excellent week',
      >= 70 => 'Strong momentum',
      >= 50 => 'Building up',
      >= 30 => 'Keep going',
      _ => 'Start logging today',
    };

// ── Section divider ─────────────────────────────────────────────────────────

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => const Divider(
        height: 36,
        thickness: 0.5,
        color: AppColors.border,
      );
}

// ── Score section ────────────────────────────────────────────────────────────

class _ScoreSection extends StatelessWidget {
  const _ScoreSection({required this.score, required this.breakdown});

  final int score;
  final HabitScoreBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final scoreColor = score >= 80
        ? AppColors.green
        : score >= 50
            ? AppColors.amber
            : AppColors.red;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Score number + label
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                '$score',
                style: GoogleFonts.lora(
                  fontSize: 72,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                  letterSpacing: -2,
                  color: scoreColor,
                ),
              ),
              const SizedBox(height: 8),
              Container(width: 28, height: 1, color: AppColors.border),
              const SizedBox(height: 8),
              const Text(
                'HABIT\nLOCK',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _scoreStatus(score),
                style: TextStyle(
                  color: scoreColor.withValues(alpha: 0.8),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          // Thin vertical rule
          Container(width: 0.5, color: AppColors.border),
          const SizedBox(width: 20),
          // Pillar breakdown
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _PillarList(breakdown: breakdown),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillarList extends StatelessWidget {
  const _PillarList({required this.breakdown});

  final HabitScoreBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    const pillars = [
      ('Protein', AppColors.green, 20),
      ('Exercise', AppColors.blue, 20),
      ('No binge', AppColors.amber, 20),
      ('Streak', AppColors.purple, 20),
      ('Water', _waterColor, 10),
    ];
    final values = [
      breakdown.protein,
      breakdown.exercise,
      breakdown.noBinge,
      breakdown.logStreak,
      breakdown.water,
    ];

    return Column(
      children: List.generate(pillars.length, (i) {
        final (label, color, max) = pillars[i];
        final value = values[i];
        final fraction = max == 0 ? 0.0 : value / max;
        return Padding(
          padding: EdgeInsets.only(bottom: i < pillars.length - 1 ? 11 : 0),
          child: Row(
            children: [
              SizedBox(
                width: 54,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 4,
                    color: color,
                    backgroundColor: AppColors.surface2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 20,
                child: Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// ── Today metrics ────────────────────────────────────────────────────────────

class _TodayMetrics extends StatelessWidget {
  const _TodayMetrics({required this.today, required this.profile});

  final DailyLog? today;
  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final target = profile?.proteinTargetG ?? 0;
    final weightLogged = today?.weightLb != null;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Weight hero
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  today?.weightLb?.toStringAsFixed(1) ?? '—',
                  style: GoogleFonts.lora(
                    fontSize: 44,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                    letterSpacing: -1.5,
                    color: weightLogged
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
                if (weightLogged) ...[
                  const SizedBox(width: 6),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(
                      'lb',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                const Text(
                  'WEIGHT',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 0.5, color: AppColors.border),
          // Secondary metrics
          IntrinsicHeight(
            child: Row(
              children: [
                _MiniCell(
                  'PROTEIN',
                  today?.proteinG?.toString() ?? '—',
                  target > 0 ? '/${target}g' : 'g',
                ),
                _VDivider(),
                _MiniCell(
                  'WATER',
                  today?.waterCups?.toString() ?? '—',
                  'cups',
                ),
                _VDivider(),
                _MiniCell(
                  'HUNGER',
                  today?.hungerLevel?.toString() ?? '—',
                  '/ 5',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCell extends StatelessWidget {
  const _MiniCell(this.label, this.value, this.unit);

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final logged = value != '—';
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 8,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: logged ? AppColors.textPrimary : AppColors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (logged) ...[
                  const SizedBox(width: 3),
                  Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VDivider extends StatelessWidget {
  const _VDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 0.5, color: AppColors.border);
}

// ── Timeline strip ───────────────────────────────────────────────────────────

class _TimelineStrip extends StatelessWidget {
  const _TimelineStrip({required this.profile});

  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final start = profile?.planStartDate ?? now;
    final stop = profile?.stopDate ?? now.add(const Duration(days: 84));
    final total = stop.difference(start).inDays.clamp(1, 365);
    final elapsed = now.difference(start).inDays.clamp(0, total);
    final week = (elapsed / 7).floor() + 1;
    final phase = profile?.planPhase ?? 'taper';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Week $week  ·  Day ${elapsed + 1}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.purpleDim,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                phase.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.purpleLight,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: elapsed / total,
            minHeight: 3,
            color: AppColors.purple,
            backgroundColor: AppColors.surface2,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Text(DateFormat.MMMd().format(start),
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 10)),
            const Spacer(),
            Text(DateFormat.MMMd().format(stop),
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 10)),
          ],
        ),
      ],
    );
  }
}

// ── Task item ────────────────────────────────────────────────────────────────

class _Task extends StatelessWidget {
  const _Task(this.label, this.done);

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: done
            ? AppColors.green.withValues(alpha: 0.07)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: done
              ? AppColors.green.withValues(alpha: 0.2)
              : AppColors.border,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              done ? Icons.check_circle_rounded : Icons.circle_outlined,
              key: ValueKey(done),
              color: done ? AppColors.green : AppColors.border,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: done ? FontWeight.w400 : FontWeight.w500,
              color: done ? AppColors.textMuted : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stub tabs ─────────────────────────────────────────────────────────────────

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) =>
      Center(child: Text(title, style: const TextStyle(fontSize: 28)));
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profile',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          SizedBox(height: 12),
          Text('Privacy Policy',
              style: TextStyle(color: AppColors.purpleLight)),
        ],
      ),
    );
  }
}
