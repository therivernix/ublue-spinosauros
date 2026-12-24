#!/usr/bin/env bash

set -euo pipefail

docker_repo_url="https://download.docker.com/linux/fedora"
expected_fingerprint="060A61C51B558A7F742B77AAC52FEB6B621E9F35"
download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT
key_file="$download_dir/docker.asc"

curl -fsSL --retry 3 -o "$key_file" "$docker_repo_url/gpg"
fingerprint=$(
    gpg --batch --homedir "$download_dir" --with-colons --show-keys "$key_file" |
        awk -F: '$1 == "pub" { primary = 1 } $1 == "fpr" && primary { print $10; primary = 0 }'
)
if [[ "$fingerprint" != "$expected_fingerprint" ]]; then
    echo "Docker RPM signing key fingerprint mismatch (expected $expected_fingerprint, got $fingerprint)" >&2
    exit 1
fi

dnf5 config-manager addrepo --overwrite --from-repofile="$docker_repo_url/docker-ce.repo"
rpm --import "$key_file"
# docker-ce recommends docker-ce-rootless-extras, which provides the setup tool.
dnf5 install -y --setopt=install_weak_deps=True \
    --setopt=docker-ce-stable.gpgcheck=1 \
    --setopt="docker-ce-stable.gpgkey=file://$key_file" \
    docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

test -x /usr/bin/dockerd-rootless-setuptool.sh
