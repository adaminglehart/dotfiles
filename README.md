# Dotfiles

Personal dotfiles managed with [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html).

## Environment-Based Configuration

Select the `home` or `work` desktop profile with `MISE_ENV`:

```bash
MISE_ENV=home just dry-run
MISE_ENV=work just dry-run
```

The desktop configuration is in `profiles/desktop/`. The Mac mini bootstrap
uses `mise.mac-mini.toml` and does not load the desktop configuration.

## Quick Start

```bash
# Preview all changes first
MISE_ENV=home just dry-run

# Set up a machine after you review the preview
MISE_ENV=home just setup
```

## Homelab Mac Mini

The Mac mini keeps Zsh as the login shell. Interactive SSH sessions start
Fish. Non-interactive commands continue to use Zsh. The `dev` account runs
Fish and Pi without administrator access.

### Install the Fish packages

Run these commands in the dotfiles checkout on the Mac mini as `adam`, the
Homebrew owner:

```bash
(
  cd profiles/mac-mini || exit 1
  unset MISE_GLOBAL_CONFIG_FILE
  export MISE_CONFIG_DIR="$PWD" MISE_CEILING_PATHS="${PWD%/*}"
  /opt/homebrew/bin/mise bootstrap packages apply --dry-run
)
```

After you review the result, run the same command without `--dry-run`.

### Enable automatic updates

Use [mise pull mode](https://mise.jdx.dev/bootstrap/pull.html) for dotfiles.
Before installation, make sure `/usr/bin/git --version` and `/usr/bin/ssh -V`
work. Install Apple's Command Line Tools if system Git is missing. Install
mise 2026.12.0 or newer from a verified release at `/usr/local/libexec/mise`.
The executable and its parent directories must be owned by root and must not
be writable by group or other users. Do not use the Homebrew binary for the
root service.

Put the approved SSH public signing key in an allowed signers file. The
`main` branch must contain this configuration, and its head must have a valid
signature from that key. Run this command as `adam` with `--dry-run` first.
Remove `--dry-run` only after you review the result:

```bash
sudo /usr/local/libexec/mise bootstrap pull install --dry-run \
  --repo https://github.com/adaminglehart/dotfiles.git --ref main \
  --allowed-signers ./allowed_signers --env mac-mini --user dev --interval 30m
```

The first run starts when you install the service. Check it with
`/usr/local/libexec/mise bootstrap pull status`. Sign each dotfiles commit
that becomes the head of `main`. A signed dotfiles commit can run code as
root, so review it before you sign it.

A separate launchd job runs as `dev` every 30 minutes. It installs the Fish
plugins, uses `[bootstrap.repos]` to keep `~/dev/pi-config` on `main`, and runs
`PI_BUILD_ENV=home just apply` when the Pi configuration revision changes.
It does not overwrite local edits to that checkout. Use `/login` in Pi for
provider access. The setup does not copy credentials.

Do not run `just setup` on the Mac mini. Homebrew package changes are a
separate step for `adam`, not part of the pull service.

## Structure

```
├── mise.mac-mini.toml        # Mac mini pull profile
├── home/                    # Symlinked sources; mirrors paths under ~
│   ├── .config/             # → ~/.config/
│   ├── .local/              # → ~/.local/
│   └── ...
├── templates/               # Rendered environment-specific dotfiles
├── private/                 # Copy-mode private dotfiles
├── profiles/work/           # Work-only dotfile sources
├── profiles/desktop/        # Desktop bootstrap configuration
├── profiles/mac-mini/       # Fish packages and Pi update configuration
└── Justfile                 # Bootstrap and focused management commands
```

## Stack

| **Category** | **Tool** |
|----------|------|
| Shell | Fish |
| Prompt | Starship |
| Editor | Zed |
| Terminal | Ghostty |
| Multiplexer | Zellij |
| Version Manager | mise |
| Secrets | 1Password (SSH signing & auth) |

## Common Commands

```bash
# Set MISE_ENV=work on a work machine. It defaults to home in Just recipes.
just status                # Inspect bootstrap state
just plan                  # Show the resource plan
just dry-run               # Preview without changing the machine
just apply                 # Apply packages, dotfiles, tools, and the final task

# Manage only dotfiles
mise --env home bootstrap dotfiles status
mise --env home bootstrap dotfiles apply --dry-run --verbose

# Inspect packages without installing them
mise --env home bootstrap packages status
mise --env work bootstrap packages status
```

## Notes

- `mise bootstrap` requires mise 2026.8.5 or newer.
- The `setup` recipe runs mise bootstrap, applies the declared macOS defaults, and sets Fish as the login shell.
- Mise does not support host-scoped defaults. The bootstrap task applies the two retained host-scoped Image Capture and battery-percentage settings.
- `profiles/desktop/config.toml` manages desktop Homebrew formulae and casks through mise.
- The first package changeover on an existing machine requires a separate review: mise cannot take ownership of casks that Homebrew already owns.
- SSH authentication and commit signing use 1Password
- Pi agent configuration moved to separate repo: `~/dev/pi-config`
- See `AGENTS.md` for AI assistant guidance
