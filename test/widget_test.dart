import 'package:afterglow/main.dart';
import 'package:afterglow/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('shows onboarding when Firebase is unavailable', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firebaseAvailableProvider.overrideWithValue(false),
        ],
        child: const AfterGlowApp(),
      ),
    );

    expect(find.text('You did the hard part. Now keep it.'), findsOneWidget);
  });
}
