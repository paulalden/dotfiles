#!/usr/bin/env bash
# brew-upgrade.sh: brew:upgrade:all in a hidden tmux session, watched from a
# small popup in the top right (prefix t u, in keybindings.conf).
#
#   brew-upgrade.sh steps   the upgrade itself, here, as the alias runs it
#   brew-upgrade.sh start   the upgrade in the hidden session, unless running
#   brew-upgrade.sh run     what that session runs: the steps, logged, then
#                           the result, held until a key is pressed
#
# The status line shows ⟳ brew while it runs, then ✔ or ✘ brew until its
# result is closed; @brew_upgrade holds running, done or failed.
set -u

export PATH="/opt/homebrew/bin:$PATH"

SESSION=brew-upgrade
LOG="$HOME/.cache/brew-upgrade.log"
self="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"

# Each step runs though the one before failed, as the alias ran them; the
# result is brew's.
steps() {
  local status

  brew upgrade
  status=$?

  echo
  echo '› Syncing Neovim plugins'
  nvim --headless '+Lazy! sync' +qa >/dev/null 2>&1

  echo '› Restarting yabai'
  yabai --stop-service
  yabai --start-service

  sketchybar --trigger brew_update

  return "$status"
}

# A message on every tmux client, as no one client started the session.
told() {
  local client

  tmux list-clients -F '#{client_name}' 2>/dev/null | while read -r client; do
    tmux display-message -c "$client" -d 5000 "$1"
  done
}

run() {
  local status

  tmux set -g @brew_upgrade running
  mkdir -p "${LOG%/*}"

  # script(1) keeps a terminal for brew, so its colours stay and a sudo
  # prompt can be answered, and logs what it prints.
  script -q "$LOG" "$self" steps
  status=$?

  echo
  if ((status == 0)); then
    tmux set -g @brew_upgrade 'done'
    told 'brew: upgrade done ✔'
    printf 'Done. Press any key to close.'
  else
    tmux set -g @brew_upgrade failed
    told "brew: upgrade failed ✘ ($status). prefix t u shows it."
    printf 'Failed (%s). Log: %s. Press any key to close.' "$status" "$LOG"
  fi

  read -rsn1
  tmux set -gu @brew_upgrade
}

start() {
  tmux has-session -t "=$SESSION" 2>/dev/null && return 0

  tmux new-session -d -s "$SESSION" -x 120 -y 40 "$self run"
  # Seen only through the popup, which has its own title.
  tmux set -t "=$SESSION" status off
}

case ${1:-} in
steps) steps ;;
start) start ;;
run) run ;;
*)
  echo 'usage: brew-upgrade.sh steps | start | run' >&2
  exit 2
  ;;
esac
