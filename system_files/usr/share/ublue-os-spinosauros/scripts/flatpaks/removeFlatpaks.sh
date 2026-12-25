#!/usr/bin/env bash
set -euo pipefail

sentinel="$HOME/.local/state/spinosauros-removeflatpaks.done"
if [[ ${1:-} == --repeat ]]; then
    exec silverblue-setup remove-flatpaks
fi
if [[ -f "$sentinel" ]]; then
    exit 0
fi

mkdir -p "$(dirname "$sentinel")"
silverblue-setup remove-flatpaks
touch "$sentinel"
