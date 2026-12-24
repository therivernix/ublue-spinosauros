#!/usr/bin/bash

IMAGE="ghcr.io/therivernix/ublue-spinosauros"

function list_tags() {
  local filter="$1"

  skopeo list-tags "docker://${IMAGE}" \
    | jq -r '.Tags[]' \
    | grep -E --color=never "$filter" \
    | sort -rV
}

echo "Current image:"
rpm-ostree status | grep -i "ostree-image"

echo

REBASE_TARGET="${IMAGE}:latest"

confirm() {
    if [[ ${SPINO_GUI:-} == 1 ]]; then
        local answer
        read -rp "$1 [y/N]: " answer && [[ "$answer" == y ]]
    else
        gum confirm "${@:2}" "$1"
    fi
}

if confirm "Would you like to pin to a specific build date?" --default=no; then
    echo "Fetching available builds..."

    # Adjust this depending on your tag format
    filter="latest-[0-9]{8}"

    valid_tags=( $(list_tags "$filter") )

    if [[ "${#valid_tags[@]}" -eq 0 ]]; then
        echo "No dated builds found for ${IMAGE}"
        exit 1
    fi

    if [[ ${SPINO_GUI:-} == 1 ]]; then
        printf 'Build: %s\n' "${valid_tags[@]}"
        read -rp "Select build: " selected_tag || exit 1
        [[ "$selected_tag" == cancel ]] && exit 125
        printf '%s\n' "${valid_tags[@]}" | grep -Fxq -- "$selected_tag" || exit 1
    else
        selected_tag="$(gum choose cancel "${valid_tags[@]}")"
    fi

    [[ "$selected_tag" == "cancel" || "$selected_tag" == "" ]] && exit 0

    REBASE_TARGET="${IMAGE}:${selected_tag}"
fi


if ! confirm "Confirm rebase to ${REBASE_TARGET}?"; then
    [[ ${SPINO_GUI:-} == 1 ]] && exit 125
    exit 1
fi


if grep -q "^LockLayering=true" /etc/rpm-ostreed.conf; then
    pkexec bootc switch --enforce-container-sigpolicy "${REBASE_TARGET}"
else
    rpm-ostree rebase ostree-image-signed:docker://"${REBASE_TARGET}"
fi
