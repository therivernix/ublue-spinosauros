#!/usr/bin/env bash
set -euo pipefail

extension=org.freedesktop.Platform.codecs-extra
runtime="$(flatpak info --system --show-runtime org.gnome.Loupe)"
runtime_path="${runtime#*/}"
arch="${runtime_path%%/*}"

# Use the extension branch declared by Loupe's installed runtime.
branch="$(
    flatpak info --system --show-metadata "runtime/$runtime" |
        awk -v section="[Extension $extension]" '
            /^\[/ { in_extension = ($0 == section) }
            in_extension && /^version=/ { sub(/^version=/, ""); print }
        '
)"
if [[ -z "$branch" ]]; then
    echo "Loupe runtime $runtime does not declare a branch for $extension." >&2
    exit 1
fi

ref="runtime/$extension/$arch/$branch"
if ! flatpak info --system "$ref" >/dev/null 2>&1; then
    flatpak install --system -y flathub "$ref"
fi
