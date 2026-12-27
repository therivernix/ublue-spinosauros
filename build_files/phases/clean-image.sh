# Packages to remove from the final image
REMOVE_PACKAGES=(
    gnome-software
    gnome-extensions-app
    htop
    nvtop
)

# Disable COPR repositories
dnf5 -y copr disable "${SCROLL_FACTOR_COPR}"

# Disable other third-party repositories
dnf5 config-manager disable \
    'copr:copr.fedorainfracloud.org:ublue-os:akmods' \
    fedora-multimedia \
    tailscale-stable

# Remove application repositories used during the image build.
rm -f -- \
    /etc/yum.repos.d/docker-ce.repo \
    /etc/yum.repos.d/google-chrome.repo \
    /etc/yum.repos.d/1password.repo \
    /etc/yum.repos.d/rpmfusion-nonfree-steam.repo

# Remove unwanted packages without removing dependencies
dnf5 remove -y --no-autoremove \
    "${REMOVE_PACKAGES[@]}"

# Clean package manager caches
dnf5 clean all
