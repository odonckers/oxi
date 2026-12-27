#!/bin/sh
set -eu
cd "$(dirname "$0")"
blood -V | grep '^blood 0\.0\.22 '
mkdir -p .blood
stage=$(mktemp -d "$PWD/.blood/linux.XXXXXXXX")
cp package.lock "$stage/expected.lock"
blood pkg fetch
cmp "$stage/expected.lock" package.lock
blood pkg fetch --frozen
blood check --frozen
if [ "${1:-}" = "--check-only" ]; then
    blood test --engine native
    printf '%s\n' "ok: linux check-only"
    exit 0
fi
if [ "$(uname -s)" != "Linux" ]; then
    printf '%s\n' "build-linux.sh: native Linux binary build requires a Linux host (Wayland/X11 + wgpu); run with --check-only on $(uname -s)" >&2
    exit 1
fi
blood test --engine native
target_flag=""
if [ -n "${OXI_TARGET:-}" ]; then
    target_flag="--target ${OXI_TARGET}"
fi
# shellcheck disable=SC2086
blood build --release --frozen $target_flag -o "$stage/oxi"
test -x "$stage/oxi"
printf '%s\n' "$stage/oxi"
