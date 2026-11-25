@Tags(['unit'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:palvo/features/channel/models/channel_message.dart';

ChannelMessage _msg(String author, DateTime sentAt, {bool pending = false}) =>
    ChannelMessage(
      id: '$author-${sentAt.microsecondsSinceEpoch}',
      authorId: author,
      authorName: author,
      text: 'hi',
      sentAt: sentAt,
      pending: pending,
    );

void main() {
  final t = DateTime(2026, 10, 16, 0, 7, 5);

  test('same author in the same minute continues the group', () {
    final next = _msg('sam', t.add(const Duration(seconds: 40)));
    expect(next.continuesFrom(_msg('sam', t)), isTrue);
  });

  test('a new minute starts a new group', () {
    final next = _msg('sam', DateTime(2026, 10, 16, 0, 8, 1));
    expect(next.continuesFrom(_msg('sam', t)), isFalse);
  });

  test('a different author starts a new group', () {
    expect(_msg('pk', t).continuesFrom(_msg('sam', t)), isFalse);
  });

  test('the same clock time on another day starts a new group', () {
    final next = _msg('sam', t.add(const Duration(days: 1)));
    expect(next.continuesFrom(_msg('sam', t)), isFalse);
  });

  test('the first message and messages still sending keep their header', () {
    expect(_msg('sam', t).continuesFrom(null), isFalse);
    expect(
      _msg('sam', t, pending: true).continuesFrom(_msg('sam', t)),
      isFalse,
    );
  });
}
