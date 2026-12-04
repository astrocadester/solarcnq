#!/usr/bin/env bash
# build.sh - v20261204-0001
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"
ZMAC="$ROOT/tools/zmac"
[[ -x "$ZMAC" ]] || { echo "Bundled zmac is not executable" >&2; exit 1; }
for cmd in unzip zip cmp sha1sum stat; do command -v "$cmd" >/dev/null || exit 1; done
(( $# <= 1 )) || exit 2
case "${1:-}" in
  "") targets=(solarcnqp solarcnqp28 solarcnqp39 solarcnq) ;;
  -solarcnqp|-solarcnqp28|-solarcnqp39|-solarcnq) targets=("${1#-}") ;;
  *) echo "Usage: ./build.sh [-solarcnqp|-solarcnqp28|-solarcnqp39|-solarcnq]" >&2; exit 2 ;;
esac
for name in "${targets[@]}"; do
  case "$name" in
    solarcnqp) member=solarcnqp.bin; expected=99139da1e5b8a52251033de6902b537d3f9ab6bc ;;
    solarcnqp28) member=solarcnqp28.bin; expected=90900ec2c1fb9d476db22fd479400a6315230f9f ;;
    solarcnqp39) member=solarcnqp39.bin; expected=eba87f0296ff0759eb25a094ea98fd05d9eb91b6 ;;
    solarcnq) member=scnquer.bin; expected=3185285687a1b4f643329bea94cba398e1b3ed4b ;;
  esac
  out="$ROOT/build/$name"
  mkdir -p "$out"
  rm -f "$out/$member" "$out/$name.lst" "$out/original.bin" "$out/$name.zip"
  echo "Building $name"
  "$ZMAC" -o "$out/$member" -x "$out/$name.lst" "$ROOT/src/$name/$name.asm"
  unzip -p "$ROOT/roms/original/$name.zip" "$member" > "$out/original.bin"
  [[ "$(stat -c %s "$out/$member")" == 8192 && "$(stat -c %s "$out/original.bin")" == 8192 ]]
  if ! cmp -s "$out/original.bin" "$out/$member"; then
    cmp -l "$out/original.bin" "$out/$member" | head -20 || true
    echo "FAIL: $name byte mismatch" >&2; exit 1
  fi
  printf '%s  %s\n' "$expected" "$out/$member" | sha1sum -c -
  (cd "$out" && zip -q -X "$name.zip" "$member")
  echo "PASS: $name - all 8192 bytes match"
done
