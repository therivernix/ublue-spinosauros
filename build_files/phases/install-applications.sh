# Docker
bash /ctx/phases/docker.sh

CODEX_DIR="/usr/share/ublue-os-spinosauros/codex"

CODEX_URL="https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.x86_64.rpm"

# ------------------------------------------------------------------------------
# ChatGPT Desktop / Codex
# ------------------------------------------------------------------------------

mkdir -p "${CODEX_DIR}"

curl -fL --retry 3 \
    -o "${CODEX_DIR}/chatgpt.x86_64.rpm" \
    "${CODEX_URL}"

dnf5 install -y \
    "${CODEX_DIR}/chatgpt.x86_64.rpm"

# Remove the downloaded RPM after installation
rm -f "${CODEX_DIR}/chatgpt.x86_64.rpm"


# ------------------------------------------------------------------------------
# Google Chrome
# ------------------------------------------------------------------------------
bash /ctx/phases/google-chrome.sh


# ------------------------------------------------------------------------------
# 1Password
# ------------------------------------------------------------------------------
bash /ctx/phases/1password.sh


# ------------------------------------------------------------------------------
# Silverblue Setup
# ------------------------------------------------------------------------------
dnf5 install -y /ctx/rpms/silverblue-setup-1.0.0-13.fc45.x86_64.rpm

# ------------------------------------------------------------------------------
# Command Center
# ------------------------------------------------------------------------------
dnf5 install -y /ctx/rpms/spino-ujust-1.5.1-1.fc45.noarch.rpm

# ------------------------------------------------------------------------------
# Chairlift GUI
# ------------------------------------------------------------------------------
CHAIRLIFT_URL="$(
    curl -fsSL --retry 3 \
        "https://api.github.com/repos/frostyard/chairlift/releases/latest" |
    jq -er '
        [.assets[]
        | select(.name | test("^frostyard-chairlift-[0-9].*\\.x86_64\\.rpm$"))
        | .browser_download_url]
        | if length == 1 then .[0] else error("Expected one Chairlift GUI RPM, found \(length)") end
    '
)"

echo "Installing Chairlift from ${CHAIRLIFT_URL}"
dnf5 install -y "${CHAIRLIFT_URL}"

# ------------------------------------------------------------------------------
# systemd-manager-tui
# ------------------------------------------------------------------------------
SYSTEMD_MANAGER_TUI_URL="$(
    curl -fsSL --retry 3 \
        "https://api.github.com/repos/matheus-git/systemd-manager-tui/releases/latest" |
    jq -er '
        [.assets[]
        | select(.name | test("^systemd-manager-tui[-_][0-9].*[._]x86_64\\.rpm$"))
        | .browser_download_url]
        | if length == 1 then .[0] else error("Expected one systemd-manager-tui x86_64 RPM, found \(length)") end
    '
)"

echo "Installing systemd-manager-tui from ${SYSTEMD_MANAGER_TUI_URL}"
dnf5 install -y "${SYSTEMD_MANAGER_TUI_URL}"
