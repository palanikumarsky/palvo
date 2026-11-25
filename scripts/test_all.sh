#!/usr/bin/env bash
# Run every test type in order, stopping at the first failure:
#   unit → bloc → widget → integration → automation framework
#
# Usage: scripts/test_all.sh [--no-device] [-d DEVICE_ID]
#   --no-device   only the tests that need no device (unit, bloc, widget)
#   -d DEVICE_ID  device for the integration tests (see: flutter devices)
source "$(dirname "$0")/_common.sh"
SCRIPTS="$REPO_ROOT/scripts"

no_device=false
device_args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-device) no_device=true ;;
    -d) [[ $# -ge 2 ]] || die "-d needs a device id"; device_args=(-d "$2"); shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown option: $1 (see --help)" ;;
  esac
  shift
done

# A test file without @Tags would be skipped by every script below.
untagged=$(grep -L '^@Tags(' $(find test -name '*_test.dart') || true)
[[ -z "$untagged" ]] || die "Add @Tags(['unit'|'bloc'|'widget']) to: $untagged"

"$SCRIPTS/test_unit.sh"
"$SCRIPTS/test_bloc.sh"
"$SCRIPTS/test_widget.sh"

if $no_device; then
  ok "unit, bloc and widget tests passed (device tests skipped)"
  exit 0
fi

"$SCRIPTS/test_integration.sh" ${device_args[@]+"${device_args[@]}"}

# Automation flows are optional: skip (don't fail) until some exist.
if compgen -G "$REPO_ROOT/qa_automation/flows/*.json" > /dev/null; then
  "$SCRIPTS/test_automation.sh"
  ok "all tests passed"
else
  header "Automation framework tests"
  echo "Skipped: no flows in qa_automation/flows/"
  ok "all tests passed (automation skipped)"
fi
