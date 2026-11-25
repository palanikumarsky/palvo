# Shared helpers for the test scripts. Sourced, not run directly.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

if [[ -t 1 ]]; then
  BOLD=$'\033[1m'; GREEN=$'\033[32m'; RED=$'\033[31m'; RESET=$'\033[0m'
else
  BOLD=""; GREEN=""; RED=""; RESET=""
fi

header() { printf '\n%s==> %s%s\n' "$BOLD" "$1" "$RESET"; }
ok()     { printf '%s✔ %s%s\n' "$GREEN" "$1" "$RESET"; }
die()    { printf '%s✘ %s%s\n' "$RED" "$1" "$RESET" >&2; exit 1; }

# Run `flutter test` for one tag from dart_test.yaml. Extra args pass through.
run_tagged() {
  local tag="$1"; shift
  header "Flutter $tag tests"
  flutter test --tags "$tag" "$@"
  ok "$tag tests passed"
}

# Print the calling script's header comment (lines 2.. up to the first non-comment).
usage() { awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"; }
