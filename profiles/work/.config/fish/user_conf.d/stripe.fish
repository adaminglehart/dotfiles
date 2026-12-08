echo "loading stripe config"
fish_add_path ~/stripe/space-commander/bin
set -gx CARGO_HOME "~/stripe/.cargo"
# The Stripe claude wrapper passes this as --permission-mode, which overrides
# permissions.defaultMode in ~/.claude/settings.json.
set -gx STRIPE_CLAUDE_PERMISSION_MODE bypassPermissions
