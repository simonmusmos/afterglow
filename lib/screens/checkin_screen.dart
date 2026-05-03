import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/daily_log.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../services/habit_score_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ag_widgets.dart';

class CheckinScreen extends ConsumerStatefulWidget {
  const CheckinScreen({super.key});

  @override
  ConsumerState<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends ConsumerState<CheckinScreen> {
  final _weight = TextEditingController();
  final _protein = TextEditingController();
  final _water = TextEditingController();
  final _notes = TextEditingController();
  int? _hunger;
  bool _exercise = false;
  bool _saving = false;

  static const _hungerLabels = {
    1: 'No hunger',
    2: 'Mild',
    3: 'Moderate',
    4: 'Strong',
    5: 'Intense cravings',
  };

  @override
  void dispose() {
    _weight.dispose();
    _protein.dispose();
    _water.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Check-in')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _FormSection(
            label: 'Measurements',
            children: [
              TextField(
                controller: _weight,
                decoration: const InputDecoration(
                    labelText: 'Weight', suffixText: 'lb'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _protein,
                decoration: const InputDecoration(
                    labelText: 'Protein', suffixText: 'g'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _water,
                decoration: const InputDecoration(
                    labelText: 'Water', suffixText: 'cups'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _FormSection(
            label: 'How do you feel?',
            children: [
              const Text('Hunger level',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 1; i <= 5; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i < 5 ? 8 : 0),
                        child: AGCard(
                          selected: _hunger == i,
                          onTap: () => setState(() => _hunger = i),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Center(
                            child: Text(
                              '$i',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 160),
                child: _hunger == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 140),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _hungerLabels[_hunger!] ?? '',
                              key: ValueKey(_hunger),
                              style: TextStyle(
                                color: _hungerColor(_hunger!),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 4),
              SwitchListTile.adaptive(
                value: _exercise,
                onChanged: (value) => setState(() => _exercise = value),
                title: const Text('Exercise completed',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                activeThumbColor: AppColors.green,
                activeTrackColor: AppColors.green.withValues(alpha: 0.3),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _FormSection(
            label: 'Notes',
            children: [
              TextField(
                controller: _notes,
                decoration: const InputDecoration(
                  labelText: 'How was your day?',
                  alignLabelWithHint: true,
                ),
                minLines: 3,
                maxLines: 5,
              ),
            ],
          ),
          const SizedBox(height: 28),
          AGButton(
            label: _saving ? 'Saving…' : 'Save Check-in',
            enabled: !_saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }

  Color _hungerColor(int level) => switch (level) {
        1 || 2 => AppColors.green,
        3 => AppColors.amber,
        _ => AppColors.red,
      };

  Future<void> _save() async {
    final user = ref.read(authServiceProvider).currentUser;
    if (!ref.read(firebaseAvailableProvider) || user == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    final log = DailyLog(
      date: DateTime(now.year, now.month, now.day),
      weightLb: double.tryParse(_weight.text),
      proteinG: int.tryParse(_protein.text),
      waterCups: int.tryParse(_water.text),
      hungerLevel: _hunger,
      exerciseCompleted: _exercise,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      createdAt: now,
    );
    final firestore = ref.read(firestoreServiceProvider);
    await firestore.upsertDailyLog(user.uid, log);
    final profile = ref.read(userProfileProvider).valueOrNull;
    final logs = await firestore.getRecentLogs(user.uid, limit: 7);
    final scorer = const HabitScoreService();
    final score = scorer.calculateScore(
      logs: [log, ...logs],
      proteinTargetG: profile?.proteinTargetG ?? 0,
    );
    await firestore.updateHabitScore(user.uid, score);
    final allLogs = await firestore.getRecentLogs(user.uid, limit: 10);
    if (scorer.hasReboundRisk(
      logs: [log, ...allLogs],
      reboundThresholdLb: profile?.reboundThresholdLb ?? 3.0,
    )) {
      await firestore.setReboundAlert(user.uid, true);
    } else if (scorer.shouldClearReboundAlert([log, ...allLogs])) {
      await firestore.setReboundAlert(user.uid, false);
    }
    if (mounted) Navigator.of(context).pop();
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 10),
        ...children,
      ],
    );
  }
}
