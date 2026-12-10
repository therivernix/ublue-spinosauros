#!/usr/bin/env bash

set -euo pipefail

download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT

curl -fL --retry 3 -o "$download_dir/1password.asc" \
    https://downloads.1password.com/linux/keys/1password.asc
curl -fL --retry 3 -o "$download_dir/1password.rpm" \
    https://downloads.1password.com/linux/rpm/stable/x86_64/1password-latest.rpm

rpm --import "$download_dir/1password.asc"
dnf5 --setopt=localpkg_gpgcheck=1 install -y "$download_dir/1password.rpm"
