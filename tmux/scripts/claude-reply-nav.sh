#!/usr/bin/env bash

# Move between Claude's replies in a Claude pane, in copy mode.  (prefix a k)
#
#   claude-reply-nav.sh start|older|newer|say <pane-id>
#
# start  enters copy mode and highlights the newest reply
# newer  (Tab) highlights the reply below the highlighted one
# older  (Shift-Tab) highlights the reply above the cursor
# say    (s) reads the highlighted reply aloud; s again stops
#
# The cc-readable-transcript mod ends each piece of Claude's text with a
# "└──── 17:48:16 ─" line, and draws a │ down the left of every line of it,
# blank lines included. Tool rows have the │ too, but an empty line separates
# them from the text. So a reply is the unbroken run of │ lines just above a
# timed border, plus the border. It's put at the top of the screen, so you
# start reading at the same place each time.
#
# Copy mode shows the pane as it was when it began, but Claude may print more
# after that. So the pane's text is captured once per copy-mode visit, kept in a
# file named by the @claude_reply_snap pane option, and every jump is worked out
# against that copy. The pane-mode-changed hook in keybindings.conf clears the
# option when copy mode ends.

action="$1" pane="$2"
[ -n "$pane" ] || exit 1
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

msg() { tmux display-message -t "$pane" -d 1500 "$1"; }

# The snapshot: "<history size> <file>". Taken on the first key of the visit.
snapshot() {
  local snap
  snap=$(tmux show -pqv -t "$pane" @claude_reply_snap)
  if [ -n "$snap" ] && [ -f "${snap#* }" ]; then
    echo "$snap"
    return
  fi
  # One file per pane, written over on each visit.
  local file="${TMPDIR:-/tmp}/claude-reply-nav.${pane#%}" hsize
  hsize=$(tmux display -p -t "$pane" '#{history_size}')
  tmux capture-pane -p -S - -E - -t "$pane" >"$file"
  tmux set -p -t "$pane" @claude_reply_snap "$hsize $file"
  echo "$hsize $file"
}

# Print "<start> <end>" line numbers (from 0 at the top of the history) of the
# reply to highlight, given the cursor's line and the direction.
pick() {
  local file="$1" cursor="$2" dir="$3"
  perl -CSD -Mutf8 -ne '
    BEGIN { ($cursor, $dir) = splice(@ARGV, 1, 2); $run = -1 }
    chomp;
    my $n = $. - 1;
    if (/^\s*│/) {
      $run = $n if $run < 0;
    } else {
      push @r, [$run < 0 ? $n : $run, $n] if /^\s*└─+ \d\d:\d\d(:\d\d)? ─\s*$/;
      $run = -1;
    }
    END {
      my $hit;
      if ($dir eq "older") { for (@r) { $hit = $_ if $_->[1] < $cursor } }
      else { for (@r) { if ($_->[0] > $cursor) { $hit = $_; last } } }
      print "$hit->[0] $hit->[1]\n" if $hit;
    }
  ' "$file" "$cursor" "$dir"
}

# Move the copy-mode cursor by a number of lines, up or down.
move() {
  local by="$1"
  if [ "$by" -gt 0 ]; then
    tmux send -t "$pane" -N "$by" -X cursor-down
  elif [ "$by" -lt 0 ]; then
    tmux send -t "$pane" -N "$((-by))" -X cursor-up
  fi
}

jump() {
  local dir="$1" snap hsize file cursor range start end
  snap=$(snapshot) hsize="${snap%% *}" file="${snap#* }"
  cursor=$(tmux display -p -t "$pane" '#{e|+:#{e|-:'"$hsize"',#{scroll_position}},#{copy_cursor_y}}')
  range=$(pick "$file" "$cursor" "$dir")
  if [ -z "$range" ]; then
    [ "$dir" = older ] && msg 'No older reply' || msg 'No newer reply'
    return
  fi
  read -r start end <<<"$range"
  # Select from the reply's end up to its start, so the cursor finishes on the
  # first line, then scroll that line to the top.
  tmux send -t "$pane" -X clear-selection
  move $((end - cursor))
  tmux send -t "$pane" -X select-line
  move $((start - end))
  tmux send -t "$pane" -X start-of-line
  tmux send -t "$pane" -X scroll-top
}

case "$action" in
  start)
    tmux copy-mode -t "$pane"
    tmux send -t "$pane" -X history-bottom
    tmux send -t "$pane" -X end-of-line
    # From the very bottom, "older" is the newest reply.
    jump older
    ;;
  older | newer)
    jump "$action"
    ;;
  say)
    pidfile="${TMPDIR:-/tmp}/claude-reply-nav.say.pid"
    if [ -f "$pidfile" ]; then
      kill "$(cat "$pidfile")" 2>/dev/null
      rm -f "$pidfile"
      exit 0
    fi
    [ "$(tmux display -p -t "$pane" '#{selection_present}')" = 1 ] || {
      msg 'Highlight a reply first'
      exit 0
    }
    snap=$(snapshot) hsize="${snap%% *}" file="${snap#* }"
    # Selection rows count from the top of the history, like the snapshot.
    from=$(tmux display -p -t "$pane" '#{selection_start_y}')
    to=$(tmux display -p -t "$pane" '#{selection_end_y}')
    width=$(tmux display -p -t "$pane" '#{pane_width}')
    sed -n "$((from + 1)),$((to + 1))p" "$file" \
      | perl "$dir/copy-clean.pl" claude "$width" \
      | perl -CSD -pe 's/[*`#]//g; s/^\s*[-•]\s+//; s/([^.:!?\s])\s*$/$1./' >"$file.say"
    # Its pid is say's: the helper replaces itself with say, in the voice and
    # at the rate set in System Settings.
    nohup python3 -I "$dir/claude-replies.py" say "$file.say" >/dev/null 2>&1 &
    echo $! >"$pidfile"
    ;;
esac
