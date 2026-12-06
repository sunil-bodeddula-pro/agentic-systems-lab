#!/usr/bin/env bash
# Every local check in one command — this repository has no hosted CI, so run it before each commit or PR.
#
#   tools/check.sh          # pins, Bazel formatting, ShellCheck, then every test
#   tools/check.sh --fast   # everything except `bazel test //...`
#
# Needs the tools direnv puts on $PATH (run `direnv allow` once).
set -euo pipefail
cd "$(dirname "$0")/.."

FAST=false
case "${1:-}" in
  --fast) FAST=true ;;
  "") ;;
  *)
    echo "usage: $0 [--fast]" >&2
    exit 2
    ;;
esac

step() { printf '\n### %s ###\n' "$1"; }

step "Toolchain pins"
tools/check_toolchain_pins.sh

step "Bazel formatting (buildifier)"
bazel run //:buildifier.check

step "Shell scripts (ShellCheck)"
mapfile -t scripts < <(find . -name '*.sh' -not -path './bazel-*' -not -path '*/node_modules/*' -not -path './foundations/.venv/*' | sort)
shellcheck "${scripts[@]}"
echo "shellcheck: ${#scripts[@]} scripts clean"

if [[ "$FAST" == "false" ]]; then
  step "Every test (bazel test //...)"
  bazel test //...
fi

printf '\n✓ All checks passed.\n'
