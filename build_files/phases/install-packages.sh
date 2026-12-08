TAILSCALE_REPO="https://pkgs.tailscale.com/stable/fedora/tailscale.repo"

# System packages and utilities
SYSTEM_PACKAGES=(
    firefox
    firefox-langpacks
    yelp
    curl
    jq
    unzip
    git
    xdg-terminal-exec
    gum
    dnf5-plugins
)

# Build tools and dependencies
#BUILD_PACKAGES=(
#    make
#    gettext
#    meson
#    glib2-devel
#    sassc
#)

BUILD_PACKAGES=(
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

dnf5 install -y \
    "${SYSTEM_PACKAGES[@]}" \
    "${BUILD_PACKAGES[@]}"

# Tailscale
dnf5 config-manager addrepo --overwrite \
    --from-repofile="${TAILSCALE_REPO}"

# Wayland Scroll Factor
dnf5 -y copr enable "${SCROLL_FACTOR_COPR}"


# ==============================================================================
# 06. Install third-party packages
# ==============================================================================

dnf5 install -y \
    tailscale \
    wayland-scroll-factor
