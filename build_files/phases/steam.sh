#!/usr/bin/env bash

set -oue pipefail

dnf5 install -y distribution-gpg-keys

# Repository cleanup is handled by clean-image.sh.
cat > /etc/yum.repos.d/rpmfusion-nonfree-steam.repo <<'EOF'
[rpmfusion-nonfree-steam]
name=RPM Fusion for Fedora $releasever - Nonfree - Steam
metalink=https://mirrors.rpmfusion.org/metalink?repo=nonfree-fedora-steam-$releasever&arch=$basearch
enabled=0
gpgcheck=1
gpgkey=file:///usr/share/distribution-gpg-keys/rpmfusion/RPM-GPG-KEY-rpmfusion-nonfree-fedora-$releasever
EOF

dnf5 install -y --from-repo=rpmfusion-nonfree-steam steam
