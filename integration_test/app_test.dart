import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:palvo/app.dart';
import 'package:palvo/core/constants/app_constants.dart';
import 'package:palvo/features/auth/presentation/signin_screen.dart';
import 'package:palvo/features/profile/presentation/profile_screen.dart';
import 'package:palvo/features/shell/presentation/main_shell.dart';
import 'package:palvo/mock/mock_dependencies.dart';

/// Runs the whole app on a real device or emulator, against the mock
/// repositories (no network). Unlike the widget tests, the mocks keep their
/// simulated latency and time passes for real.
///
///   scripts/test_integration.sh            # first connected device
///   scripts/test_integration.sh -d DEVICE_ID   # a specific device
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign in, open the You tab, sign out', (tester) async {
    await tester.pumpWidget(PalvoApp(deps: MockDependencies()));

    // Splash, then sign in. The form is prefilled in mock mode.
    await _pumpUntilFound(tester, find.byType(SignInScreen));
    await tester.tap(find.text('Sign in'));
    await _pumpUntilFound(tester, find.byType(MainShell));
    expect(find.byType(SignInScreen), findsNothing);

    // Profile tab.
    await tester.tap(find.text(AppConstants.you));
    await _pumpUntilFound(tester, find.byType(ProfileScreen));

    // Sign out returns to the sign-in screen.
    final signOut = find.text(AppConstants.signOut);
    await tester.ensureVisible(signOut);
    await tester.tap(signOut);
    await _pumpUntilFound(tester, find.byType(SignInScreen));
    expect(find.byType(MainShell), findsNothing);
  });
}

/// Pumps frames until [finder] matches, so real timers (splash delay, mock
/// latency) can run. Fails after [timeout].
Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      await tester.pumpAndSettle();
      return;
    }
  }
  throw TestFailure('Timed out after $timeout waiting for $finder');
}
