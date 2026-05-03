import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../providers/auth_provider.dart';
import '../../providers/onboarding_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/ag_widgets.dart';
import '../paywall_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();

  @override
  void initState() {
    super.initState();
    ref.listenManual(onboardingProvider.select((state) => state.step),
        (previous, next) {
      if (!_controller.hasClients) return;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(onboardingProvider).step;
    final notifier = ref.read(onboardingProvider.notifier);
    return Scaffold(
      // Keyboard insets handled per-step to avoid layout shifts during slide animation
      resizeToAvoidBottomInset: false,
      body: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.background),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: step < 8
                    ? _Progress(
                        step: step,
                        onBack: step > 0 ? notifier.back : null,
                      )
                    : _SignInHeader(onBack: notifier.back),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  allowImplicitScrolling: true,
                  children: const [
                    _WelcomeStep(),
                    _MedicationStep(),
                    _DoseStep(),
                    _DurationStep(),
                    _WeightStep(),
                    _StopDateStep(),
                    _FearsStep(),
                    _PlanRevealStep(),
                    _SignInStep(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScreenShell extends ConsumerWidget {
  const _ScreenShell({
    required this.child,
    required this.ctaLabel,
    required this.onCta,
    this.ctaEnabled = true,
  });

  final Widget child;
  final String ctaLabel;
  final VoidCallback onCta;
  final bool ctaEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          Expanded(child: child),
          AGButton(
            label: ctaLabel,
            enabled: ctaEnabled,
            onPressed: () {
              FocusScope.of(context).unfocus();
              onCta();
            },
          ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.step, this.onBack});

  final int step;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Always reserve space so the progress bar doesn't jump when back button appears
        GestureDetector(
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: AnimatedOpacity(
            opacity: onBack != null ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: step / 7,
              minHeight: 2,
              color: AppColors.purple,
              backgroundColor: AppColors.surface2,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '$step of 7',
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.text, {this.prelude});

  final String text;
  final String? prelude;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (prelude != null) ...[
          Text(
            prelude!.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
        ],
        Text(
          text,
          style: GoogleFonts.lora(
            fontSize: 32,
            height: 1.22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _WelcomeStep extends ConsumerWidget {
  const _WelcomeStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        // Watermark — intentional, not decorative noise
        Positioned(
          bottom: 80,
          left: -8,
          child: Text(
            'AFTER\nGLOW',
            style: TextStyle(
              fontSize: 108,
              fontWeight: FontWeight.w900,
              color: AppColors.purple.withValues(alpha: 0.045),
              height: 0.88,
              letterSpacing: -4,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(20),
              Text(
                'You did the\nhard part.\nNow keep it.',
                style: GoogleFonts.lora(
                  fontSize: 44,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.0,
                  color: AppColors.textPrimary,
                ),
              ),
              const Gap(16),
              const Text(
                'The only app built for life after GLP-1.',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                  height: 1.45,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const Gap(32),
              AGButton(
                label: 'Get Started',
                onPressed: () => ref.read(onboardingProvider.notifier).next(),
              ),
              const Gap(16),
              const Center(
                child: Text(
                  'Free 14-day trial · No card required',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
              const Gap(20),
              const Text(
                'AfterGlow provides tracking and education only — not medical advice.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MedicationStep extends ConsumerWidget {
  const _MedicationStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(onboardingProvider).answers;
    final notifier = ref.read(onboardingProvider.notifier);
    return _ScreenShell(
      ctaLabel: 'Continue',
      ctaEnabled: answers.medication != null,
      onCta: notifier.next,
      child: _ChoiceList(
        prelude: 'Your medication',
        question: 'Which GLP-1 are\nyou on?',
        options: const {
          'ozempic_wegovy': 'Ozempic / Wegovy',
          'mounjaro_zepbound': 'Mounjaro / Zepbound',
          'compounded': 'Compounded / Other',
        },
        selected: answers.medication,
        onTap: notifier.setMedication,
      ),
    );
  }
}

class _DoseStep extends ConsumerWidget {
  const _DoseStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dose = ref.watch(onboardingProvider).answers.currentDoseMg;
    final notifier = ref.read(onboardingProvider.notifier);
    final insight = dose == 2.4
        ? 'We recommend an 8-week taper conversation with your clinician before the off-ramp.'
        : dose == 1.0
        ? 'We recommend a 6-week taper conversation with your clinician before the off-ramp.'
        : dose != null
        ? 'We will tune your plan around your current dose and timing.'
        : null;
    return _ScreenShell(
      ctaLabel: 'Continue',
      ctaEnabled: dose != null,
      onCta: notifier.next,
      child: ListView(
        children: [
          const Gap(34),
          const _Question("What's your current dose?"),
          const Gap(24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final item in const [
                (0.25, '0.25mg'),
                (0.5, '0.5mg'),
                (1.0, '1.0mg'),
                (1.7, '1.7mg'),
                (2.4, '2.4mg'),
                (0.0, 'Not sure'),
              ])
                SizedBox(
                  width: (MediaQuery.sizeOf(context).width - 52) / 2,
                  child: AGCard(
                    selected: dose == item.$1,
                    onTap: () => notifier.setDose(item.$1),
                    child: Center(
                      child: Text(
                        item.$2,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Gap(18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: insight == null
                ? const SizedBox.shrink()
                : _Insight(text: insight, key: ValueKey(insight)),
          ),
        ],
      ),
    );
  }
}

class _DurationStep extends ConsumerWidget {
  const _DurationStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(onboardingProvider).answers;
    final notifier = ref.read(onboardingProvider.notifier);
    return _ScreenShell(
      ctaLabel: 'Continue',
      ctaEnabled: answers.durationCategory != null,
      onCta: notifier.next,
      child: _ChoiceList(
        prelude: 'How long',
        question: 'How long have you\nbeen on it?',
        options: const {
          'under_3': '<3 months',
          '3_to_12': '3-12 months',
          '1_to_2_years': '1-2 years',
          '2_plus_years': '2+ years',
        },
        selected: answers.durationCategory,
        onTap: notifier.setDuration,
      ),
    );
  }
}

class _WeightStep extends ConsumerStatefulWidget {
  const _WeightStep();

  @override
  ConsumerState<_WeightStep> createState() => _WeightStepState();
}

class _WeightStepState extends ConsumerState<_WeightStep> {
  final _current = TextEditingController();
  final _goal = TextEditingController();
  String _unit = 'lbs';

  @override
  void dispose() {
    _current.dispose();
    _goal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(onboardingProvider.notifier);
    final protein = ref
        .watch(onboardingProvider.notifier)
        .proteinTargetPreview();
    final keyboardBottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      // Track keyboard height manually — scaffold resizeToAvoidBottomInset is off
      // so the Continue button slides up above the keyboard without layout jank.
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + keyboardBottom),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                const Gap(34),
                const _Question("Let's set your weight goals"),
                const Gap(22),
                _WeightField(
                  label: 'Current weight',
                  controller: _current,
                  unit: _unit,
                  onChanged: _sync,
                ),
                const Gap(14),
                _WeightField(
                  label: 'Goal weight',
                  controller: _goal,
                  unit: _unit,
                  onChanged: _sync,
                ),
                const Gap(12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _toggleUnit,
                    child: Text('Switch to ${_unit == 'lbs' ? 'kg' : 'lbs'}'),
                  ),
                ),
                if (protein > 0) ...[
                  const Gap(12),
                  _Insight(
                      text: 'Your starting protein target is $protein g/day.'),
                ],
                const Gap(8),
                TextButton(
                  onPressed: () {
                    _current.clear();
                    _goal.clear();
                    notifier.setWeights(clear: true);
                    FocusScope.of(context).unfocus();
                    notifier.next();
                  },
                  child: const Text("I'll set this later"),
                ),
              ],
            ),
          ),
          AGButton(
            label: 'Continue',
            onPressed: () {
              FocusScope.of(context).unfocus();
              notifier.next();
            },
          ),
        ],
      ),
    );
  }

  void _sync(String _) {
    final current = _parseLb(_current.text);
    final goal = _parseLb(_goal.text);
    ref
        .read(onboardingProvider.notifier)
        .setWeights(
          currentWeightLb: current,
          goalWeightLb: goal,
          unitPreference: _unit,
        );
  }

  double? _parseLb(String value) {
    final parsed = double.tryParse(value);
    if (parsed == null) return null;
    return _unit == 'kg' ? parsed * 2.2046226218 : parsed;
  }

  void _toggleUnit() {
    setState(() {
      final toKg = _unit == 'lbs';
      _unit = toKg ? 'kg' : 'lbs';
      for (final controller in [_current, _goal]) {
        final value = double.tryParse(controller.text);
        if (value == null) continue;
        final converted = toKg ? value / 2.2046226218 : value * 2.2046226218;
        controller.text = converted.toStringAsFixed(1);
      }
    });
    _sync('');
  }
}

class _StopDateStep extends ConsumerWidget {
  const _StopDateStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final stopDate = notifier.stopDatePreview();
    const options = {
      '3_months': 'In about 3 months',
      '1_2_months': 'In 1-2 months',
      'already_stopped': 'I already stopped',
    };
    return _ScreenShell(
      ctaLabel: 'Continue',
      ctaEnabled: state.answers.stopTimeline != null,
      onCta: notifier.next,
      child: ListView(
        children: [
          const Gap(34),
          const _Question(
            'When do you want\nto stop?',
            prelude: 'Your timeline',
          ),
          const Gap(28),
          for (final option in options.entries) ...[
            _ChoiceItem(
              label: option.value,
              selected: state.answers.stopTimeline == option.key,
              onTap: () => notifier.setStopTimeline(option.key),
            ),
            const Gap(10),
          ],
          if (stopDate != null) ...[
            const Gap(8),
            _Insight(
              text:
                  'Your target stop date is ${DateFormat.yMMMd().format(stopDate)}.',
            ),
          ],
        ],
      ),
    );
  }
}

class _FearsStep extends ConsumerWidget {
  const _FearsStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fears = ref.watch(onboardingProvider).answers.fears;
    final notifier = ref.read(onboardingProvider.notifier);
    const options = {
      'regain_weight': 'Regaining weight',
      'hunger_return': 'Hunger coming back',
      'muscle_loss': 'Losing muscle',
      'motivation': 'Motivation dropping',
      'sleep_energy': 'Sleep and energy',
      'nutrition_confusion': 'Nutrition confusion',
    };
    return _ScreenShell(
      ctaLabel: 'Continue',
      ctaEnabled: fears.isNotEmpty,
      onCta: notifier.next,
      child: ListView(
        children: [
          const Gap(34),
          const _Question('What worries you most?'),
          const Gap(24),
          for (final option in options.entries) ...[
            _FearCard(
              label: option.value,
              selected: fears.contains(option.key),
              onTap: () => notifier.toggleFear(option.key),
            ),
            const Gap(12),
          ],
          AnimatedOpacity(
            opacity: fears.isEmpty ? 0 : 1,
            duration: const Duration(milliseconds: 180),
            child: Text(
              '${fears.length} selected - we\'ll focus on these',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanRevealStep extends ConsumerWidget {
  const _PlanRevealStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answers = ref.watch(onboardingProvider).answers;
    final service = ref.watch(onboardingServiceProvider);
    final profile = service.buildUserProfile('preview', answers);
    return _ScreenShell(
      ctaLabel: 'Start My Plan',
      onCta: () {
        if (ref.read(firebaseAvailableProvider)) {
          ref.read(onboardingProvider.notifier).next();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PaywallScreen()),
          );
        }
      },
      child: ListView(
        children: [
          const Gap(42),
          Text.rich(
            TextSpan(
              text: 'Your plan\nis ',
              style: GoogleFonts.lora(
                fontSize: 42,
                height: 1.05,
                fontWeight: FontWeight.w700,
                letterSpacing: -1.0,
                color: AppColors.textPrimary,
              ),
              children: [
                TextSpan(
                  text: 'ready.',
                  style: GoogleFonts.lora(
                    color: AppColors.purpleLight,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Gap(28),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                _PlanFact(
                  label: 'Plan length',
                  value: '${profile.planWeeks} weeks',
                  color: AppColors.purpleLight,
                ),
                const Divider(
                  height: 1,
                  thickness: 0.5,
                  color: AppColors.border,
                ),
                _PlanFact(
                  label: 'Stop date',
                  value: DateFormat.yMMMd().format(profile.stopDate),
                  color: AppColors.purpleLight,
                ),
                const Divider(
                  height: 1,
                  thickness: 0.5,
                  color: AppColors.border,
                ),
                _PlanFact(
                  label: 'Daily protein',
                  value: '${profile.proteinTargetG} g',
                  color: AppColors.green,
                ),
                const Divider(
                  height: 1,
                  thickness: 0.5,
                  color: AppColors.border,
                ),
                _PlanFact(
                  label: 'Rebound threshold',
                  value: '+3.0 lb',
                  color: AppColors.amber,
                ),
              ],
            ),
          ),
          const Gap(24),
          const Text(
            'FOCUS AREAS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 1.2,
            ),
          ),
          const Gap(12),
          const _GoalRow(color: AppColors.green, label: 'Hit protein target'),
          const _GoalRow(color: AppColors.blue, label: 'Log water daily'),
          const _GoalRow(color: AppColors.amber, label: 'Track hunger early'),
          const _GoalRow(
            color: AppColors.purple,
            label: 'Keep movement steady',
          ),
          const _GoalRow(color: AppColors.red, label: 'Catch rebound quickly'),
        ],
      ),
    );
  }
}

class _PlanFact extends StatelessWidget {
  const _PlanFact({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceList extends StatelessWidget {
  const _ChoiceList({
    required this.question,
    required this.options,
    required this.selected,
    required this.onTap,
    this.prelude,
  });

  final String question;
  final Map<String, String> options;
  final String? selected;
  final ValueChanged<String> onTap;
  final String? prelude;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const Gap(34),
        _Question(question, prelude: prelude),
        const Gap(28),
        for (final option in options.entries) ...[
          _ChoiceItem(
            label: option.value,
            selected: selected == option.key,
            onTap: () => onTap(option.key),
          ),
          const Gap(10),
        ],
      ],
    );
  }
}

class _ChoiceItem extends StatelessWidget {
  const _ChoiceItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.purple.withValues(alpha: 0.06)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.purple : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.purple : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.purple : AppColors.textMuted,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Insight extends StatelessWidget {
  const _Insight({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: const BoxDecoration(
        border: Border(left: BorderSide(color: AppColors.purple, width: 2)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.purpleLight,
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }
}

class _WeightField extends StatelessWidget {
  const _WeightField({
    required this.label,
    required this.controller,
    required this.unit,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String unit;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label, suffixText: unit),
    );
  }
}

class _FearCard extends StatelessWidget {
  const _FearCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.purple.withValues(alpha: 0.12)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.purple : AppColors.border,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: selected ? AppColors.purple : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.purple : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sign-in header (replaces progress bar on step 8) ───────────────────────

class _SignInHeader extends StatelessWidget {
  const _SignInHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          behavior: HitTestBehavior.opaque,
          child: const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: AppColors.textMuted,
            ),
          ),
        ),
        const Expanded(
          child: Text(
            'Create your account',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Sign-in step ─────────────────────────────────────────────────────────────

class _SignInStep extends ConsumerStatefulWidget {
  const _SignInStep();

  @override
  ConsumerState<_SignInStep> createState() => _SignInStepState();
}

class _SignInStepState extends ConsumerState<_SignInStep> {
  bool _loading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Text(
            'Save your\nplan.',
            style: GoogleFonts.lora(
              fontSize: 42,
              height: 1.08,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.0,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Sign in to keep your data and progress safe across devices.',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const Spacer(),
          if (_error != null) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                color: AppColors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.red, fontSize: 13),
              ),
            ),
          ],
          _SocialButton(
            label: 'Continue with Apple',
            dark: true,
            onPressed: _loading ? null : _signInWithApple,
            icon: SvgPicture.asset(
              'assets/icons/apple.svg',
              width: 18,
              height: 18,
              colorFilter:
                  const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ),
          const SizedBox(height: 12),
          _SocialButton(
            label: 'Continue with Google',
            onPressed: _loading ? null : _signInWithGoogle,
            icon: SvgPicture.asset(
              'assets/icons/google.svg',
              width: 20,
              height: 20,
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: _loading ? null : _goPaywall,
              child: const Text(
                'Skip for now',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signInWithApple() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).signInWithApple();
      if (mounted) _goPaywall();
    } on SignInWithAppleAuthorizationException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          // Cancelled by user — no error message needed
          if (e.code != AuthorizationErrorCode.canceled) {
            _error = 'Apple sign-in failed. Please try again.';
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Apple sign-in failed. Please try again.';
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
      if (mounted) _goPaywall();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          if (e.code != 'google-sign-in-cancelled') {
            _error = 'Google sign-in failed. Please try again.';
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Google sign-in failed. Please try again.';
        });
      }
    }
  }

  void _goPaywall() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PaywallScreen()),
    );
  }
}

// Shared social sign-in button — matches AGButton's font exactly.
class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.onPressed,
    required this.icon,
    this.dark = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : AppColors.textPrimary;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: dark ? Colors.black : AppColors.surface,
          foregroundColor: fg,
          shadowColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: dark
                ? BorderSide.none
                : const BorderSide(color: AppColors.border),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const Gap(14),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
