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
dnf5 install -y /ctx/rpms/silverblue-setup-1.0.0-6.fc45.x86_64.rpm

# ------------------------------------------------------------------------------
# Spinosauros Commands
# ------------------------------------------------------------------------------
dnf5 install -y /ctx/rpms/spino-ujust-1.0.0-1.fc45.noarch.rpm
