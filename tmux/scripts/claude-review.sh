#!/usr/bin/env bash

# Review Claude's changes with tuicr, and hand your comments back.  (prefix a v)
#
#   claude-review.sh <claude-pane-id>         open the split
#   claude-review.sh --run <claude-pane-id>   what the split runs
#
# Opens tuicr beside the Claude pane on the repo's uncommitted changes. In it:
#   c / C   comment on the line / file      v   select a range first
#   y       export the review               :q  quit
# On quitting, an exported review is pasted into Claude's prompt, not sent:
# read it, then press Enter there.

pane="${2:-$1}"

if [ "$1" != --run ]; then
  dir=$(tmux display -p -t "$pane" '#{pane_current_path}')
  tmux split-window -h -l 55% -t "$pane" -c "$dir" "$0 --run $pane"
  exit 0
fi

out=$(mktemp "${TMPDIR:-/tmp}/claude-review.XXXXXX")
trap 'rm -f "$out"' EXIT

if ! tuicr -w --stdout --no-update-check >"$out"; then
  echo 'tuicr could not open this folder (is it a git repository with changes?)'
  sleep 3
  exit 1
fi

if [ -s "$out" ]; then
  # Each export (y, and :q with comments) prints the whole review: keep the last.
  last=$(awk '/^## Session: /{buf=""} {buf=buf $0 "\n"} END{printf "%s", buf}' "$out")
  printf '%s' "$last" >"$out"
  # -p: a bracketed paste, so the review lands in the prompt as text and
  # nothing is sent until you press Enter.
  tmux load-buffer -b claude-review "$out"
  tmux paste-buffer -p -d -b claude-review -t "$pane"
  tmux select-pane -t "$pane"
  tmux display-message 'Review pasted into Claude: press Enter to send it'
  # tuicr keeps comments between runs; these are handed over, so the next
  # review starts clean. Its marks of reviewed files stay.
  session=$(sed -n 's/^## Session: //p' "$out" | head -1)
  [ -n "$session" ] && tuicr review clearc --session "$session" >/dev/null 2>&1
fi
