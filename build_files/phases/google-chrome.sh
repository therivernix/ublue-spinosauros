#!/usr/bin/env bash

# Tell build process to exit if there are any errors.
set -oue pipefail
#source /ctx/oci/tr-osforge/build/helpers/utils.sh
###############################################################################
# IMPORTANT CONVENTIONS (from @ublue-os/bluefin):
# - Use $DNF_CMD exclusively (never dnf or yum)
# - Always use -y flag for non-interactive operations
# - Repository cleanup is handled by clean-image.sh
###############################################################################

### Install Google Chrome from Official Repository
echo "Installing Google Chrome..."

echo "Enabling Google Repository"

cat > /etc/yum.repos.d/google-chrome.repo << 'EOF'
[google-chrome]
name=google-chrome
baseurl=https://dl.google.com/linux/chrome/rpm/stable/x86_64
enabled=1
gpgcheck=1
gpgkey=https://dl.google.com/linux/linux_signing_key.pub
EOF

echo "Enabling install in /opt"

mkdir -p /var/opt/
mkdir -p /usr/lib/opt/google
ln -s /usr/lib/opt/google /var/opt/google
cat > /usr/lib/tmpfiles.d/99-google-chrome-in-opt.conf << EOF
L+?  "/var/opt/google"  -  -  -  -  /usr/lib/opt/google
EOF

echo "Installing"

dnf5 install -y google-chrome-stable

echo "done"
