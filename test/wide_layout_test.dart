@Tags(['widget'])
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:palvo/app.dart';
import 'package:palvo/features/channel/presentation/chat_screen.dart';
import 'package:palvo/features/members/presentation/members_screen.dart';
import 'package:palvo/features/shell/presentation/wide_shell.dart';
import 'package:palvo/features/threads/presentation/thread_screen.dart';
import 'package:palvo/mock/mock_dependencies.dart';
import 'package:palvo/mock/repositories/mock_auth_repository.dart';

/// Lets the mock repositories' simulated latency pass.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  testWidgets('desktop width shows the sidebar layout', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      PalvoApp(
        deps: MockDependencies(
          authRepository: MockAuthRepository(delay: Duration.zero),
        ),
        minSplashDuration: const Duration(milliseconds: 100),
      ),
    );
    await _settle(tester);
    await tester.tap(find.text('Sign in'));
    await _settle(tester);

    // Sidebar beside the space's first channel, no bottom navigation.
    expect(find.byType(WideShell), findsOneWidget);
    expect(find.text('CHANNELS'), findsOneWidget);
    expect(find.text('# general'), findsOneWidget);
    expect(find.text('Home'), findsNothing);

    // Picking a channel shows it in the content pane.
    await tester.tap(find.text('night-shift'));
    await _settle(tester);
    expect(find.text('# night-shift'), findsOneWidget);

    // A thread docks beside the chat instead of replacing it.
    await tester.tap(find.text('3 replies'));
    await _settle(tester);
    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.byType(ThreadScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await _settle(tester);
    expect(find.byType(ThreadScreen), findsNothing);

    // Manage → Members replaces the chat.
    await tester.tap(find.text('Members'));
    await _settle(tester);
    expect(find.byType(MembersScreen), findsOneWidget);
    expect(find.byType(ChatScreen), findsNothing);
  });
}
