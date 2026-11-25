#!/usr/bin/env bash
# Unit tests: plain Dart logic (models, repositories, error mapping).
# Usage: scripts/test_unit.sh [extra flutter test args, e.g. --coverage]
source "$(dirname "$0")/_common.sh"
run_tagged unit "$@"
