################################################################################
# ZSH configuration
################################################################################

# Exit early for non-interactive shells
[[ -o interactive ]] || return

DISABLE_AUTO_TITLE="true" # Disable auto-setting terminal title.
COMPLETION_WAITING_DOTS="true" # Display red dots whilst waiting for completion.
DISABLE_UNTRACKED_FILES_DIRTY="true" # Disable marking untracked files
INC_APPEND_HISTORY="true"
HISTFILE=${ZDOTDIR:-$HOME}/.zsh_history # Persist history
HISTSIZE=1000000
SAVEHIST=1000000
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'

# Ensure no duplicates are recorded in the history
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS

# Disable highlight of pastes text
zle_highlight=('paste:none')

# Enabled features
setopt autocd extendedglob nomatch menucomplete interactive_comments

# Disable ctrl-s to freeze terminal.
[[ -t 0 ]] && stty stop undef

# Unset defaults
unsetopt correct_all BEEP

# Colors
autoload -Uz colors && colors

################################################################################
# Command Completions
################################################################################

autoload -Uz compinit

# User-installed completion scripts (e.g. wt). Must precede `compinit` so it
# indexes them on the first run.
fpath=("${ZDOTDIR:-$HOME}/completions" $fpath)
# asdf completions (must be added to fpath before compinit)
fpath=(${ASDF_DATA_DIR:-$HOME/.asdf}/completions $fpath)

zstyle ':completion:*' completer _complete
zstyle ':completion:*' matcher-list '' 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' '+l:|=* r:|=*'
zmodload zsh/complist

# Include hidden files
_comp_options+=(globdots)

# Cache compinit (only rebuild dump once per day)
if [[ -f $ZDOTDIR/.zcompdump(#qNmh-24) ]]; then
  compinit -C
else
  compinit
fi

################################################################################
# Plugins and packages
################################################################################

source "$ZDOTDIR/user/packages.sh"

zsh_add_plugin "zsh-users/zsh-autosuggestions"
zsh_add_plugin "zsh-users/zsh-history-substring-search"
zsh_add_plugin "hlissner/zsh-autopair"
zsh_add_plugin "zsh-users/zsh-syntax-highlighting" # Must be last

zsh_add_config "config/vim-mode.sh"
zsh_add_config "config/exports.sh"
zsh_add_config "config/aliases.sh"
zsh_add_config "config/fzf.sh"

################################################################################
# Imports
################################################################################

zsh_add_file "$HOME/secrets.sh" # Shhhh, don't commit secrets

################################################################################
# Misc
################################################################################

# Ensure ssh key is added (only on login shells, in background)
if [[ -o login && -f ~/.ssh/id_rsa ]]; then
  (ssh-add -l &>/dev/null || ssh-add -q --apple-use-keychain ~/.ssh/id_rsa) &!
fi

ulimit -Sn 10240 # Increase the default number of sockers (helps with rspec tests in Chrome)

################################################################################
# Extras
################################################################################

# Cache eval output for faster startup (regenerate with: rm ~/.cache/zsh/*)
function _cached_eval() {
  local name=$1; shift
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
  local cache_file="$cache_dir/$name.zsh"
  if [[ ! -f "$cache_file" || ! -s "$cache_file" ]]; then
    mkdir -p "$cache_dir"
    "$@" > "$cache_file"
  fi
  source "$cache_file"
}

source "$ZDOTDIR/user/prompt.sh"
_cached_eval fzf fzf --zsh

# wt's shell function: wt new/switch/sync/init, reeve init, and esana once its
# agent exits, change this shell's folder instead of opening a nested shell.
command -v wt >/dev/null && eval "$(wt shell-init reeve esana)"

# reeve's shell hook: in a local-runtime worktree, exports its env (database,
# Redis, port) as you cd, so a plain bin/rails c or rspec uses its database.
# Loads the file reeve shell-init --cache wrote, without running reeve; that
# file asks reeve again once reeve has changed or moved. Not _cached_eval:
# that never refreshes.
command -v reeve >/dev/null && {
  . "${XDG_CACHE_HOME:-$HOME/.cache}/reeve/shell-init.sh" 2>/dev/null ||
    eval "$(command reeve shell-init --cache)"
}

[ -x /opt/homebrew/bin/zsh-patina ] && eval "$(/opt/homebrew/bin/zsh-patina activate)"

# wt's tab completion
eval "$(wt completion zsh)"