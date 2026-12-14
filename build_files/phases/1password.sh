#!/usr/bin/env bash

set -euo pipefail

download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT

curl -fL --retry 3 -o "$download_dir/1password.asc" \
    https://downloads.1password.com/linux/keys/1password.asc
curl -fL --retry 3 -o "$download_dir/1password.rpm" \
    https://downloads.1password.com/linux/rpm/stable/x86_64/1password-latest.rpm

rpm --import "$download_dir/1password.asc"

# /opt points into mutable /var. Keep the RPM payload in the image and
# recreate its link on boot, leaving existing local installations alone.
mkdir -p /var/opt /usr/lib/opt/1Password
ln -sT /usr/lib/opt/1Password /var/opt/1Password
cat > /usr/lib/tmpfiles.d/99-1password-in-opt.conf <<'EOF'
L /var/opt/1Password - - - - /usr/lib/opt/1Password
EOF

dnf5 --setopt=localpkg_gpgcheck=1 install -y "$download_dir/1password.rpm"
test -x /usr/lib/opt/1Password/1password
