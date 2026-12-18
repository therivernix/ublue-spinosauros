# Install NSL and check host support
spino-install-nsl:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! command -v nsl >/dev/null; then
        brew tap frostyard/tap
        brew install --cask frostyard/tap/nsl
    fi
    nsl doctor

# Create an isolated Fedora 44 AI sandbox with NSL
spino-create-fedora-ai-sandbox:
    nsl create fedora-ai-sandbox --distro fedora:44 --isolated

# Install Homebrew inside the existing Fedora AI sandbox
spino-install-homebrew-fedora-ai-sandbox:
    #!/usr/bin/env bash
    set -euo pipefail
    # Provide archive tools for Portable Ruby and Fedora's Ruby 4.0 as a fallback.
    nsl run -m fedora-ai-sandbox --root --cd / dnf install -y \
        /usr/bin/curl git gcc gcc-c++ make procps-ng file tar gzip ruby
    nsl run -m fedora-ai-sandbox --cd / /bin/bash -ec '
        brew=/home/linuxbrew/.linuxbrew/bin/brew
        if [[ -x "$brew" ]]; then
            # The installer can leave brew behind when its initial update fails.
            "$brew" update --force
        else
            installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
            /bin/bash -c "$installer"
        fi
        "$brew" config
        init="eval \"\$($brew shellenv bash)\""
        grep -Fqx "$init" ~/.bashrc || printf "\\n%s\\n" "$init" >> ~/.bashrc
    '

# Install Codex CLI with the Fedora AI sandbox's Homebrew
spino-install-codex-fedora-ai-sandbox:
    nsl run -m fedora-ai-sandbox --cd / /home/linuxbrew/.linuxbrew/bin/brew install --cask codex

# Install ChatGPT Desktop in the Fedora AI sandbox (no host GUI in isolated mode)
spino-install-chatgpt-fedora-ai-sandbox:
    nsl run -m fedora-ai-sandbox --root --cd / dnf install -y https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.x86_64.rpm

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
