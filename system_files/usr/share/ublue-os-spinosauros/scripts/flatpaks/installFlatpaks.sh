#!/usr/bin/env bash
set -euo pipefail

sentinel="$HOME/.local/state/spinosauros-installflatpaks.done"
if [[ ${1:-} == --repeat ]]; then
    exec silverblue-setup install-flatpaks
fi
if [[ -f "$sentinel" ]]; then
    exit 0
fi

mkdir -p "$(dirname "$sentinel")"
silverblue-setup install-flatpaks
touch "$sentinel"
