#!/usr/bin/env bash

set -ouex pipefail

BUILD_PACKAGES=(
    loupe
    make
    gettext
    meson
    glib2-devel
    sassc
    cargo
    rust
    gcc
    pkgconf-pkg-config
    gtk4-devel
    libadwaita-devel
)

dnf5 install -y "${BUILD_PACKAGES[@]}"
