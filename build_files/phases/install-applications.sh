# Docker
bash /ctx/phases/docker.sh


# ------------------------------------------------------------------------------
# ChatGPT Desktop / Codex
# ------------------------------------------------------------------------------
bash /ctx/phases/chatgpt-desktop.sh


# ------------------------------------------------------------------------------
# Google Chrome
# ------------------------------------------------------------------------------
bash /ctx/phases/google-chrome.sh


# ------------------------------------------------------------------------------
# 1Password
# ------------------------------------------------------------------------------
bash /ctx/phases/1password.sh


# ------------------------------------------------------------------------------
# Steam
# ------------------------------------------------------------------------------
bash /ctx/phases/steam.sh


# ------------------------------------------------------------------------------
# Silverblue Setup
# ------------------------------------------------------------------------------
dnf5 install -y /ctx/rpms/silverblue-setup-1.0.0-13.fc45.x86_64.rpm

# ------------------------------------------------------------------------------
# Command Center
# ------------------------------------------------------------------------------
dnf5 install -y /ctx/rpms/spino-ujust-1.5.1-1.fc45.noarch.rpm

# ------------------------------------------------------------------------------
# Resolve the latest RPM even when GitHub denies anonymous API requests.
# ------------------------------------------------------------------------------
latest_github_rpm() {
    local repo=$1 pattern=$2 release tag paths
    local base="https://github.com/$repo/releases"

    if ! paths=$(curl -fsSL --retry 3 "https://api.github.com/repos/$repo/releases/latest" |
        jq -er '.assets[].browser_download_url | sub("^https://github.com"; "")'); then
        echo "GitHub API unavailable for $repo. Checking the latest release page." >&2
        release=$(curl -fsSLI --retry 3 -o /dev/null -w '%{url_effective}' "$base/latest") || return 1
        tag=${release#"$base/tag/"}
        if [[ $release == "$tag" || ! $tag =~ ^[a-zA-Z0-9._-]+$ ]]; then
            echo "Unexpected release redirect for $repo: $release" >&2
            return 1
        fi
        paths=$(curl -fsSL --retry 3 "$base/expanded_assets/$tag" |
            sed -n 's/.*href="\([^"]*\.rpm\)".*/\1/p') || return 1
    fi

    jq -Rer -s --arg repo "$repo" --arg pattern "$pattern" '
        split("\n") | map(select(startswith("/" + $repo + "/releases/download/"))
            | select(split("/") | length == 7 and (.[5] | test("^[a-zA-Z0-9._-]+$")) and (.[6] | test($pattern))))
        | unique
        | if length == 1 then "https://github.com" + .[0]
          else error("Expected one x86_64 RPM for \($repo), found \(length)") end
    ' <<< "$paths"
}

CHAIRLIFT_URL=$(latest_github_rpm frostyard/chairlift '^frostyard-chairlift-[0-9][0-9A-Za-z._-]*\.x86_64\.rpm$')
dnf5 install -y "$CHAIRLIFT_URL"

SYSTEMD_MANAGER_TUI_URL=$(latest_github_rpm matheus-git/systemd-manager-tui '^systemd-manager-tui[-_][0-9][0-9A-Za-z._-]*[._]x86_64\.rpm$')
dnf5 install -y "$SYSTEMD_MANAGER_TUI_URL"
