# Palvo

A Flutter client for Palvo, a team chat app where people join spaces and talk in channels, direct messages and threads.

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.8.1-0175C2?logo=dart)](https://dart.dev)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web-lightgrey)
[![CI](https://github.com/palanikumarsky/palvo/actions/workflows/ci.yml/badge.svg)](https://github.com/palanikumarsky/palvo/actions/workflows/ci.yml)
[![Build APK](https://github.com/palanikumarsky/palvo/actions/workflows/build-apk.yml/badge.svg)](https://github.com/palanikumarsky/palvo/actions/workflows/build-apk.yml)
[![QA Automation](https://github.com/palanikumarsky/palvo/actions/workflows/qa-automation.yml/badge.svg)](https://github.com/palanikumarsky/palvo/actions/workflows/qa-automation.yml)

<!-- TODO: add a license badge once a LICENSE file exists. -->

## Contents

- [Screenshots](#screenshots)
- [Features](#features)
- [Tech stack](#tech-stack)
- [Getting started](#getting-started)
- [Project structure](#project-structure)
- [Testing](#testing)
- [Building for release](#building-for-release)
- [Contributing](#contributing)
- [License](#license)

## Screenshots

| Sign in | Home | Channel chat | Thread |
| --- | --- | --- | --- |
| <img src="docs/screenshots/sign_in.png" alt="Sign in" width="200"> | <img src="docs/screenshots/home.png" alt="Home" width="200"> | <img src="docs/screenshots/chat.png" alt="Channel chat" width="200"> | <img src="docs/screenshots/thread.png" alt="Thread" width="200"> |

| Direct messages | Members | Profile (dark) |
| --- | --- | --- |
| <img src="docs/screenshots/dms.png" alt="Direct messages" width="200"> | <img src="docs/screenshots/members.png" alt="Members" width="200"> | <img src="docs/screenshots/profile_dark.png" alt="Profile" width="200"> |

## Features

- **Accounts:** sign up, sign in and sign out. The session is restored on launch and ends cleanly when the refresh token expires.
- **Spaces:** create a space, or join one with an invite code and wait for an admin to approve the request. Switch between spaces from the home screen.
- **Channels:** create channels and chat in them. Members who can't post in a channel see a read-only note instead of the composer.
- **Direct messages:** start a conversation with any member of a space. Unread counts show on the Messages tab.
- **Threads:** reply to a message in a thread, and follow or unfollow it. The Threads tab lists followed threads with unread badges.
- **Realtime:** new messages, thread replies, typing indicators and member approvals arrive live over Socket.IO. The app refetches after a reconnect so nothing is missed.
- **Member management (admins):** approve or decline join requests, change member roles, remove members, and create, share or revoke invite codes.
- **Theming:** System, Light and Dark themes. The choice is remembered across launches.
- **Mock mode:** runs fully offline on in-memory fixtures, with scenarios for a normal account, no spaces, a pending join request, and API errors.

## Tech stack

| Area             | Choice                                                                                                                                                                                         |
| ---------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Framework        | Flutter 3.50.1 (stable), Dart `^3.8.1`                                                                                                                                                         |
| State management | [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) (Blocs and Cubits), [`bloc_concurrency`](https://pub.dev/packages/bloc_concurrency), [`equatable`](https://pub.dev/packages/equatable) |
| Networking       | [`dio`](https://pub.dev/packages/dio) for REST, with an auth interceptor that refreshes tokens                                                                                                 |
| Realtime         | [`socket_io_client`](https://pub.dev/packages/socket_io_client), connected to the API's `/ws` endpoint                                                                                         |
| Storage          | [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) for tokens, [`shared_preferences`](https://pub.dev/packages/shared_preferences) for settings                       |
| UI               | Material Design, [`lucide_icons_flutter`](https://pub.dev/packages/lucide_icons_flutter), [`share_plus`](https://pub.dev/packages/share_plus) for sharing invite codes                         |
| Tooling          | `flutter_lints`, `flutter_launcher_icons`, `flutter_native_splash`                                                                                                                             |
| Backend          | palvo-api, a REST API under `/api/v1` plus Socket.IO, hosted on Render. <!-- TODO: link to the palvo-api repository. -->                                                                       |

## Getting started

### Prerequisites

- Flutter SDK 3.50.1 on the stable channel, the version CI uses. Flutter 3.47 or later is required: Material widgets come from the [`material_ui`](https://pub.dev/packages/material_ui) package (`import 'package:material_ui/material_ui.dart';`), not `package:flutter/material.dart`, which is deprecated.
- For Android: Android Studio with an Android SDK and JDK 17. The minimum supported Android version is API 23.
- For iOS: macOS with Xcode and CocoaPods. The deployment target is iOS 12.0.
- For web: Chrome, for `flutter run -d chrome`.

Check your setup:

```sh
flutter doctor
```

### Installation

```sh
git clone https://github.com/palanikumarsky/palvo.git
cd palvo
flutter pub get
```

The project does not use code generation, so you don't need to run `build_runner`.

### Configuration

The app reads its settings at build time through `--dart-define`. Copy the example file and edit it:

```sh
cp .env.example .env
```

| Variable        | Default      | Purpose                                                             |
| --------------- | ------------ | ------------------------------------------------------------------- |
| `API_BASE_URL`  | _(empty)_    | Server root, without `/api/v1` and without a trailing slash         |
| `USE_MOCKS`     | `true`       | `true` uses in-memory mock data, `false` uses the real API          |
| `MOCK_SCENARIO` | `happy_path` | Mock data set: `happy_path`, `no_space`, `pending_only` or `errors` |

`.env` is gitignored. Everything in it is compiled into the app binary, so use it only for configuration and never for secrets.

> **Note:** `USE_MOCKS` defaults to `true` in code. To run against the real API you must set `USE_MOCKS=false`.

The API runs on Render's free plan, so it sleeps when idle. The first request after a pause can take 30–60 seconds, and the sign-in screen tells the user the server is waking up when a request is slow.

### Running

Run against the API configured in `.env`:

```sh
flutter run --dart-define-from-file=.env
```

Run offline on mock data, optionally choosing a scenario:

```sh
flutter run --dart-define=USE_MOCKS=true
flutter run --dart-define=USE_MOCKS=true --dart-define=MOCK_SCENARIO=errors
```

The project has no build flavors.

## Project structure

```text
lib/
├── main.dart              # Entry point: storage, Dio and the auth repository (real or mock)
├── app.dart               # PalvoApp: providers, theme, and navigation driven by auth state
├── core/
│   ├── config/            # ApiConfig (base URL, timeouts)
│   ├── constants/         # UI strings and asset paths
│   ├── errors/            # AuthException, SpacesException
│   ├── network/           # Dio client and the token-refreshing auth interceptor
│   ├── realtime/          # Socket.IO connection and event stream
│   ├── storage/           # Secure token storage
│   ├── theme/             # Light and dark themes, palette, ThemeCubit
│   ├── utils/             # Validators, relative time, slugs, formatters
│   └── widgets/           # Shared widgets: buttons, fields, cards, bottom nav bar
├── features/              # One folder per feature: bloc/, data/, models/, presentation/, widgets/
│   ├── auth/              # Sign in and sign up, AuthBloc, auth repository
│   ├── splash/            # Animated launch screen
│   ├── shell/             # Main shell with the Home, Messages, Threads and You tabs
│   ├── home/              # Space home, channel list, create or join a space, new channel
│   ├── channel/           # Chat screen, message list, composer, typing indicator
│   ├── dms/               # Direct message list and the new message flow
│   ├── threads/           # Thread view and the followed-threads list
│   ├── members/           # Members, join requests and invite codes
│   └── profile/           # Profile, theme selector, and the spaces repository (REST + realtime)
└── mock/
    ├── fixtures/          # Sample users, spaces, channels and messages
    ├── repositories/      # In-memory versions of the auth and spaces repositories
    ├── scenarios/         # happy_path, no_space, pending_only, errors
    └── mock_config.dart   # Reads USE_MOCKS and MOCK_SCENARIO
```

## Testing

Tests live in [`test/`](test/) and are grouped by feature (`auth/`, `channel/`, `spaces/`, `threads/`, `theme/`). They cover blocs and cubits, the Dio repositories, realtime updates, and widgets. Each file is tagged with its type (`unit`, `bloc` or `widget`, declared in [`dart_test.yaml`](dart_test.yaml)), so a new test file needs a tag too:

```dart
@Tags(['unit'])
library;
```

Integration tests live in [`integration_test/`](integration_test/) and run the whole app, on mock data, on a device or emulator.

[`scripts/`](scripts/) runs each type on its own, or all of them in order:

| Script | Runs | Needs a device |
| --- | --- | --- |
| `scripts/test_unit.sh` | Unit tests | No |
| `scripts/test_bloc.sh` | Bloc and cubit tests | No |
| `scripts/test_widget.sh` | Widget tests | No |
| `scripts/test_integration.sh [-d DEVICE_ID]` | Integration tests | Yes |
| `scripts/test_automation.sh [--build] [FLOW.json ...]` | Automation framework flows from `qa_automation/flows/` | Android emulator |
| `scripts/test_all.sh [--no-device] [-d DEVICE_ID]` | All of the above in order, stopping at the first failure. Automation is skipped while `qa_automation/flows/` has no flows | Unless `--no-device` |

The automation script expects an `android-automation-framework` checkout two folders up (`../../android-automation-framework`) (or set `FRAMEWORK_DIR`). Run any script with `--help` for its options.

In CI, [`.github/workflows/qa-automation.yml`](.github/workflows/qa-automation.yml) runs the automation flows on an Android emulator for every pull request to `main`, nightly, and on demand from the Actions tab. Sign-in values for the flows come from the `FLOW_SECRETS` repository secret.

Run all tests in `test/` directly:

```sh
flutter test
```

Run one feature's tests, or tests with coverage:

```sh
flutter test test/auth
flutter test --coverage
```

Some widget tests depend on mock mode, which is on by default. CI runs the tests with `--dart-define-from-file=.env` before it switches the build to the real API.

## Building for release

### Android

```sh
flutter build apk --release --dart-define-from-file=.env
flutter build appbundle --release --dart-define-from-file=.env
```

Make sure `.env` sets `USE_MOCKS=false`, or the build will ship with mock data.

Release builds currently use Flutter's default debug signing, which is fine for demo installs but not for the Play Store. <!-- TODO: document release signing (key.properties) before publishing to Play. -->

### iOS

```sh
flutter build ipa --release --dart-define-from-file=.env
```

<!-- TODO: document iOS signing, the team ID and the distribution process. -->

### Web

```sh
flutter run -d chrome --dart-define-from-file=.env
flutter build web --release --dart-define-from-file=.env
```

The output in `build/web` is a static site. Pass `--base-href /<path>/` if it is not served from the domain root.

- Serve it over HTTPS (or `localhost`). Sign-in tokens are encrypted with the browser's Web Crypto API, which only works in a secure context.
- The API must allow the site's origin in its CORS settings, for both the REST API and the `/ws` socket, or every request will fail in the browser.

### CI

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) is the quality gate. It runs on every pull request to `main` and every push to `main`, and checks formatting (`dart format --set-exit-if-changed`), runs `flutter analyze --no-fatal-infos` (warnings and errors fail the build, infos such as new deprecations don't) and runs `flutter test --coverage`, uploading `coverage/lcov.info` as an artifact. Every workflow pins Flutter with `FLUTTER_VERSION`, so update all three together.

[`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) runs only when triggered manually from the Actions tab. It always builds `main`, runs `flutter analyze` and `flutter test`, builds a release APK against the API set in the `API_BASE_URL` repository variable, and publishes it as a GitHub Release tagged `build-<run number>`.

### Other platforms

Web is not built in CI. The project also contains `macos/`, `windows/` and `linux/` folders, but they are not tested or built in CI. <!-- TODO: confirm whether desktop is supported, and add its build commands if so. -->

## Contributing

1. Branch off `main`. Existing branches use names like `Feature_UI_redesign`. <!-- TODO: confirm the branch naming convention. -->
2. Write commit messages as short, sentence-case summaries in the imperative mood, for example `Add message threads with replies, follow and a Threads tab`.
3. Before opening a pull request, format the code, then analyze and test it:

   ```sh
   dart format .
   flutter analyze
   flutter test
   ```

4. Open a pull request against `main`.

Linting uses [`flutter_lints`](https://pub.dev/packages/flutter_lints), configured in [`analysis_options.yaml`](analysis_options.yaml).

## License

<!-- TODO: add a LICENSE file and name the license here. -->

No license has been chosen yet. Until one is added, all rights are reserved.

<!-- TODO: add a preferred contact address, or a link to the issue tracker. -->
