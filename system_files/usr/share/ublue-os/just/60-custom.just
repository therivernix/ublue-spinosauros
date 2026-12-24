import "/usr/share/ublue-os/just/60-install-casks.just"
import "/usr/share/ublue-os/just/60-flatpaks.just"
import "/usr/share/ublue-os/just/60-configureExtensions.just"
import "/usr/share/ublue-os/just/60-install-asdbctl.just"
import "/usr/share/ublue-os/just/60-install-llmman.just"
import "/usr/share/ublue-os/just/60-appgrid.just"
import "/usr/share/ublue-os/just/60-rebase-spino.just"
import "/usr/share/ublue-os/just/60-framework-controls.just"
import "/usr/share/ublue-os/just/60-luks-passphrases.just"
import "/usr/share/ublue-os/just/60-firmware.just"

# Set up and start rootless Docker for the current user
spino-enable-rootless-docker:
    #!/usr/bin/env bash
    if (( EUID == 0 )); then
        echo "Run ujust spino-enable-rootless-docker as your regular user without sudo." >&2
        exit 1
    fi
    exec /usr/bin/dockerd-rootless-setuptool.sh install

# Add the current user to the kvm group for hardware virtualization
spino-enable-kvm:
    #!/usr/bin/env bash
    set -euo pipefail
    if (( EUID == 0 )); then
        echo "Run ujust spino-enable-kvm as your regular user without sudo." >&2
        exit 1
    fi
    account=$(id -un)
    if ! id -nG "$account" | grep -Eq '(^| )kvm( |$)'; then
        # Silverblue can ship system groups only in the read-only group database.
        if ! grep -q '^kvm:' /etc/group; then
            entry=$(grep -m1 '^kvm:' /usr/lib/group) || {
                echo "No kvm group found in the image." >&2
                exit 1
            }
            printf '%s\n' "$entry" | sudo tee -a /etc/group >/dev/null
        fi
        sudo usermod -aG kvm "$account"
    fi
    if id -nG | grep -Eq '(^| )kvm( |$)'; then
        echo "KVM group membership is active for $account."
    else
        echo "Log out completely and back in or reboot to activate KVM membership."
    fi
    if [[ ! -c /dev/kvm ]]; then
        echo "/dev/kvm is missing. Check firmware virtualization and KVM kernel support." >&2
    fi
