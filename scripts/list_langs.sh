#!/bin/bash
# list_langs.sh — List supported languages and their toolchain availability on host.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Langage      | Commande     | Statut"
echo "-------------|--------------|--------"

for f in "$SCRIPT_DIR"/langs/*.sh; do
    [[ -d "$f" ]] && continue
    lang_name="" lang_cmd=""
    # shellcheck disable=SC1090
    source "$f"
    if command -v "$lang_cmd" >/dev/null 2>&1; then
        version=""
        for flag in --version -v version -V; do
            version=$("$lang_cmd" $flag 2>/dev/null | grep -m1 . || true)
            [[ -n "$version" && "$version" != *"usage"* && "$version" != *"flag"* ]] && break
            version=""
        done
        : "${version:=installed}"
        printf "%-12s | %-12s | ✓ %s\n" "$lang_name" "$lang_cmd" "$version"
    else
        printf "%-12s | %-12s | ✗ non installé\n" "$lang_name" "$lang_cmd"
    fi
done
