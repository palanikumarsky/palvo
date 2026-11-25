#!/usr/bin/env bash
# Integration tests: the whole app on a device or emulator, on mock data.
# Needs a running emulator, a connected device, or a desktop target.
# Usage: scripts/test_integration.sh [-d DEVICE_ID] [extra flutter test args]
#        (list devices with: flutter devices)
source "$(dirname "$0")/_common.sh"
header "Flutter integration tests"
flutter test integration_test "$@"
ok "integration tests passed"
