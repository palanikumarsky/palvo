#!/usr/bin/env bash
# Bloc tests: blocs and cubits.
# Usage: scripts/test_bloc.sh [extra flutter test args]
source "$(dirname "$0")/_common.sh"
run_tagged bloc "$@"
