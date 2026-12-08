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

# Install System Packages and Utilities
dnf5 install -y "${SYSTEM_PACKAGES[@]}"

# Install Packages needed to build/develop software
bash /ctx/phases/build-packages.sh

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
