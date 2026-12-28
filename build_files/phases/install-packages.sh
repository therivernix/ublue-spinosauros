TAILSCALE_REPO="https://pkgs.tailscale.com/stable/fedora/tailscale.repo"

# System packages and utilities
SYSTEM_PACKAGES=(
    firefox
    firefox-langpacks
    yelp
    loupe
    curl
    jq
    unzip
    git
    gnupg2
    xdg-terminal-exec
    gum
    dnf5-plugins
    rpm-build

    # brew needs these system development tools to install and upgrade formulae.
    gcc
    gcc-c++
    make
    glibc-devel

    # NSL host requirements and Wayland window forwarding
    'systemd-container >= 259'
    qemu-system-x86-core
    edk2-ovmf
    virtiofsd
    openssh-clients
    shadow-utils
    util-linux
    waypipe
    
    # This package is needed for IntuneMe
    systemd-container
)

# Install System Packages and Utilities
dnf5 install -y "${SYSTEM_PACKAGES[@]}"

for helper in /usr/lib/systemd/systemd-ssh-proxy /usr/libexec/virtiofsd; do
    if [[ ! -x "$helper" ]]; then
        echo "Missing NSL helper: $helper" >&2
        exit 1
    fi
done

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
