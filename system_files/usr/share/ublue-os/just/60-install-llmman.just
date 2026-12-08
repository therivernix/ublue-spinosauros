# Install llmman and start its Homebrew service now and at login
spino-install-llmman:
    #!/usr/bin/env bash
    set -e

    brew install llmmanorg/tap/llmman
    brew services start llmmanorg/tap/llmman

# Install llmman Desktop and add it to the application menu
spino-install-llmman-desktop:
    #!/usr/bin/env bash
    set -e

    brew install --formula llmmanorg/tap/llmman-desktop
    desktop_prefix=$(brew --prefix llmmanorg/tap/llmman-desktop)
    desktop_file="$desktop_prefix/share/applications/llmman-desktop.desktop"
    applications_dir="${XDG_DATA_HOME:-$HOME/.local/share}/applications"

    if [[ ! -f "$desktop_file" ]]; then
        printf 'Homebrew launcher missing at %s\n' "$desktop_file" >&2
        exit 1
    fi

    mkdir -p -- "$applications_dir"
    ln -sfn -- "$desktop_file" "$applications_dir/llmman-desktop.desktop"
    gtk-launch llmman-desktop
