### BEGIN STRIPE
# All Stripe related shell configuration
# is at ~/.stripe/shellinit/bash_profile and is
# persistently managed by Chef. You shouldn't
# remove this unless you don't want to load
# Stripe specific shell configurations.
#
# Feel free to add your customizations in this
# file (~/.bash_profile) after the Stripe config
# is sourced.
if [[ -f ~/.stripe/shellinit/bash_profile ]]; then
  source ~/.stripe/shellinit/bash_profile
fi
### END STRIPE
# Source .bashrc for consistent PATH setup
[ -f "$HOME/.bashrc" ] && source "$HOME/.bashrc"


# Added by Antigravity CLI installer
export PATH="/Users/adaminglehart/.local/bin:$PATH"
