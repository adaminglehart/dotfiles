environment := env_var_or_default("MISE_ENV", "home")
desktop := "MISE_CONFIG_DIR=" + quote(justfile_directory() / "profiles/desktop")

trust:
    mise trust

status:
    {{ desktop }} mise --env {{ environment }} bootstrap status

plan:
    {{ desktop }} mise --env {{ environment }} bootstrap plan

dry-run:
    {{ desktop }} mise --env {{ environment }} bootstrap --dry-run

packages-status:
    {{ desktop }} mise --env {{ environment }} bootstrap packages status

apply:
    {{ desktop }} mise --env {{ environment }} bootstrap

macos-status:
    {{ desktop }} mise --env {{ environment }} bootstrap macos defaults status

macos-dry-run:
    {{ desktop }} mise --env {{ environment }} bootstrap macos defaults apply --dry-run

macos-apply:
    {{ desktop }} mise --env {{ environment }} bootstrap macos defaults apply

login-shell:
    #!/usr/bin/env bash
    set -euo pipefail
    fish_bin="$(command -v fish)"
    if ! grep -Fqx "$fish_bin" /etc/shells; then
        printf '%s\n' "$fish_bin" | sudo tee -a /etc/shells >/dev/null
    fi
    chsh -s "$fish_bin"

setup: trust apply login-shell

machine-dotfiles profile mode="preview": (machine-bootstrap profile "dotfiles" mode)

machine-packages profile mode="preview": (machine-bootstrap profile "packages" mode)

[private]
machine-bootstrap profile part mode:
    #!/usr/bin/env bash
    set -euo pipefail
    profile={{ quote(profile) }}
    config_dir="$PWD/profiles/$profile"
    if [[ ! "$profile" =~ ^[a-z0-9][a-z0-9-]*$ || ! -f "$PWD/mise.$profile.toml" ]]; then
        printf 'Unknown machine profile: %s\n' "$profile" >&2
        exit 2
    fi
    unset MISE_GLOBAL_CONFIG_FILE
    # Do not load configuration from parent directories.
    export MISE_CONFIG_DIR="$config_dir" MISE_CEILING_PATHS="${PWD%/*}"
    export MISE_TRUSTED_CONFIG_PATHS="$PWD"
    if [ {{ quote(part) }} = packages ] && [ "$(id -un)" != "$(stat -f '%Su' /opt/homebrew)" ]; then
        printf 'Run this command as the Homebrew owner.\n' >&2
        exit 1
    fi
    part={{ quote(part) }}
    if [ "$part" = packages ]; then
        args=(--cd "$config_dir")
    else
        args=(--env "$profile")
    fi
    case {{ quote(mode) }} in
        preview) mise "${args[@]}" bootstrap "$part" apply --dry-run --verbose ;;
        apply) mise "${args[@]}" bootstrap "$part" apply ;;
        *) printf 'Use preview or apply.\n' >&2; exit 2 ;;
    esac
