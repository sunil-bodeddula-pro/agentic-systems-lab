#!/usr/bin/env bash
# Fails when a pinned host-tool version disagrees with any other place that names it.
#
# tools/dotslash/<tool> is what you actually run (direnv puts it on $PATH). The other files are read by things
# DotSlash does not reach: Bazel's own Node toolchain (MODULE.bazel), Bazelisk and IDE plugins (.bazelversion), pnpm
# itself (package.json) and the e2e dev images (docker/e2e_local/Dockerfile.web). Run it after
# tools/dotslash_update.sh. (Ported from SeamNova.)
set -euo pipefail
cd "$(dirname "$0")/.."

failures=0
fail() {
  echo "toolchain pins: $*" >&2
  failures=$((failures + 1))
}

# The version in a DotSlash file's "name": "<tool>-<version>".
dotslash_version() { sed -n "s/.*\"name\": \"$1-\([^\"]*\)\".*/\1/p" "tools/dotslash/$1"; }

# ── Bazel ─────────────────────────────────────────────────────────────────────
bazel="$(dotslash_version bazel)"
[[ "$(cat .bazelversion)" == "$bazel" ]] || fail ".bazelversion is $(cat .bazelversion), tools/dotslash/bazel is $bazel"

# ── Node ──────────────────────────────────────────────────────────────────────
node="$(dotslash_version node)"
module_node="$(sed -n 's/.*node\.toolchain(node_version = "\([^"]*\)").*/\1/p' MODULE.bazel)"
[[ "$module_node" == "$node" ]] || fail "MODULE.bazel node_version is $module_node, tools/dotslash/node is $node"
image_node="$(sed -n 's/^FROM node:\([0-9.]*\)-.*/\1/p' docker/e2e_local/Dockerfile.web)"
[[ "$image_node" == "$node" ]] || fail "docker/e2e_local/Dockerfile.web uses node:$image_node, tools/dotslash/node is $node"
# package.json `engines` is a caret range: same major, and at least the stated version.
engines="$(sed -n 's/.*"node": "\^\([0-9.]*\)".*/\1/p' package.json)"
if [[ "${engines%%.*}" != "${node%%.*}" ]] ||
  [[ "$(printf '%s\n%s\n' "$engines" "$node" | sort -V | head -1)" != "$engines" ]]; then
  fail "package.json engines ^$engines does not admit tools/dotslash/node $node"
fi

# ── pnpm ──────────────────────────────────────────────────────────────────────
pnpm="$(dotslash_version pnpm)"
manager="$(sed -n 's/.*"packageManager": "pnpm@\([^"]*\)".*/\1/p' package.json)"
[[ "$manager" == "$pnpm" ]] || fail "package.json packageManager is pnpm@$manager, tools/dotslash/pnpm is $pnpm"
image_pnpm="$(sed -n 's/^RUN npm install -g pnpm@\([0-9.]*\)$/\1/p' docker/e2e_local/Dockerfile.web)"
[[ "$image_pnpm" == "$pnpm" ]] || fail "docker/e2e_local/Dockerfile.web installs pnpm@$image_pnpm, tools/dotslash/pnpm is $pnpm"

# ── uv and shellcheck: only DotSlash names them ───────────────────────────────
uv="$(dotslash_version uv)"
shellcheck="$(dotslash_version shellcheck)"

if ((failures > 0)); then
  echo "Move them together: tools/dotslash_update.sh <tool> <version>, then fix each file named above." >&2
  exit 1
fi
echo "toolchain pins: bazel $bazel · node $node · pnpm $pnpm · uv $uv · shellcheck $shellcheck — all agree"
