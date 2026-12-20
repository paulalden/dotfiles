#!/usr/bin/env bash

# Read Claude's replies one at a time.  (prefix a r)
#
# Opens on the newest reply in the Claude pane you pressed it in, wrapped at
# 80 columns with headings and **bold** coloured. Tool calls are left out,
# except plans: each plan comes one ## section at a time, top to bottom.
#   Tab / Shift-Tab   older / newer reply   (also j / k)
#   Space / b         page down / up through a long reply (also PgDn / PgUp)
#   s                 read the reply aloud, the line being read tinted;
#                     s again stops
#   q / Esc           close
# It reads the session's transcript file, so it shows the replies written up to
# when you open it.
#
# Re-entrant: fzf calls it with --say <n> for the s key.

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
helper="$dir/claude-replies.py"

# s: stop the reply being read; start this one unless it was the one reading.
if [ "$1" = --say ]; then
  work="$2" n="$3" pidfile="$2/say.pid"
  if [ -f "$pidfile" ]; then
    read -r pid was <"$pidfile"
    kill "$pid" 2>/dev/null
    rm -f "$pidfile"
    [ "$was" = "$n" ] && exit 0
    # Let it clear its tint before the next reply sets one.
    while kill -0 "$pid" 2>/dev/null; do sleep 0.05; done
  fi
  nohup python3 -I "$helper" read "$work" "$n" >/dev/null 2>&1 &
  echo "$! $n" >"$pidfile"
  exit 0
fi

fail() { echo "$1"; sleep 2; exit 1; }

command -v fzf >/dev/null 2>&1 || fail 'fzf not installed'

# The claude process on the pane's tty gives the session id; Claude Code
# writes ~/.claude/sessions/<pid>.json for each running session.
# display-popup doesn't expand #{pane_tty} in its command, so ask tmux: from
# inside the popup, its current pane is the one the key was pressed in.
tty=$(tmux display -p '#{pane_tty}')
tty="${tty#/dev/}"
pid=$(ps -t "$tty" -o pid=,command= 2>/dev/null | awk '
  { n = split($2, p, "/"); if (p[n] == "claude") { print $1; exit } }')
[ -n "$pid" ] || fail 'No Claude session in this pane'

sid=$(jq -r '.sessionId // empty' "$HOME/.claude/sessions/$pid.json" 2>/dev/null)
[ -n "$sid" ] || fail 'Could not find the session for this pane'

transcript=$(ls "$HOME"/.claude/projects/*/"$sid".jsonl 2>/dev/null | head -1)
[ -n "$transcript" ] || fail 'Could not find the transcript for this session'

work=$(mktemp -d "${TMPDIR:-/tmp}/claude-replies.XXXXXX")
cleanup() {
  [ -f "$work/say.pid" ] && kill "$(cut -d' ' -f1 "$work/say.pid")" 2>/dev/null
  rm -rf "$work"
}
trap cleanup EXIT

rows=$(python3 -I "$helper" extract "$transcript" "$work")
[ -n "$rows" ] || fail 'No replies yet'

# The keys under a rule, below the reply: fzf leaves those rows free (--height)
# and clears them as it starts, so they're drawn once it has, and on resize.
lines=$(tput lines)
rule=$(printf '─%.0s' $(seq 1 $(($(tput cols) - 4))))
keys="printf '\0337\033[$((lines - 1));3H\033[38;2;70;79;98m%s\033[${lines};3H\033[38;2;146;156;176m%s\033[0m\0338' \
'$rule' 'Tab older  ·  S-Tab newer  ·  Space down  ·  b up  ·  s speak/stop  ·  q close' >/dev/tty"
clear

# --no-tmux and --no-multi: ~/.fzfrc opens fzf in its own popup and binds Tab to multi-select.
printf '%s\n' "$rows" | fzf \
  --no-tmux --no-multi --ansi --no-input --no-sort --layout=reverse \
  --height=$((lines - 2)) --delimiter='\t' --with-nth=2 \
  --style=minimal --listen="$work/fzf.sock" \
  --list-border=rounded --list-label=' Replies ' --color='list-label:#929cb0' \
  --pointer='▏' --color='current-bg:#3a475b,current-fg:#eceff4,pointer:#88c0d0,list-fg:#929cb0' \
  --ellipsis='·· ' --scrollbar='▏▏' --color='scrollbar:#88c0d0,preview-scrollbar:#88c0d0' \
  --preview="python3 -I '$helper' render '$work'/{1}.md \$FZF_PREVIEW_COLUMNS" \
  --preview-window='down,75%,border-top,noinfo' --color='preview-border:#2e3440' \
  --bind="start:execute-silent($keys),resize:execute-silent($keys)" \
  --bind="tab:down,shift-tab:up,j:down,k:up" \
  --bind="space:preview-page-down,b:preview-page-up,pgdn:preview-page-down,pgup:preview-page-up" \
  --bind="s:execute-silent('$dir/claude-replies.sh' --say '$work' {1})" \
  --bind="q:abort,enter:ignore,focus:change-preview-label:" \
  >/dev/null
exit 0
