#!/usr/bin/env bash
# brew-upgrade.sh: brew:upgrade:all in a hidden tmux session, with a small
# notifier at the top right of the window, as Snacks' in Neovim. It grows a
# row for each package brew upgrades, ticked once brew moves past it, then
# one for each step after, and closes itself a moment after the last.
# prefix t u starts it (keybindings.conf); again shows its output, where a
# sudo prompt can be answered; after a failure, its log.
#
#   brew-upgrade.sh steps           the upgrade itself, here, as the alias runs it
#   brew-upgrade.sh start WINDOW    the upgrade in the hidden session, and the
#                                   notifier floating in WINDOW
#   brew-upgrade.sh run             what the hidden session runs
#   brew-upgrade.sh notify BORDER   what the notifier runs; BORDER is the rows
#                                   tmux counts its border as, 2 or 0
#
# @brew_upgrade holds running, done or failed, for the status line's badge
# and prefix t u: done clears itself after a moment, failed once its log is
# seen.
set -u

export PATH="/opt/homebrew/bin:$PATH"

SESSION=brew-upgrade
CACHE="$HOME/.cache"
LOG="$CACHE/brew-upgrade.log"
# The step the upgrade is on: brew, nvim, yabai, then done or failed.
STATE="$CACHE/brew-upgrade.state"
self="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"

# The notifier's width, border included; the most rows it grows to; how
# long it stays once done.
WIDTH=34
MAX_ROWS=12
DONE_SECONDS=4
FAILED_SECONDS=8
# Kitty palette slots: Nord yellow, green, red and grey.
YELLOW='\e[38;5;27m'
GREEN='\e[38;5;28m'
RED='\e[38;5;29m'
GREY='\e[38;5;21m'
PLAIN='\e[0m'

said() {
  mkdir -p "$CACHE"
  printf '%s\n' "$1" >"$STATE"
}

# Each step runs though the one before failed, as the alias ran them; the
# result is brew's.
steps() {
  local status

  said brew
  brew upgrade
  status=$?

  echo
  echo '› Syncing Neovim plugins'
  said nvim
  nvim --headless '+Lazy! sync' +qa >/dev/null 2>&1

  echo '› Restarting yabai'
  said yabai
  yabai --stop-service
  yabai --start-service

  sketchybar --trigger brew_update

  return "$status"
}

run() {
  local status

  mkdir -p "$CACHE"

  # script(1) keeps a terminal for brew, so its colours stay and a sudo
  # prompt can be answered, and logs what it prints: as it prints it, with
  # -t 0, for the notifier, not every 30 seconds.
  script -q -t 0 "$LOG" "$self" steps
  status=$?

  if ((status == 0)); then
    said 'done'
    tmux set -g @brew_upgrade 'done'
    # The badge goes once the notifier has shown the result.
    tmux run-shell -b -d "$((DONE_SECONDS + 1))" \
      "tmux if -F '#{==:#{@brew_upgrade},done}' 'set -gu @brew_upgrade'"
  else
    said failed
    tmux set -g @brew_upgrade failed
  fi
}

# brew's log as text: its escape codes gone, \e[?25h among them, and each
# line it drew over with a carriage return a line of its own.
logged() { tr '\r' '\n' <"$LOG" 2>/dev/null | sed $'s/\x1b\\[[0-9;?]*[A-Za-z]//g'; }

# The packages brew has started on, in order: one "==> Upgrading NAME"
# line each, not its "==> Upgrading 3 outdated packages:".
packages() { logged | sed -nE 's/^==> Upgrading ([^ ]+)$/\1/p' | awk '!seen[$0]++'; }

# Whether brew waits for your password: its last line asks for it.
asks() { logged | grep -v '^[[:space:]]*$' | tail -1 | grep -q 'Password:'; }

# Before it upgrades anything, brew downloads it all.
fetching() { logged | grep -qE '^==> (Downloading|Fetching)'; }

# How far the upgrade is: the steps in order.
reached() {
  case $1 in
  brew) echo 1 ;;
  nvim) echo 2 ;;
  yabai) echo 3 ;;
  *) echo 4 ;;
  esac
}

