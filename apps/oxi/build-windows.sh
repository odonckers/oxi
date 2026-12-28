#!/bin/sh
set -eu
cd "$(dirname "$0")"
blood -V | grep '^blood 0\.0\.22 '
mkdir -p .blood
stage=$(mktemp -d "$PWD/.blood/windows.XXXXXXXX")
cp package.lock "$stage/expected.lock"
blood pkg fetch
cmp "$stage/expected.lock" package.lock
blood pkg fetch --frozen
blood check --frozen
if [ "${1:-}" = "--check-only" ]; then
    blood test --engine native
    printf '%s\n' "ok: windows check-only"
    exit 0
fi
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) ;;
    *)
        printf '%s\n' "build-windows.sh: native Windows binary build requires a Windows host (Win32/D3D12/DirectWrite); run with --check-only on $(uname -s)" >&2
        exit 1
        ;;
esac
blood test --engine native
target_flag=""
if [ -n "${OXI_TARGET:-}" ]; then
    target_flag="--target ${OXI_TARGET}"
fi
# shellcheck disable=SC2086
blood build --release --frozen $target_flag -o "$stage/Oxi.exe"
test -s "$stage/Oxi.exe"
printf '%s\n' "$stage/Oxi.exe"
