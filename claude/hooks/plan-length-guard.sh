#!/usr/bin/env bash

# PreToolUse hook on ExitPlanMode: send a plan back to Claude when the part
# above its appendix is longer than one screen, so it shortens it before you
# have to read it.
#
# - Counts the non-blank lines above the first "## Appendix" heading.
# - Budget: 40 lines, or CLAUDE_PLAN_BUDGET. CLAUDE_PLAN_GUARD=off turns it off.
# - Sends a plan back at most twice. After that it goes through to you with a
#   note of how long it is, so a plan that has to be long can't loop forever.
#
# The rules the plan must follow are in claude/CLAUDE.md, "Plan length and shape".

[ "${CLAUDE_PLAN_GUARD:-on}" = off ] && exit 0

input=$(cat)
plan=$(jq -r '.tool_input.plan // empty' <<<"$input")
[ -n "$plan" ] || exit 0

budget=${CLAUDE_PLAN_BUDGET:-40}
lines=$(awk '/^#+[[:space:]]+Appendix/ { exit } NF { n++ } END { print n + 0 }' <<<"$plan")

# Attempts are counted per session and plan file.
key=$(jq -r '"\(.session_id) \(.tool_input.planFilePath // "")"' <<<"$input" | shasum | cut -c1-16)
state="${TMPDIR:-/tmp}/claude-plan-guard.$key"

if [ "$lines" -le "$budget" ]; then
  rm -f "$state"
  exit 0
fi

tries=$(cat "$state" 2>/dev/null || echo 0)
if [ "$tries" -ge 2 ]; then
  rm -f "$state"
  jq -n --arg m "Plan is $lines lines above its appendix, over the $budget-line budget. Sent back twice, so it's shown as it is." \
    '{systemMessage: $m}'
  exit 0
fi
echo $((tries + 1)) >"$state"

reason="This plan has $lines non-blank lines above its appendix. The budget is $budget, so it fits one screen. \
Rewrite the plan file to the \"Plan length and shape\" rules in CLAUDE.md, then call ExitPlanMode again: \
TL;DR, Decisions for you, Structure, then at most 8 one-line Steps. \
Move code, file-by-file notes, test lists and risks under a \"## Appendix\" heading at the end. \
If the work is big, plan phase 1 in full and list later phases one line each."

jq -n --arg r "$reason" '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "deny",
    permissionDecisionReason: $r
  }
}'
