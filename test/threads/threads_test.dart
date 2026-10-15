import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:palvo/features/profile/data/spaces_repository.dart';
import 'package:palvo/features/threads/bloc/threads_cubit.dart';
import 'package:palvo/features/threads/presentation/thread_screen.dart';
import 'package:palvo/features/threads/presentation/threads_screen.dart';
import 'package:palvo/mock/repositories/mock_spaces_repository.dart';
import 'package:palvo/mock/scenarios/happy_path.dart';

/// [screen] with a mock repository and a [ThreadsCubit], as in the shell.
Future<(MockSpacesRepository, ThreadsCubit)> _pump(
  WidgetTester tester,
  Widget screen,
) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final repository = MockSpacesRepository(
    scenario: happyPath,
    delay: Duration.zero,
  );
  final threads = ThreadsCubit(repository);
  addTearDown(threads.close);
  await tester.pumpWidget(
    RepositoryProvider<SpacesRepository>.value(
      value: repository,
      child: BlocProvider.value(
        value: threads,
        child: MaterialApp(home: screen),
      ),
    ),
  );
  // Not awaited: the mock's delays only pass as the test pumps.
  threads.load();
  await tester.pumpAndSettle();
  return (repository, threads);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('the Threads tab lists followed threads with unread replies', (
    tester,
  ) async {
    final (_, threads) = await _pump(tester, const ThreadsScreen());

    expect(find.text('# night-shift'), findsOneWidget);
    expect(find.textContaining('October shift roster'), findsOneWidget);
    // Karthik's and Anita's replies came after Ravi's.
    expect(threads.state.unreadThreads, 1);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('opening a thread reads it; replying adds the reply', (
    tester,
  ) async {
    final (repository, threads) = await _pump(
      tester,
      const ThreadScreen(
        spaceId: '7375712d-1ac3-433a-ba4c-03d6e682e782',
        conversationId: 'c3',
        parentId: 'c3-1',
        conversationLabel: '# night-shift',
      ),
    );

    expect(find.textContaining('October shift roster'), findsOneWidget);
    expect(find.text('3 replies'), findsOneWidget);
    expect(find.text('Following'), findsOneWidget);
    expect(threads.state.unreadThreads, 0);

    await tester.enterText(find.byType(TextField), 'Count me in for Sunday');
    await tester.pump(); // Enables the send button.
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ListView),
        matching: find.text('Count me in for Sunday'),
      ),
      findsOneWidget,
    );
    expect(find.text('4 replies'), findsOneWidget);
    final messages = repository.getMessages(
      '7375712d-1ac3-433a-ba4c-03d6e682e782',
      'c3',
    );
    await tester.pumpAndSettle();
    final parent = (await messages).messages.firstWhere((m) => m.id == 'c3-1');
    expect(parent.replyCount, 4);

    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(find.text('Follow'), findsOneWidget);
    expect(threads.state.threads, isEmpty);
  });
}
