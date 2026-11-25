#!/usr/bin/env bash
# Widget tests: screens and widgets, run with testWidgets.
# Usage: scripts/test_widget.sh [extra flutter test args]
source "$(dirname "$0")/_common.sh"
run_tagged widget "$@"
