#!/usr/bin/env bash

# Read Claude's replies one at a time.  (prefix a r)
#
# Opens on the newest reply in the Claude pane you pressed it in, wrapped at
# 80 columns with headings and **bold** coloured. Tool calls are left out,
# except plans: each plan comes one ## section at a time, top to bottom.
#   Tab / Shift-Tab   older / newer reply   (also j / k)
#   Space / b         page down / up through a long reply
#   s                 read the reply aloud; s again stops
#   q / Esc           close
# It reads the session's transcript file, so it shows the replies written up to
# when you open it.
#
# Arg: the tty of the pane the key was pressed in (#{pane_tty}).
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
  fi
  python3 -I "$helper" speak "$work/$n.md" >"$work/say.txt"
  nohup say -f "$work/say.txt" >/dev/null 2>&1 &
  echo "$! $n" >"$pidfile"
  exit 0
fi

fail() { echo "$1"; sleep 2; exit 1; }

command -v fzf >/dev/null 2>&1 || fail 'fzf not installed'

# The claude process on the pane's tty gives the session id; Claude Code
# writes ~/.claude/sessions/<pid>.json for each running session.
tty="${1#/dev/}"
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

# --no-tmux and --no-multi: ~/.fzfrc opens fzf in its own popup and binds Tab to multi-select.
printf '%s\n' "$rows" | fzf \
  --no-tmux --no-multi --ansi --no-input --no-sort --layout=reverse \
  --delimiter='\t' --with-nth=2 \
  --header='Tab older · Shift-Tab newer · Space/b page · s read aloud · q close' \
  --preview="python3 -I '$helper' render '$work'/{1}.md \$FZF_PREVIEW_COLUMNS" \
  --preview-window='down,85%,border-top' \
  --bind="tab:down,shift-tab:up,j:down,k:up" \
  --bind="space:preview-page-down,b:preview-page-up" \
  --bind="s:execute-silent('$dir/claude-replies.sh' --say '$work' {1})" \
  --bind="q:abort,enter:ignore,focus:change-preview-label:" \
  >/dev/null
exit 0
