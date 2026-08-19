#!/bin/bash
# tree.sh — Display clean directory structure of the repository.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

find "$SCRIPT_DIR" \
    -not -path '*/.git*' \
    -not -path '*/results*' \
    -not -path '*/.system_generated*' \
    | sort \
    | sed "s|^$SCRIPT_DIR|.|" \
    | sed 's|[^/]*/|  |g'
