#!/bin/bash
# check_exec.sh — Verify that all benchmark and orchestration scripts are executable.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ok=0
fail=0

scripts=(
    "$SCRIPT_DIR/bench_ram.sh"
    "$SCRIPT_DIR/bench_startup.sh"
    "$SCRIPT_DIR/bench_compare.sh"
    "$SCRIPT_DIR"/scripts/*.sh
)

for f in "${scripts[@]}"; do
    [[ ! -f "$f" ]] && continue
    rel="${f#"$SCRIPT_DIR/"}"
    if [[ -x "$f" ]]; then
        printf "✓ %-30s (executable)\n" "$rel"
        ((ok++)) || true
    else
        printf "✗ %-30s (NOT executable)\n" "$rel"
        ((fail++)) || true
    fi
done

echo "---"
echo "$ok OK, $fail issues"
[[ $fail -eq 0 ]]
