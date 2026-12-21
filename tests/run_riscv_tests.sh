#!/usr/bin/env bash
# Build the official rv32ui tests and run each one on EvRV in simulation.
# Usage (from the repo root): bash tests/run_riscv_tests.sh
set -euo pipefail
cd "$(dirname "$0")/.."

SUITE=tests/riscv-tests
OUT=build/riscv-tests
CC=riscv64-unknown-elf-gcc
OBJCOPY=riscv64-unknown-elf-objcopy

# ma_data: misaligned loads/stores. EvRV neither supports them nor traps on them yet (Phase 6).
SKIP="ma_data"

if [ ! -d "$SUITE/isa/rv32ui" ]; then
    echo "riscv-tests not found at $SUITE (run: git submodule update --init --recursive)"
    exit 1
fi

mkdir -p "$OUT"

iverilog -o build/riscv_tests_tb.vvp sim/riscv_tests_tb.v rtl/*.v

pass=0
fail=0
failed=""

for src in "$SUITE"/isa/rv32ui/*.S; do
    t=$(basename "$src" .S)
    if [[ " $SKIP " == *" $t "* ]]; then
        printf "%-8s SKIPPED\n" "$t"
        continue
    fi

    $CC -march=rv32i_zifencei -mabi=ilp32 -static -nostdlib -nostartfiles \
        -T tests/env/link.ld -I tests/env -I "$SUITE/isa/macros/scalar" \
        "$src" -o "$OUT/$t.elf"
    $OBJCOPY -O binary "$OUT/$t.elf" "$OUT/$t.bin"
    od -An -tx4 -v -w4 "$OUT/$t.bin" | tr -d ' ' > "$OUT/$t.hex"

    result=$(vvp -n build/riscv_tests_tb.vvp +HEX="$OUT/$t.hex" | grep -E "^(PASS|FAIL|TIMEOUT|ERROR)" || echo "ERROR  no result")
    printf "%-8s %s\n" "$t" "$result"

    if [[ "$result" == PASS* ]]; then
        pass=$((pass + 1))
    else
        fail=$((fail + 1))
        failed="$failed $t"
    fi
done

echo
echo "$pass passed, $fail failed, skipped: $SKIP"
if [ "$fail" -ne 0 ]; then
    echo "failed:$failed"
    exit 1
fi
