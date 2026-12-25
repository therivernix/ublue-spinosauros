
# Allow build scripts to be referenced without being copied into the final image
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files

# Keep the compiler and development headers in a separate stage.
FROM ghcr.io/ublue-os/silverblue-main AS silverblue
FROM silverblue AS asdbctl-build
RUN dnf5 install -y cargo gcc pkgconf-pkg-config systemd-devel
COPY --from=ctx /asdbctl /tmp/asdbctl
RUN CARGO_HOME=/tmp/asdbctl-cargo cargo build --locked --release --manifest-path /tmp/asdbctl/Cargo.toml && \
    install -Dm0755 /tmp/asdbctl/target/release/asdbctl /out/usr/bin/asdbctl && \
    install -Dm0644 /tmp/asdbctl/LICENSE /out/usr/share/licenses/asdbctl/LICENSE && \
    install -Dm0644 /tmp/asdbctl/rules.d/20-asd-backlight.rules /out/usr/lib/udev/rules.d/70-asd-backlight.rules

# Base Image
# FROM ghcr.io/ublue-os/bazzite:stable@sha256:b923f92d5a5b59eb992e269383eba2744601052da9d3d1595f76e79aa6ce2df0
# FROM ghcr.io/ublue-os/bluefin:stable-daily
# FROM ghcr.io/ublue-os/bluefin-dx:stable
FROM silverblue

## Other possible base images include:
# FROM ghcr.io/ublue-os/bazzite:testing
# FROM ghcr.io/ublue-os/aurora:stable
# FROM ghcr.io/ublue-os/bluefin-nvidia-open:stable
#
# ... and so on, here are more base images
# Universal Blue Images: https://github.com/orgs/ublue-os/packages
# Fedora base image: quay.io/fedora/fedora-bootc:44
# CentOS base images: quay.io/centos-bootc/centos-bootc:stream10

### [IM]MUTABLE /opt
## Some bootable images, like Fedora, have /opt symlinked to /var/opt, in order to
## make it mutable/writable for users. However, some packages write files to this directory,
## thus its contents might be wiped out when bootc deploys an image, making it troublesome for
## some packages. Eg, google-chrome, docker-desktop.
##
## Uncomment the following line if one desires to make /opt immutable and be able to be used
## by the package manager.

# RUN rm /opt && mkdir /opt

### HOMEBREW
## Copy Homebrew integration files from Universal Blue.
## Homebrew will be installed automatically on first boot.

COPY --from=ghcr.io/ublue-os/brew:latest /system_files /
COPY --from=asdbctl-build /out/ /

### MODIFICATIONS
## Make modifications desired in your image and install packages
## by modifying the build.sh script.

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

### HOMEBREW SERVICES
## Enable Homebrew first-boot setup and automatic updates.

RUN --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    systemctl preset brew-setup.service && \
    systemctl preset brew-update.timer && \
    systemctl preset brew-upgrade.timer

### LINTING
## Verify final image and contents are correct.
RUN /usr/bin/asdbctl --help
RUN bootc container lint
