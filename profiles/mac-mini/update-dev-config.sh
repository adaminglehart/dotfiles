#!/bin/bash
set -euo pipefail

if [ "$(id -un)" != dev ]; then
    printf 'Run this command as dev.\n' >&2
    exit 1
fi

# Install the plugins as dev. Fisher writes to the local plugin list.
fish -c '
    for plugin in (command cat "$__fish_config_dir/fish_plugins")
        if not contains -- $plugin (fisher list)
            fisher update
            exit $status
        end
    end
'

config_dir="$HOME/.config/mac-mini"
repo="$HOME/dev/pi-config"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/pi-config"
mise --cd "$config_dir" trust "$config_dir/mise.toml"
mise --cd "$config_dir" bootstrap repos apply --yes

cd "$repo"
revision=$(git rev-parse HEAD)
if [ -s "$HOME/.pi/agent/settings.json" ] &&
    [ -f "$state_dir/revision" ] &&
    [ "$(cat "$state_dir/revision")" = "$revision" ]; then
    exit 0
fi

mise trust
mise install --yes
PI_BUILD_ENV=home mise exec -- just apply
mkdir -p "$state_dir"
printf '%s\n' "$revision" > "$state_dir/revision"
