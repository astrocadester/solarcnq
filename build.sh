#!/usr/bin/env bash
# Solar Conqueror original Astrocade cartridge ROM builds — zmac v1.3; no Python.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
fail() { echo "ERROR: $*" >&2; exit 1; }
for command_name in sha1sum stat cmp unzip zip; do
    command -v "$command_name" >/dev/null 2>&1 || fail "Missing command: $command_name"
done
if [[ -n "${ZMAC:-}" ]]; then
    zmac_bin="$ZMAC"
elif [[ -x tools/zmac ]]; then
    zmac_bin=tools/zmac
else
    zmac_bin=zmac
fi
command -v "$zmac_bin" >/dev/null 2>&1 || fail "zmac v1.3 not found"
[[ -f HVGLIB.H ]] || fail "Missing HVGLIB.H"
(( $# <= 1 )) || fail "Select at most one ROM set"
case "${1:-}" in
    "") targets=(solarcnqp solarcnqp28 solarcnqp39 solarcnq) ;;
    -solarcnqp|-solarcnqp28|-solarcnqp39|-solarcnq) targets=("${1#-}") ;;
    *) fail "Usage: ./build.sh [-solarcnqp|-solarcnqp28|-solarcnqp39|-solarcnq]" ;;
esac
for name in "${targets[@]}"; do
    case "$name" in
        solarcnqp) member=solarcnqp.bin; expected_sha1=99139da1e5b8a52251033de6902b537d3f9ab6bc ;;
        solarcnqp28) member=solarcnqp28.bin; expected_sha1=90900ec2c1fb9d476db22fd479400a6315230f9f ;;
        solarcnqp39) member=solarcnqp39.bin; expected_sha1=eba87f0296ff0759eb25a094ea98fd05d9eb91b6 ;;
        solarcnq) member=scnquer.bin; expected_sha1=3185285687a1b4f643329bea94cba398e1b3ed4b ;;
    esac
    source="src/$name/$name.asm"
    out="build/$name"
    [[ -f "$source" ]] || fail "Missing $source"
    [[ -f "roms/original/$name.zip" ]] || fail "Missing original archive"
    echo "Solar Conqueror original ROM build — $name"
    echo '[1/4] Prepare output'
    mkdir -p "$out" roms
    rm -f "$out/$member" "$out/$name.lst" "$out/original.bin" "$out/$name.zip" "roms/$member" "roms/$name.zip"
    echo '[2/4] Assemble native Z80 source (zmac v1.3)'
    "$zmac_bin" -o "$out/$member" -x "$out/$name.lst" "$source" || fail "Native assembly failed"
    [[ -s "$out/$member" && -s "$out/$name.lst" ]] || fail "Assembler output missing"
    [[ "$(stat -c %s "$out/$member")" == 8192 ]] || fail "Assembled ROM length mismatch"
    echo '[3/4] Verify against untouched original cartridge'
    unzip -p "roms/original/$name.zip" "$member" > "$out/original.bin" || fail "Unable to extract reference"
    [[ "$(stat -c %s "$out/original.bin")" == 8192 ]] || fail "Reference ROM length mismatch"
    actual_sha1=$(sha1sum "$out/$member")
    actual_sha1=${actual_sha1%% *}
    if [[ "$actual_sha1" != "$expected_sha1" ]] || ! cmp -s "$out/original.bin" "$out/$member"; then
        echo "Expected SHA-1: $expected_sha1" >&2
        echo "Assembled SHA-1: $actual_sha1" >&2
        cmp -l "$out/original.bin" "$out/$member" | head -30 >&2 || true
        fail "ROM identity failed; see $out"
    fi
    echo "  $member OK $actual_sha1"
    echo '[4/4] Package MAME cartridge ROM set'
    cp "$out/$member" "roms/$member"
    (cd "$out" && zip -q -X "../../roms/$name.zip" "$member") || fail "ROM ZIP packaging failed"
    [[ -s "roms/$name.zip" ]] || fail "ROM set missing"
    echo "PASS: original 8192-byte cartridge image, roms/$name.zip"
done
