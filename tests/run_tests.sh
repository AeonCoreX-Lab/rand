#!/bin/sh
# Build and run the rand package tests + examples.
#
#   sh tests/run_tests.sh
#
# Needs an XPhage compiler: $XPHAGE_BIN, or `xphage` on PATH.
# $XPHAGE_HOME must point at a tree containing library/ (a release
# archive root or a compiler source tree); when unset it is derived
# from the compiler's location. The compiler's multi-file path does
# not resolve ~link, so -- exactly as XPM stages a consumer build --
# the stdlib modules and src/*.xh are passed explicitly,
# dependencies first, lib.xh last. Everything is deterministic and
# offline: no server, no network, no clock.
set -eu

cd "$(dirname "$0")/.."
ROOT=$PWD

BIN=${XPHAGE_BIN:-xphage}
command -v "$BIN" >/dev/null 2>&1 || {
    echo "run_tests: xphage compiler not found (set XPHAGE_BIN)" >&2
    exit 1
}
BIN=$(command -v "$BIN")

if [ -z "${XPHAGE_HOME:-}" ]; then
    for cand in "$(dirname "$BIN")/.." "$(dirname "$BIN")/../.."; do
        if [ -f "$cand/library/math/math.xh" ]; then
            XPHAGE_HOME=$(cd "$cand" && pwd)
            break
        fi
    done
fi
[ -n "${XPHAGE_HOME:-}" ] && [ -f "$XPHAGE_HOME/library/math/math.xh" ] || {
    echo "run_tests: set XPHAGE_HOME to a tree containing library/" >&2
    exit 1
}
export XPHAGE_HOME
L="$XPHAGE_HOME/library"
STDLIB="$L/core/core.xh $L/string/string.xh $L/math/math.xh"
PKG="$ROOT/src/generator.xh $ROOT/src/choice.xh $ROOT/src/text.xh $ROOT/src/lib.xh"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM
# Compiler link step looks for xprt/ relative to cwd (macOS CI
# failed without this staging; Linux happened to resolve it).
ln -s "$XPHAGE_HOME/xprt" "$TMP/xprt"
cd "$TMP"

echo "== building and running tests/test_rand.xp"
# shellcheck disable=SC2086
"$BIN" build -o "$TMP/test_rand" $STDLIB $PKG "$ROOT/tests/test_rand.xp"
"$TMP/test_rand"

echo "== building and running examples (basic.xp, modular/)"
# shellcheck disable=SC2086
"$BIN" build -o "$TMP/basic" $STDLIB $PKG "$ROOT/examples/basic.xp"
"$TMP/basic"
# shellcheck disable=SC2086
"$BIN" build -o "$TMP/modular" $STDLIB $PKG \
    "$ROOT/examples/modular/dice.xh" "$ROOT/examples/modular/main.xp0"
"$TMP/modular"

echo "run_tests: all rand checks passed"
