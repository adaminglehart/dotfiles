# config.fish uses mise tools before it activates mise.
fish_add_path ~/.local/share/mise/shims

set -gx PI_BUILD_ENV home

# Ansible writes this file. It contains only the keys that Pi needs.
if test -r ~/.config/dev-vm/secrets.env
    while read -l line
        set -l pair (string split -m 1 = -- $line)
        set -gx $pair[1] $pair[2]
    end <~/.config/dev-vm/secrets.env
    set -gx PI_CLAUDE_CODE_LITELLM_BASE_URL https://litellm.inglehart.io
    set -gx PI_CLAUDE_CODE_LITELLM_API_KEY $LITELLM_PI_API_KEY
end
