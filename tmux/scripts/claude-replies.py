#!/usr/bin/env python3
"""Helper for claude-replies.sh: pull Claude's replies out of a session
transcript and lay them out for reading.

  extract <transcript.jsonl> <dir>  write one <n>.md per reply into <dir> and
                                     print the list rows, newest first
  render <reply.md> <width>          the reply wrapped at <width>, with headings,
                                     **bold** and `code` coloured
  speak <reply.md>                   the reply as plain text for `say`: code
                                     blocks, tables and markdown marks left out

A reply is all the text Claude wrote between one prompt of yours and the next,
so the notes it leaves between tool calls come with the answer at the end.
A plan Claude asked you to approve comes as its own entries, one per ## section.
Other tool calls, tool output and subagents are left out.
"""

import json
import os
import re
import sys
import textwrap
from datetime import datetime

BOLD, CODE, DIM, HEAD, RESET = "\033[1m", "\033[36m", "\033[2m", "\033[1;34m", "\033[0m"
FG_RESET = "\033[39m"  # ends a code colour inside bold without ending the bold
LIST_ITEM = re.compile(r"^(\s*)([-*+]|\d+[.)])\s+")


def is_prompt(entry):
    """A turn starts at a prompt you typed, not at a tool result."""
    if entry.get("isMeta") or entry.get("isCompactSummary"):
        return False
    content = (entry.get("message") or {}).get("content")
    if isinstance(content, str):
        return True
    return isinstance(content, list) and any(
        isinstance(b, dict) and b.get("type") == "text" for b in content
    )


def when_of(timestamp):
    try:
        when = datetime.fromisoformat(timestamp.replace("Z", "+00:00"))
        return when.astimezone().strftime("%H:%M")
    except (ValueError, AttributeError):
        return "     "


def pending_plan(tool_input):
    """The plan of an ExitPlanMode call still waiting for your answer. The
    transcript has no result for it yet, so read it from its input or file."""
    if tool_input.get("plan"):
        return tool_input["plan"]
    paths = [tool_input.get("planFilePath") or ""]
    plans = os.path.expanduser("~/.claude/plans")
    if os.path.isdir(plans):
        files = [os.path.join(plans, f) for f in os.listdir(plans) if f.endswith(".md")]
        paths += sorted(files, key=os.path.getmtime, reverse=True)[:1]
    for path in paths:
        if path and os.path.isfile(path):
            with open(path, encoding="utf-8") as f:
                return f.read()
    return ""


def sections_of(plan):
    """A plan split at its ## headings; the title and TL;DR come first."""
    sections, lines = [], []
    for line in plan.strip().splitlines():
        if line.startswith("## ") and any(l.strip() for l in lines):
            sections.append("\n".join(lines).strip())
            lines = []
        lines.append(line)
    if any(l.strip() for l in lines):
        sections.append("\n".join(lines).strip())
    return sections


def heading_of(section):
    """The section's heading, or the plan's title for the first section."""
    first = section.splitlines()[0]
    return first.lstrip("#").strip() if first.startswith("#") else "Summary"


