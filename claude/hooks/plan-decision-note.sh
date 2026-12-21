#!/usr/bin/env bash

# PostToolUse hook on ExitPlanMode: once you approve a plan, ask Claude to
# write a short decision note saying why, so the reasons outlive the session.
#
# - Notes go in ~/.claude/decisions/<repo>/<date>-<plan title>.md: private,
#   so client repos get no extra files.
# - <repo> is the git top-level folder's name, else the working folder's.
# - Runs only after approval: a rejected plan fails the tool call, and
#   PostToolUse hooks don't run on a failure.
# - CLAUDE_DECISION_NOTES=off turns it off.

[ "${CLAUDE_DECISION_NOTES:-on}" = off ] && exit 0

input=$(cat)
plan=$(jq -r '.tool_response.plan // .tool_input.plan // empty' <<<"$input")
[ -n "$plan" ] || exit 0

cwd=$(jq -r '.cwd // empty' <<<"$input")
top=$(git -C "${cwd:-.}" rev-parse --show-toplevel 2>/dev/null || echo "${cwd:-$PWD}")
repo=$(basename "$top")

title=$(sed -n 's/^# *//p' <<<"$plan" | head -1)
slug=$(tr '[:upper:]' '[:lower:]' <<<"${title:-plan}" | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g' | head -c 60)
note="$HOME/.claude/decisions/$repo/$(date +%F)-${slug:-plan}.md"

context="The plan \"${title:-untitled}\" was approved. Before starting the work, write a short decision note to $note, making its folder if needed. \
Keep it under 20 lines, as bullets: a \"# ${title:-title}\" heading and the date; \
Context, why this change is needed; Decision, what was chosen, including the user's answers to Decisions for you; \
Alternatives, what was not chosen and why; Consequences, what this commits us to or risks. \
Mention it in one line of your reply, then carry on with step 1."

jq -n --arg c "$context" '{
  hookSpecificOutput: {
    hookEventName: "PostToolUse",
    additionalContext: $c
  }
}'
