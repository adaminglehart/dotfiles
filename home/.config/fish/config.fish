set debug_mode false

function debug -a msg --inherit-variable debug_mode

    if $debug_mode
        echo $msg
    end
end

debug starting

# Add user functions directory
set -p fish_function_path ~/.config/fish/user_functions

# Source user conf.d files
for file in ~/.config/fish/user_conf.d/*.fish
    source $file
end

### Path

fish_add_path bin
fish_add_path ~/bin
fish_add_path ~/.local/bin
fish_add_path /usr/local/opt/coreutils/libexec/gnubin
fish_add_path ~/.orbstack/bin
fish_add_path /usr/local/opt/libpq/bin
fish_add_path ~/.orbstack/bin
fish_add_path /usr/local/bin
fish_add_path /usr/local/opt/libpq/bin
fish_add_path ~/.orbstack/bin

# NodeJS
# fish_add_path node_modules/.bin
fish_add_path ~/.bun/bin

if command -q brew
    brew shellenv fish | source
else if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv fish | source
end

debug "configuring fish"

set fish_greeting ""

set -gx TERM xterm-256color

# theme
set -g theme_color_scheme terminal-dark
set -g fish_prompt_pwd_dir_length 1
set -g theme_display_user yes
set -g theme_hide_hostname no
set -g theme_hostname always

# Use white text in Rex instead of the terminal default.
if test "$TERM_PROGRAM" = rex
    set -g fish_color_normal ffffff
    set -g fish_color_command ffffff
end

set -g fish_escape_delay_ms 1000
set -g fish_sequence_key_delay_ms 1000

debug "setting aliases"

# aliases
alias ls "ls -p -G"
alias la "ls -A"
alias ll "ls -l"
alias lla "ll -A"

## git
alias g git
# alias ga "git add"
alias gs "git status"
alias gts "gt modify && gt submit --stack --update-only"

alias y yarn
alias npr "npm run"
alias ccat /bin/cat
alias cat bat
alias now "gdate +%s%3N"

alias tar gtar

alias t tmux
alias n nvim
alias z zed

alias kub kubectl
alias tf terraform
alias tg terragrunt

debug "setting up homebrew"

if set -q HOMEBREW_PREFIX; and test -x "$HOMEBREW_PREFIX/opt/rustup/bin/rustup"
    fish_add_path "$HOMEBREW_PREFIX/opt/rustup/bin"
end

debug "setting env vars"

set --export FZF_DEFAULT_OPTS '--cycle --layout=reverse --border --height=90% --preview-window=wrap --marker="*"'
# set -g FZF_DEFAULT_COMMAND '' # use rg or something

if command -q code
    set -gx EDITOR code
else if command -q nvim
    set -gx EDITOR nvim
else
    set -gx EDITOR vi
end

# Use the macOS default ssh-agent; 1Password keys are handled per-host
# via IdentityAgent in ~/.ssh/config
# set -gx SSH_AUTH_SOCK ~/Library/Group\ Containers/2BUA8C4S2C.com.1password/t/agent.sock

if test -f "$HOME/.cargo/env.fish"
    source "$HOME/.cargo/env.fish"
end

set -gx PRISMA_SKIP_POSTINSTALL_GENERATE true

# Go
set -g GOPATH $HOME/go
fish_add_path $GOPATH/bin

#
debug "OS-specific settings"

switch (uname)
    case Darwin
        source (dirname (status --current-filename))/config-osx.fish
    case Linux
        source (dirname (status --current-filename))/config-linux.fish
    case '*'
        source (dirname (status --current-filename))/config-windows.fish
end

set LOCAL_CONFIG (dirname (status --current-filename))/config-local.fish
if test -f $LOCAL_CONFIG
    source $LOCAL_CONFIG
end

# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

if test $SIMPLE_MODE
    export STARSHIP_CONFIG="$HOME/.config/starship-simple.toml"
else
    export STARSHIP_CONFIG="$HOME/.config/starship.toml"
end

starship init fish | source

debug "setting completions"

zoxide init fish --cmd cd | source

if test $(which kubectl)
    kubectl completion fish | source
end

if test $(which talosctl)
    talosctl completion fish | source
end

if test $(which direnv)
    direnv hook fish | source
end

if test $(which mise)
    mise completion fish | source
    mise activate fish | source
end

if command -q fnox; and fnox --version >/dev/null 2>&1
    fnox completion fish | source
    fnox activate fish | source
end

debug done
if test -x "$HOME/dev/terraform/scripts/privy-kubectl"
    alias privy-kubectl "$HOME/dev/terraform/scripts/privy-kubectl"
    alias k "$HOME/dev/terraform/scripts/privy-kubectl"
end

set -gx PATH "$HOME/.local/bin" $PATH
