import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:palvo/app.dart';
import 'package:palvo/core/network/dio_client.dart';
import 'package:palvo/features/auth/presentation/signin_screen.dart';
import 'package:palvo/features/shell/presentation/main_shell.dart';
import 'package:palvo/features/splash/presentation/splash_screen.dart';
import 'package:palvo/mock/repositories/mock_auth_repository.dart';
import 'package:palvo/mock/scenarios/errors.dart';

Future<void> _pumpApp(WidgetTester tester, MockAuthRepository repo) {
  // Phone-sized, so the whole sign-in form fits.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    PalvoApp(
      dio: DioClient.create(),
      authRepository: repo,
      minSplashDuration: const Duration(milliseconds: 100),
    ),
  );
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('splash → sign in → main shell', (tester) async {
    await _pumpApp(tester, MockAuthRepository(delay: Duration.zero));
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);

    // Prefilled with a fixture account in mock mode.
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });

  testWidgets('rate limit shows the box and disables the button', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      MockAuthRepository(scenario: errors, delay: Duration.zero),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In'));
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump(const Duration(milliseconds: 10));
    expect(
      find.text('Too many attempts. Try again in 10 seconds.'),
      findsOneWidget,
    );
    final button = find.ancestor(
      of: find.text('Sign In'),
      matching: find.byType(TextButton),
    );
    expect(tester.widget<TextButton>(button).onPressed, isNull);

    await tester.pump(const Duration(seconds: 10));
    expect(find.textContaining('Too many attempts'), findsNothing);
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);
  });
}
