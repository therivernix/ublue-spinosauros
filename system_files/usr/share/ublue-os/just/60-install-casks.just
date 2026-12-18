# Install NSL and check host support
spino-install-nsl:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! command -v nsl >/dev/null; then
        brew tap frostyard/tap
        brew install --cask frostyard/tap/nsl
    fi
    nsl doctor

spino-install-1password:
    #!/usr/bin/env bash
    brew trust ublue-os/tap
    brew tap ublue-os/tap
    brew install --cask 1password-gui-linux
    
spino-install-framework-tool:
    #!/usr/bin/env bash
    brew trust ublue-os/tap
    brew tap ublue-os/tap
    brew install --cask framework-tool

# Install Codex with Homebrew
spino-install-codex:
    #!/usr/bin/env bash
    brew install --cask codex
