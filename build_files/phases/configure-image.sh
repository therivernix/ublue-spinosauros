# Compile GSettings schemas for GNOME extensions
find "${EXTENSIONS_DIR}" \
    -type d \
    -name schemas \
    -exec glib-compile-schemas {} \;

# Compile dconf databases and apply system defaults
dconf update

# Enable Podman socket
systemctl enable podman.socket

# Enable Tailscale daemon
systemctl enable tailscaled.service

# Enable silverblue setup
systemctl enable silverblue-setup-install.service
