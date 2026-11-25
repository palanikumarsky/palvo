#!/usr/bin/env bash
# Automation framework tests: run qa_automation/flows/*.json against the
# release APK with the Android automation framework (emulator + Appium).
#
# Usage: scripts/test_automation.sh [--build] [FLOW.json ...]
#   --build   rebuild the release APK first (it is always built if missing)
#   FLOW      flow files to run (default: every qa_automation/flows/*.json)
#
# Settings (environment variables):
#   FRAMEWORK_DIR  framework checkout (default: ../../android-automation-framework)
#   APK            APK under test (default: build/app/outputs/flutter-apk/app-release.apk)
#   FLOW_SECRETS   values for ${NAME} placeholders (default: qa_automation/flow_secrets.env;
#                  skipped if missing, then environment variables are used)
#   PYTHON         interpreter (default: the framework's .venv, else python3)
#   FRAMEWORK_ARGS extra main.py options, e.g. "--headless --avd Pixel_7_API_34"
source "$(dirname "$0")/_common.sh"

FRAMEWORK_DIR="${FRAMEWORK_DIR:-$REPO_ROOT/../../android-automation-framework}"
APK="${APK:-$REPO_ROOT/build/app/outputs/flutter-apk/app-release.apk}"
FLOW_SECRETS="${FLOW_SECRETS:-$REPO_ROOT/qa_automation/flow_secrets.env}"

build=false
flows=()
for arg in "$@"; do
  case "$arg" in
    --build) build=true ;;
    -h|--help) usage; exit 0 ;;
    -*) die "Unknown option: $arg (see --help)" ;;
    *) flows+=("$(cd "$(dirname "$arg")" && pwd)/$(basename "$arg")") ;;
  esac
done
if [[ ${#flows[@]} -eq 0 ]]; then
  shopt -s nullglob
  flows=("$REPO_ROOT"/qa_automation/flows/*.json)
  [[ ${#flows[@]} -gt 0 ]] || die "No flows in qa_automation/flows/"
fi

[[ -f "$FRAMEWORK_DIR/main.py" ]] || die "Framework not found at $FRAMEWORK_DIR (set FRAMEWORK_DIR)"
FRAMEWORK_DIR="$(cd "$FRAMEWORK_DIR" && pwd)"
if [[ -z "${PYTHON:-}" ]]; then
  if [[ -x "$FRAMEWORK_DIR/.venv/bin/python" ]]; then PYTHON="$FRAMEWORK_DIR/.venv/bin/python"; else PYTHON=python3; fi
fi

if $build || [[ ! -f "$APK" ]]; then
  header "Building release APK"
  build_args=(--release)
  [[ -f "$REPO_ROOT/.env" ]] && build_args+=(--dart-define-from-file=.env)
  flutter build apk "${build_args[@]}"
fi
[[ -f "$APK" ]] || die "APK not found: $APK"

secrets_args=()
if [[ -f "$FLOW_SECRETS" ]]; then
  secrets_args=(--flow-secrets "$FLOW_SECRETS")
else
  echo "No secrets file at $FLOW_SECRETS; placeholders will be read from environment variables."
fi

failed=()
for flow in "${flows[@]}"; do
  header "Automation flow: $(basename "$flow")"
  # shellcheck disable=SC2086 # FRAMEWORK_ARGS is a space-separated option list
  if (cd "$FRAMEWORK_DIR" && "$PYTHON" main.py --apk "$APK" --flow "$flow" \
        ${secrets_args[@]+"${secrets_args[@]}"} ${FRAMEWORK_ARGS:-}); then
    ok "$(basename "$flow") passed"
  else
    failed+=("$(basename "$flow")")
  fi
done

[[ ${#failed[@]} -eq 0 ]] || die "Failed flows: ${failed[*]} (reports in $FRAMEWORK_DIR/logs/)"
ok "all ${#flows[@]} automation flow(s) passed"