def extract(path, outdir):
    items, current, seen, plans = [], None, set(), {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            try:
                entry = json.loads(line)
            except ValueError:
                continue
            if entry.get("isSidechain"):
                continue
            kind = entry.get("type")
            content = (entry.get("message") or {}).get("content")
            if kind == "user" and is_prompt(entry):
                current = None
            elif kind == "user" and isinstance(content, list):
                # The answer to a plan: its result holds the plan you saw.
                for block in content:
                    if isinstance(block, dict) and block.get("tool_use_id") in plans:
                        result = entry.get("toolUseResult")
                        plan = plans.pop(block["tool_use_id"])
                        if isinstance(result, dict) and result.get("plan"):
                            plan["text"] = result["plan"]
            elif kind == "assistant":
                message = entry.get("message") or {}
                for block in message.get("content") or []:
                    if not isinstance(block, dict):
                        continue
                    if block.get("type") == "tool_use" and block.get("name") == "ExitPlanMode":
                        tool_input = block.get("input") or {}
                        plan = {
                            "kind": "plan",
                            "time": entry.get("timestamp", ""),
                            "text": tool_input.get("plan") or "",
                            "input": tool_input,
                        }
                        plans[block.get("id")] = plan
                        items.append(plan)
                        current = None
                        continue
                    if block.get("type") != "text":
                        continue
                    text = (block.get("text") or "").strip()
                    key = (message.get("id"), text)
                    if not text or key in seen:
                        continue
                    seen.add(key)
                    if current is None:
                        current = {"kind": "reply", "time": entry.get("timestamp", ""), "parts": []}
                        items.append(current)
                    current["parts"].append(text)

    # A plan with no answer yet is the one on screen now.
    for plan in plans.values():
        plan["text"] = plan["text"] or pending_plan(plan["input"])

    # Newest first, but a plan's sections stay in reading order, so Tab walks
    # down through the plan and then on to older replies.
    rows, n = [], 0
    replies = sum(1 for i in items if i["kind"] == "reply")
    count = replies
    for item in reversed(items):
        when = when_of(item["time"])
        if item["kind"] == "reply":
            n += 1
            with open(f"{outdir}/{n}.md", "w", encoding="utf-8") as f:
                f.write("\n\n".join(item["parts"]) + "\n")
            first = next((l for l in item["parts"][-1].splitlines() if l.strip()), "")
            first = re.sub(r"[*`#]", "", first).strip()
            rows.append(f"{n}\t{count:>3}/{replies}  {when}  {first}")
            count -= 1
            continue
        sections = sections_of(item["text"])
        for k, section in enumerate(sections, 1):
            n += 1
            with open(f"{outdir}/{n}.md", "w", encoding="utf-8") as f:
                f.write(section + "\n")
            title = heading_of(section)
            rows.append(f"{n}\t Plan {k}/{len(sections)}  {when}  {title}")
    print("\n".join(rows))


def style(text):
    """Colour **bold** and `code`; a span that wraps is reopened on each line."""
    def span(colour, inner, end=RESET):
        return colour + inner.replace("\n", end + "\n" + colour) + end

    text = re.sub(r"\*\*(.+?)\*\*", lambda m: span(BOLD, m.group(1)), text, flags=re.S)
    return re.sub(r"`([^`\n]+)`", lambda m: span(CODE, m.group(1), FG_RESET), text)


def render(path, width):
    out, in_code = [], False
    with open(path, encoding="utf-8") as f:
        lines = f.read().splitlines()
    for line in lines:
        if line.lstrip().startswith("```"):
            in_code = not in_code
            out.append(DIM + "─" * min(width, 40) + RESET)
        elif in_code:
            out.append(CODE + line + RESET)
        elif line.lstrip().startswith("|"):
            out.append(line)
        elif line.startswith("#"):
            if out and out[-1]:
                out.append("")
            out.append(HEAD + line.lstrip("#").strip() + RESET)
        elif not line.strip():
            out.append("")
        else:
            m = LIST_ITEM.match(line)
            indent = " " * (m.end() if m else len(line) - len(line.lstrip()))
            wrapped = textwrap.fill(
                line, width=width, subsequent_indent=indent,
                break_long_words=False, break_on_hyphens=False,
            )
            out.append(style(wrapped))
    # One blank line between blocks, never two.
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(out))
    print(text)


def speak(path):
    out, in_code = [], False
    with open(path, encoding="utf-8") as f:
        lines = f.read().splitlines()
    for line in lines:
        if line.lstrip().startswith("```"):
            in_code = not in_code
            continue
        if in_code or line.lstrip().startswith("|"):
            continue
        line = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", line)
        line = LIST_ITEM.sub("", line)
        line = re.sub(r"[*`#>]", "", line).strip()
        if line:
            # A pause at the end of each line, so bullets don't run together.
            out.append(line if line[-1] in ".:!?" else line + ".")
    print("\n".join(out))


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "extract":
        extract(sys.argv[2], sys.argv[3])
    elif cmd == "render":
        render(sys.argv[2], max(20, min(80, int(sys.argv[3]))))
    elif cmd == "speak":
        speak(sys.argv[2])
    else:
        sys.exit(__doc__)
