import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../providers/auth_provider.dart';
import '../providers/onboarding_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/ag_widgets.dart';
import 'home_screen.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Text(
                'Keep the weight off for good.',
                style: TextStyle(
                  fontSize: 38,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.4,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Start with 14 days free. Build the habits before the off-ramp gets hard.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 24),
              _PlanCard(
                title: 'Annual',
                price: r'$69.99 / year',
                badge: 'BEST VALUE',
                selected: true,
              ),
              const SizedBox(height: 12),
              const _PlanCard(title: 'Monthly', price: r'$12.99 / month'),
              const SizedBox(height: 22),
              const _Feature('Habit Lock Score and rebound alerts'),
              const _Feature('Daily protein, water, hunger, weight tracking'),
              const _Feature('Progress charts and clinician-ready exports'),
              const SizedBox(height: 24),
              AGButton(
                label: _loading ? 'Starting...' : 'Start Free Trial',
                enabled: !_loading,
                onPressed: () => _startTrial(context),
              ),
              TextButton(
                onPressed: _loading ? null : () => _restore(context),
                child: const Center(child: Text('Restore purchase')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startTrial(BuildContext context) async {
    setState(() => _loading = true);
    try {
      if (ref.read(revenueCatAvailableProvider)) {
        final offerings = await Purchases.getOfferings();
        final package = offerings.current?.annual ??
            offerings.current?.availablePackages.firstOrNull;
        if (package != null) {
          await Purchases.purchase(PurchaseParams.package(package));
        }
        await _completeOnboarding('active');
      } else {
        await _completeOnboarding('trial');
      }
      if (context.mounted) _goHome(context);
    } catch (_) {
      await _completeOnboarding('trial');
      if (context.mounted) _goHome(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _restore(BuildContext context) async {
    setState(() => _loading = true);
    try {
      if (ref.read(revenueCatAvailableProvider)) {
        await Purchases.restorePurchases();
      }
      await _completeOnboarding('active');
      if (context.mounted) _goHome(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _completeOnboarding(String status) async {
    if (!ref.read(firebaseAvailableProvider)) return;
    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) return;
    final answers = ref.read(onboardingProvider).answers;
    await ref.read(onboardingServiceProvider).saveOnboarding(user.uid, answers);
    await ref.read(firestoreServiceProvider).setSubscriptionStatus(
          user.uid,
          status,
        );
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    this.badge,
    this.selected = false,
  });

  final String title;
  final String price;
  final String? badge;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AGCard(
      selected: selected,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(price, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                badge!,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
              ),
            ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.green, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
