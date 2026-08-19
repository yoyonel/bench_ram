#!/bin/bash
# plot_latest.sh — Find the latest export CSV and generate ASCII or PNG chart.
# Usage: ./scripts/plot_latest.sh [ram|startup|png|all]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-all}"

find_latest_csv() {
    local prefix="$1"
    # shellcheck disable=SC2012
    ls -t "$SCRIPT_DIR/results/${prefix}_"*.csv 2>/dev/null | head -1 || true
}

plot_ram_ascii() {
    local csv
    csv="$(find_latest_csv ram)"
    if [[ -z "$csv" ]]; then
        echo "Error: No RAM export found in results/. Run an export first." >&2
        exit 1
    fi
    python3 "$SCRIPT_DIR/scripts/plot.py" "$csv" --ascii
}

plot_startup_ascii() {
    local csv
    csv="$(find_latest_csv startup)"
    if [[ -z "$csv" ]]; then
        echo "Error: No startup export found in results/. Run an export first." >&2
        exit 1
    fi
    python3 "$SCRIPT_DIR/scripts/plot.py" "$csv" --ascii
}

plot_png() {
    local ram startup
    ram="$(find_latest_csv ram)"
    startup="$(find_latest_csv startup)"
    if [[ -z "$ram" || -z "$startup" ]]; then
        echo "Error: Need both RAM and startup exports in results/. Run an export first." >&2
        exit 1
    fi
    python3 "$SCRIPT_DIR/scripts/plot.py" "$ram" -o "$SCRIPT_DIR/results/ram_chart.png"
    python3 "$SCRIPT_DIR/scripts/plot.py" "$startup" -o "$SCRIPT_DIR/results/startup_chart.png"
    echo "Charts saved to results/ram_chart.png and results/startup_chart.png"
}

case "$TARGET" in
    ram)
        plot_ram_ascii
        ;;
    startup)
        plot_startup_ascii
        ;;
    png)
        plot_png
        ;;
    all)
        plot_ram_ascii
        echo ""
        plot_startup_ascii
        ;;
    *)
        echo "Usage: $0 [ram|startup|png|all]" >&2
        exit 1
        ;;
esac
