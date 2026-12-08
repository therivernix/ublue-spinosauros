#!/bin/bash

set -ouex pipefail

EXTENSIONS_DIR="/usr/share/gnome-shell/extensions"
SCROLL_FACTOR_COPR="daniel-g-carrasco/wayland-scroll-factor"

source /ctx/phases/prepare-image.sh
source /ctx/phases/install-packages.sh
source /ctx/phases/install-applications.sh
source /ctx/phases/configure-image.sh
source /ctx/phases/clean-image.sh

echo "Spinosauros image configuration completed successfully."
