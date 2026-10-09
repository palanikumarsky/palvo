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
);
