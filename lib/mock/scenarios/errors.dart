import 'package:palvo/mock/fixtures/spaces.dart';
import 'package:palvo/mock/mock_config.dart';

/// Every call fails, to check the error states.
// TODO: add "429 on send" and "expired invite" once those features exist.
const errors = MockScenario(
  name: 'errors',
  spaces: mockSpaces,
  signInError: 'Invalid email or password',
  signUpError: 'This setup code has expired',
  spacesError: "Couldn't load your spaces",
  createSpaceError: 'A space with this name already exists',
  inviteError: 'This invite code has expired',
  membersError: "Couldn't load members",
  createChannelError: "Couldn't create the channel",
  directMessagesError: "Couldn't load your messages",
  messagesError: "Couldn't load messages",
  sendMessageError: "Message not sent. Check your connection.",
);
