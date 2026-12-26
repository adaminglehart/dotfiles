#!/bin/bash
set -euo pipefail

cd "$HOME"
mise install --yes

# Install the Fish plugins. Fisher writes to the local plugin list.
fish -c '
    if not functions -q fisher
        curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
    end
    for plugin in (command cat "$__fish_config_dir/fish_plugins")
        if not contains -- $plugin (fisher list)
            fisher update
            exit $status
        end
    end
'

# This checkout is only for deployment. Work in ~/dev/pi-config.
repo="$HOME/.local/share/pi-config"
state_dir="$HOME/.local/state/pi-config"

if [ ! -d "$repo/.git" ]; then
    git clone --branch main https://github.com/adaminglehart/pi-config.git "$repo"
fi
git -C "$repo" fetch origin main
git -C "$repo" reset --hard origin/main

cd "$repo"
revision=$(git rev-parse HEAD)
if [ -s "$HOME/.pi/agent/settings.json" ] &&
    [ "$(cat "$state_dir/revision" 2>/dev/null)" = "$revision" ]; then
    exit 0
fi

mise trust
mise install --yes
mise upgrade --yes "npm:@earendil-works/pi-coding-agent"
PI_BUILD_ENV=home mise exec -- just apply
mkdir -p "$state_dir"
printf '%s\n' "$revision" > "$state_dir/revision"
