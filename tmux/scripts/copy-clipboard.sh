#!/usr/bin/env bash

# copy-pipe target for copy mode. Like pbcopy, but leaves the clipboard alone
# when tmux pipes in nothing. A copy-pipe with no selection (stray click,
# focus click, double-click on blank space) makes plain pbcopy empty the
# system clipboard, so the next paste finds nothing.

text=$(cat; printf x)
text=${text%x}

# Copies from a Claude Code pane, or carrying Claude's ⏺ or the old ▌ bar (a
# transcript left in the scrollback after Claude exits), go through
# copy-clean.pl, from the cc-readable-transcript plugin, to drop the bar and
# line numbers and rejoin wrapped lines. The bar is now │, which tables and
# tree output also start lines with, so it can't mark a copy alone. Other copies pass through untouched, and so does
# any copy the cleaner fails on.
read -r cmd width pid < <(tmux display-message -p '#{pane_current_command} #{pane_width} #{pane_pid}' 2>/dev/null)
# Claude Code started by a script (esana-bug, say) shares the script's
# process group, so tmux names the pane after the script. Look for claude in
# the group the pane's terminal is running.
if [[ $cmd != claude && -n $pid ]]; then
  group=$(ps -o tpgid= -p "$pid" 2>/dev/null | tr -d ' ')
  [[ -n $group ]] && pgrep -g "$group" -x claude >/dev/null 2>&1 && cmd=claude
fi
if [[ $cmd == claude || $text == *▌* || $text == *⏺* ]]; then
  if clean=$(printf '%s' "$text" | perl "$HOME/Personal/repos/cc-readable-transcript/bin/copy-clean.pl" "$cmd" "$width" && printf x); then
    text=${clean%x}
  fi
fi

[[ -n $text ]] && printf '%s' "$text" | pbcopy
exit 0