notify() {
  local border=${1:-0} frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏) tick=0 shown left top width window
  local stage=brew step names=() asking='' downloading='' gone='' spin i n room=$((WIDTH - 5))
  local -a marks texts

  # No cursor in it.
  printf '\e[?25l'

  # Its rows inside the border, and where it is.
  read -r shown left top width window < <(tmux display -p -t "$TMUX_PANE" \
    '#{pane_height} #{pane_left} #{pane_top} #{pane_width} #{window_id}')

  while :; do
    read -r stage <"$STATE" 2>/dev/null || stage=brew
    step=$(reached "$stage")

    # Every half second: brew's packages, whether it asks for a password,
    # and whether the upgrade is still there at all.
    if ((tick % 5 == 0)); then
      names=()
      while IFS= read -r i; do names+=("$i"); done < <(packages)
      asking='' downloading=''
      ((step == 1)) && asks && asking=1
      ((step == 1 && ${#names[@]} == 0)) && fetching && downloading=1
      tmux has-session -t "=$SESSION" 2>/dev/null || gone=1
    fi

    spin="${YELLOW}${frames[tick % ${#frames[@]}]}${PLAIN}"
    marks=()
    texts=()

    # Each package: ticked once brew is past it.
    for ((i = 0; i < ${#names[@]}; i++)); do
      if ((step == 1 && i == ${#names[@]} - 1)); then
        marks+=("$spin")
      else
        marks+=("${GREEN}✔${PLAIN}")
      fi
      texts+=("${names[i]}")
    done

    if ((${#names[@]} == 0)); then
      if ((step == 1)) && [[ -n $downloading ]]; then
        marks+=("$spin") texts+=('Downloading upgrades')
      elif ((step == 1)); then
        marks+=("$spin") texts+=('Checking for upgrades')
      else
        marks+=("${GREEN}✔${PLAIN}") texts+=('Homebrew up to date')
      fi
    fi

    [[ -n $asking ]] && marks+=("${YELLOW}⚿${PLAIN}") texts+=('Needs your password · prefix t u')

    if ((step == 2)); then
      marks+=("$spin") texts+=('Syncing Neovim plugins')
    elif ((step > 2)); then
      marks+=("${GREEN}✔${PLAIN}") texts+=('Neovim plugins synced')
    fi

    if ((step == 3)); then
      marks+=("$spin") texts+=('Restarting yabai')
    elif ((step > 3)); then
      marks+=("${GREEN}✔${PLAIN}") texts+=('yabai restarted')
    fi

    [[ $stage == failed ]] && marks+=("${RED}✘${PLAIN}") texts+=('Failed · prefix t u')
    [[ -n $gone && $step -lt 4 ]] && marks+=("${RED}✘${PLAIN}") texts+=('Upgrade stopped')

    # The newest rows, under a count of those left out.
    n=${#texts[@]}
    if ((n > MAX_ROWS)); then
      marks=("${GREY}…${PLAIN}" "${marks[@]:n-MAX_ROWS+1}")
      texts=("$((n - MAX_ROWS + 1)) more" "${texts[@]:n-MAX_ROWS+1}")
      n=$MAX_ROWS
    fi

    # Grown first, so drawing a row never scrolls it. tmux 3.7 shrinks the
    # tiled pane under a floating one it resizes, and never gives the rows
    # back: there, a new notifier as tall as needed takes this one's place.
    if ((n != shown)); then
      if ((border > 0)); then
        tmux resize-pane -t "$TMUX_PANE" -y "$((n + border))"
      else
        tmux new-pane -d -x "$width" -y "$n" -X "$left" -Y "$top" -t "$window" "$self notify 0"
        exit 0
      fi
      shown=$n
    fi

    printf '\e[H'
    for ((i = 0; i < n; i++)); do
      ((${#texts[i]} > room)) && texts[i]="${texts[i]:0:room-1}…"
      ((i > 0)) && printf '\n'
      printf '\e[K %b %s' "${marks[i]}" "${texts[i]}"
    done

    case $stage in
    done)
      sleep "$DONE_SECONDS"
      exit 0
      ;;
    failed)
      sleep "$FAILED_SECONDS"
      exit 0
      ;;
    esac

    if [[ -n $gone ]]; then
      sleep "$FAILED_SECONDS"
      exit 0
    fi

    tick=$((tick + 1))
    sleep 0.1
  done
}

start() {
  local window=$1 width

  tmux has-session -t "=$SESSION" 2>/dev/null && return 0

  said brew
  : >"$LOG"
  tmux set -g @brew_upgrade running
  tmux new-session -d -s "$SESSION" -x 120 -y 40 "$self run"
  # Seen only through the popup, which has its own title.
  tmux set -t "$SESSION" status off

  # Floating at the top right of the window, a column in from its edge,
  # leaving the pane you are in active.
  width=$(tmux display -p -t "$window" '#{window_width}')

  # tmux 3.8 titles it on its border, keeps it above a zoomed pane, and
  # counts the border in its size and place. A server started on 3.7 has
  # none of that: its size and place are the inside's.
  if tmux list-commands new-pane | grep -q 'border-lines'; then
    tmux new-pane -d -A -B single -T Homebrew -x "$WIDTH" -y 3 \
      -X "$((width - WIDTH - 1))" -Y 0 -t "$window" "$self notify 2"
  else
    tmux new-pane -d -x "$((WIDTH - 2))" -y 1 \
      -X "$((width - WIDTH))" -Y 1 -t "$window" "$self notify 0"
  fi
}

case ${1:-} in
steps) steps ;;
start) start "${2:-}" ;;
run) run ;;
notify) notify "${2:-0}" ;;
*)
  echo 'usage: brew-upgrade.sh steps | start WINDOW | run | notify BORDER' >&2
  exit 2
  ;;
esac
