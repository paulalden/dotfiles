#!/usr/bin/env bash

# Stop hook: when Claude finishes a turn, commit what it changed, with your
# prompt as the message, so `git log` reads as a step-by-step story of the
# session. Squash the commits before pushing.
#
# - Opt-in per repo: git config claude.commitPerTurn true
#   (git config --unset claude.commitPerTurn to stop). Off everywhere else.
# - Commits everything git doesn't ignore, new files included.
# - Skips a repo mid-merge, mid-rebase or mid-cherry-pick, and one with
#   nothing to commit. The repo's own commit hooks still run.

input=$(cat)
cwd=$(jq -r '.cwd // empty' <<<"$input")
cd "${cwd:-.}" 2>/dev/null || exit 0

[ "$(git config --bool claude.commitPerTurn 2>/dev/null)" = true ] || exit 0

gitdir=$(git rev-parse --git-dir 2>/dev/null) || exit 0
for busy in MERGE_HEAD rebase-merge rebase-apply CHERRY_PICK_HEAD REVERT_HEAD; do
  [ -e "$gitdir/$busy" ] && exit 0
done

[ -n "$(git status --porcelain)" ] || exit 0

# Your latest prompt: the newest user entry that holds text, not a tool
# result, a command's output or a system note.
transcript=$(jq -r '.transcript_path // empty' <<<"$input")
prompt=""
if [ -f "$transcript" ]; then
  prompt=$(tail -r "$transcript" | jq -r 'select(.type == "user" and (.isMeta | not))
    | .message.content
    | if type == "string" then . else (map(select(.type == "text")) | .[0].text // empty) end
    | select(. != "" and (startswith("<") | not))' 2>/dev/null |
    awk 'NF { print; exit }')
fi
subject="Claude: ${prompt:-turn}"
# A subject line of at most 72 characters, cut at a word.
[ "${#subject}" -gt 72 ] && subject="$(sed -E 's/^(.{1,69})([[:space:]].*)?$/\1/' <<<"$subject")..."

git add -A && git commit -q -m "$subject" -m "Committed by the commit-per-turn hook; squash before pushing." >/dev/null 2>&1
exit 0
