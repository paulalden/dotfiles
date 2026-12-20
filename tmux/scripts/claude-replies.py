#!/usr/bin/env python3
"""Helper for claude-replies.sh: pull Claude's replies out of a session
transcript and lay them out for reading.

  extract <transcript.jsonl> <dir>  write one <n>.md per reply into <dir> and
                                     print the list rows, newest first
  render <reply.md> <width>          the reply wrapped at <width>, with headings,
                                     **bold** and `code` coloured
  read <dir> <n>                     read reply <n> aloud a line at a time,
                                     tinting that line in the popup's preview
  say <text>                         read <text> aloud in the voice and at the
                                     rate set in System Settings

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
SPOKEN = "\033[48;2;67;76;94m"  # the line being read aloud: Nord's #434c5e behind it
QUIET = "\033[38;2;97;109;133m"  # a list row's number and time: Nord grey10
WIDTH = 80  # the widest a reply is wrapped; the popup is wider
PREVIEW = "down,75%,border-top,noinfo"  # keep in step with claude-replies.sh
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
            rows.append(f"{n}\t{QUIET}{count:>2}  {when}{RESET}  {first}")
            count -= 1
            continue
        sections = sections_of(item["text"])
        for k, section in enumerate(sections, 1):
            n += 1
            with open(f"{outdir}/{n}.md", "w", encoding="utf-8") as f:
                f.write(section + "\n")
            title = heading_of(section)
            rows.append(f"{n}\t{QUIET}    {when}{RESET}  Plan {k}/{len(sections)} · {title}")
    print("\n".join(rows))


def style(text):
    """Colour **bold** and `code`; a span that wraps is reopened on each line."""
    def span(colour, inner, end=RESET):
        return colour + inner.replace("\n", end + "\n" + colour) + end

    text = re.sub(r"\*\*(.+?)\*\*", lambda m: span(BOLD, m.group(1)), text, flags=re.S)
    return re.sub(r"`([^`\n]+)`", lambda m: span(CODE, m.group(1), FG_RESET), text)


def layout(path, width, hi=None):
    """The reply wrapped at <width>, and the row source line <hi> starts on.
    That line is drawn on a tint, padded to <width>."""
    out, in_code, mark = [], False, "\x00"
    with open(path, encoding="utf-8") as f:
        lines = f.read().splitlines()
    for i, line in enumerate(lines):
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
            head = line.lstrip("#").strip()
            if i == hi:
                out.append(mark + SPOKEN + HEAD + head.ljust(width) + RESET)
            else:
                out.append(HEAD + head + RESET)
        elif not line.strip():
            out.append("")
        else:
            m = LIST_ITEM.match(line)
            indent = " " * (m.end() if m else len(line) - len(line.lstrip()))
            wrapped = textwrap.fill(
                line, width=width, subsequent_indent=indent,
                break_long_words=False, break_on_hyphens=False,
            )
            if i == hi:
                # The tint on every row, kept through the colours' own resets.
                padded = "\n".join(row.ljust(width) for row in wrapped.split("\n"))
                styled = style(padded).replace(RESET, RESET + SPOKEN)
                rows = (SPOKEN + row + RESET for row in styled.split("\n"))
                out.append(mark + "\n".join(rows))
            else:
                out.append(style(wrapped))
    # One blank line between blocks, never two.
    text = re.sub(r"\n{3,}", "\n\n", "\n".join(out))
    row = next((k for k, r in enumerate(text.split("\n")) if r.startswith(mark)), 0)
    return text.replace(mark, ""), row


def render(path, width):
    """Print the reply; the line being read aloud, if any, on a tint."""
    hi = None
    try:
        with open(os.path.join(os.path.dirname(path), "speaking")) as f:
            n, i = f.read().split()
        if n == os.path.basename(path)[: -len(".md")]:
            hi = int(i)
    except (OSError, ValueError):
        pass
    print(layout(path, width, hi)[0])


def spoken(path):
    """(source line, text to say) for each line worth reading aloud: code
    blocks, tables and markdown marks left out."""
    in_code = False
    with open(path, encoding="utf-8") as f:
        lines = f.read().splitlines()
    for i, line in enumerate(lines):
        if line.lstrip().startswith("```"):
            in_code = not in_code
            continue
        if in_code or line.lstrip().startswith("|"):
            continue
        line = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", line)
        line = LIST_ITEM.sub("", line)
        line = re.sub(r"[*`#>]", "", line).strip()
        if line:
            yield i, line


def voice():
    """`say` options for the voice and rate chosen in System Settings >
    Accessibility > Spoken Content. Plain `say` doesn't use that voice."""
    import plistlib
    import subprocess

    found = subprocess.run(
        ["defaults", "export", "com.apple.speech.voice.prefs", "-"], capture_output=True
    )
    prefs = plistlib.loads(found.stdout) if found.returncode == 0 else {}
    if not prefs.get("SelectedVoiceName"):
        return []
    args = ["-v", prefs["SelectedVoiceName"]]
    # Rates are kept per voice, by creator and id; an id may be stored signed.
    chosen = (prefs.get("SelectedVoiceCreator"), prefs.get("SelectedVoiceID", 0) % 2**32)
    for creator, id_, rate in prefs.get("VoiceRateDataArray", []):
        if (creator, id_ % 2**32) == chosen:
            args += ["-r", str(rate)]
    return args


def fzf(work, action):
    """Send an action to the popup's fzf, through its --listen socket."""
    import socket

    body = action.encode()
    try:
        with socket.socket(socket.AF_UNIX) as sock:
            sock.settimeout(1)
            sock.connect(os.path.join(work, "fzf.sock"))
            sock.sendall(
                b"POST / HTTP/1.1\r\nHost: fzf\r\nContent-Length: %d\r\n\r\n" % len(body)
                + body
            )
            sock.recv(1024)
    except OSError:
        pass


def read_aloud(work, n):
    """Read reply <n> aloud a line at a time, tinting the line being read and
    scrolling it into view. Stops on SIGTERM (s again, or closing the popup)."""
    import signal
    import subprocess

    path, state = f"{work}/{n}.md", f"{work}/speaking"
    args, saying = voice(), None

    def stop(*_):
        if saying:
            saying.kill()
        if os.path.exists(state):
            os.remove(state)
        fzf(work, f"change-preview-window({PREVIEW})+refresh-preview")
        sys.exit(0)

    signal.signal(signal.SIGTERM, stop)
    for i, text in spoken(path):
        with open(state, "w") as f:
            f.write(f"{n} {i}")
        row = layout(path, WIDTH, i)[1]
        # Two rows of what came before stay in view above it.
        fzf(work, f"change-preview-window({PREVIEW},+{max(1, row - 1)})+refresh-preview")
        saying = subprocess.Popen(["say", *args, text])
        saying.wait()
    stop()


def say(path):
    """Replace this process with `say` reading <path>, in the chosen voice."""
    os.execvp("say", ["say", "-f", path, *voice()])


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "extract":
        extract(sys.argv[2], sys.argv[3])
    elif cmd == "render":
        render(sys.argv[2], max(20, min(WIDTH, int(sys.argv[3]))))
    elif cmd == "read":
        read_aloud(sys.argv[2], sys.argv[3])
    elif cmd == "say":
        say(sys.argv[2])
    else:
        sys.exit(__doc__)
