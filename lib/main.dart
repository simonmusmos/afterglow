import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await _initializeFirebase();
  final revenueCatReady = await _initializeRevenueCat();
  runApp(
    ProviderScope(
      overrides: [
        firebaseAvailableProvider.overrideWithValue(firebaseReady),
        revenueCatAvailableProvider.overrideWithValue(revenueCatReady),
      ],
      child: const AfterGlowApp(),
    ),
  );
}

Future<bool> _initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool> _initializeRevenueCat() async {
  const appleKey = String.fromEnvironment('REVENUECAT_APPLE_API_KEY');
  const googleKey = String.fromEnvironment('REVENUECAT_GOOGLE_API_KEY');
  final key = switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => appleKey,
    TargetPlatform.android => googleKey,
    _ => '',
  };
  if (key.isEmpty) return false;
  try {
    await Purchases.configure(PurchasesConfiguration(key));
    return true;
  } catch (_) {
    return false;
  }
}

class AfterGlowApp extends StatelessWidget {
  const AfterGlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AfterGlow: Keep the Weight Off',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AppBoot(),
    );
  }
}

class AppBoot extends ConsumerWidget {
  const AppBoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(firebaseAvailableProvider)) {
      return const OnboardingScreen();
    }
    final authState = ref.watch(authStateProvider);
    return authState.when(
      loading: () => const _Splash(),
      error: (error, stackTrace) => const OnboardingScreen(),
      data: (user) {
        if (user == null) return const OnboardingScreen();
        final profile = ref.watch(userProfileProvider);
        return profile.when(
          // Keep OnboardingScreen alive during profile fetch so its state isn't
          // disposed mid-sign-in (which would swallow the _goPaywall() call).
          loading: () => const OnboardingScreen(),
          error: (error, stackTrace) => const OnboardingScreen(),
          data: (profile) {
            if (profile?.onboardingComplete ?? false) {
              return const HomeScreen();
            }
            return const OnboardingScreen();
          },
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
