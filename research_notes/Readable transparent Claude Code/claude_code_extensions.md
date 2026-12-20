# Claude Code extensions for readable, structured output (as of Dec 2026)

Overlap key: user already has cc-readable-transcript (framed replies, quiet tool rows, Nord theme), cc-code-map (changed-symbols pane, /walkthrough), i-have-adhd (action-first output), context-mode, understand-anything, timestamps plugin, custom statusline script.

## What official Claude Code features help readability?

### Takeaway
Claude Code now ships real accessibility settings (screen reader mode, magnifier cursor, reduced motion, colorblind themes), five built-in output styles including a short "Concise" style, an automatic one-line session recap plus `/recap`, and a documented mods API (panes, band above the prompt, redraw of messages/tool rows). Several of these are zero-install settings changes the user may not have switched on.

### Cited Findings
**Accessibility settings** — [Accessibility docs](https://code.claude.com/docs/en/accessibility.md)
- `axScreenReader: true` (or `--ax-screen-reader`, or `CLAUDE_AX_SCREEN_READER=1`) renders the interface as plain text for screen readers; it is opt-in and project settings cannot turn it on. — [Accessibility docs](https://code.claude.com/docs/en/accessibility.md)
- Changelog entry "Screen reader mode for Claude Code" (generally available, July 2026). — [Claude changelog](https://claude.com/changelog/claude-code-screen-reader-mode); third-party FAQ says added in v2.1.208, 13 July 2026 — [ClaudeLog](https://claudelog.com/faqs/what-is-screen-reader-mode-in-claude-code/) (unverified date)
- `prefersReducedMotion: true` gives "reduced or no spinners, shimmer, and other animations". — [Accessibility docs](https://code.claude.com/docs/en/accessibility.md)
- `theme` includes colorblind-friendly `dark-daltonized` and `light-daltonized`; pick via `/theme`. — [Accessibility docs](https://code.claude.com/docs/en/accessibility.md)
- `CLAUDE_CODE_ACCESSIBILITY=1` keeps the terminal cursor visible for magnifiers such as macOS Zoom; from v2.1.218 the cursor also follows the highlighted row in `/config` and `/plugin`. — [Accessibility docs](https://code.claude.com/docs/en/accessibility.md)
- A VoiceOver issue (box-drawing characters read aloud) was opened Mar 2026 and closed as resolved Apr 2026. — [claudeissues mirror of #36782](https://claudeissues.com/issue/36782-accessibility-box-drawing-characters-are-read-aloud-by-voiceover-making-output-v)

**Output styles** — [Output styles docs](https://code.claude.com/docs/en/output-styles.md)
- Built-in styles: Default, Proactive, Concise, Explanatory, Learning. Switch with `/output-style <name>` or `/config` → Output style. — [Output styles docs](https://code.claude.com/docs/en/output-styles.md)
- "Concise" instructs Claude to keep responses short by default; Explanatory and Learning produce longer responses (more output tokens). — [Output styles docs](https://code.claude.com/docs/en/output-styles.md)
- Explanatory adds `Insight` blocks; Learning adds the same Insights and leaves `TODO(human)` spots for the user to write, then stops and waits. — [Output styles docs](https://code.claude.com/docs/en/output-styles.md)
- Custom styles are Markdown files in `~/.claude/output-styles` (user) or `.claude/output-styles` (project). Frontmatter: `name`, `description`, `keep-coding-instructions` (keep the engineering prompt while changing how Claude talks), `force-for-plugin` (plugin styles only; auto-applies when plugin enabled and overrides user `outputStyle`). — [Output styles docs](https://code.claude.com/docs/en/output-styles.md)
- Conflict: the official `explanatory-output-style` plugin README says it "recreates the deprecated Explanatory output style as a SessionStart hook", while the current docs list Explanatory as built-in. The plugin README is probably stale. — [claude-plugins-official/explanatory-output-style](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/explanatory-output-style) vs [Output styles docs](https://code.claude.com/docs/en/output-styles.md)
- The official marketplace also has `learning-output-style`. — [claude-plugins-official plugins dir](https://github.com/anthropics/claude-plugins-official/tree/main/plugins)

**Session recap / transcript / fullscreen**
- After you step away (≥3 min since last turn, terminal unfocused, ≥3 turns) Claude Code shows a one-line recap when you return; `/recap` generates one on demand; capped at 400 characters; on by default, toggle in `/config` → Session recap. — [Interactive mode docs](https://code.claude.com/docs/en/interactive-mode.md)
- `/tui fullscreen` switches to fullscreen rendering (alternate screen); `/tui default` returns to classic renderer, which keeps the conversation in native scrollback so `Cmd+f` and tmux copy mode work. `CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN=1` forces classic. — [Fullscreen docs](https://code.claude.com/docs/en/fullscreen.md)
- `Ctrl+o` toggles transcript mode; in fullscreen, you enter transcript mode first to hand content back to terminal search. — [Fullscreen docs](https://code.claude.com/docs/en/fullscreen.md)

**Status line**
- Status line supports multiple lines (each echo = a row), ANSI colours, `padding`, `refreshInterval` (seconds, min 1) and `hideVimModeIndicator`. — [Statusline docs](https://code.claude.com/docs/en/statusline.md)

**Mods API**
- Mods draw into "render sites": a pane (sidebar in wide fullscreen terminal, framed region above the prompt otherwise), the band above the prompt, toast, log line, status line; they can also redraw messages, tool-call rows and the spinner. Claude Code fires `ui.render` before drawing each site. — [Mods interface docs](https://code.claude.com/docs/en/plugins/mods/interface.md)
- Element gallery: Text, Markdown, Link, Code (incl. as a diff), Box, Button, Input, Select, Raster, Svg, Image. — [Mods gallery](https://code.claude.com/docs/en/plugins/mods/gallery.md)
- `Image` works inside tmux from v2.1.310 with tmux ≥3.3 inside kitty ≥0.28 when `focus-events` and `allow-passthrough` are on (Claude in a pane, not a popup). Relevant to this user's kitty+tmux setup. — [Mods gallery](https://code.claude.com/docs/en/plugins/mods/gallery.md)

### Inferences
- Quick wins for a dyslexic reader with no install: `prefersReducedMotion: true` (less visual noise), `/output-style concise` (or a custom style), leave session recap on, and try `/tui fullscreen` for the mod pane layout. The daltonized themes are for colour vision, not dyslexia, but they may be worth trying for contrast.
- A custom output style with `keep-coding-instructions: true` is the official, cheapest way to encode dyslexia-friendly formatting rules (short paragraphs, verdict first, lists over prose). This overlaps with i-have-adhd's output shaping, so the user should pick one, not stack conflicting instructions.
- cc-readable-transcript already uses the same "redraw messages / tool rows" render sites that prismantis uses (see below).

### Gaps
- I found no official "brief mode" or "verbose" setting tied to readability in the pages I read. I did not check `verbose` in the settings reference.
- No official dyslexia-specific guidance or font setting. Font is controlled by the terminal (Kitty), not Claude Code.
- I did not confirm whether a custom user theme file format exists beyond the built-in `theme` values.

## What community plugins, skills and output styles exist for summarised, plain-language, structured output?

### Takeaway
The strongest finds are plainly (an output style built for scanning), Claude Style Patch (a CLAUDE.md prose-style section), and visual-explainer (turns complex output into HTML pages). Official plugins such as receipts and project-artifact create summaries outside the terminal.

### Cited Findings
- **plainly** (t10ko/plainly): output style that "rewrites the system prompt so every reply arrives pre-structured for scanning". Rules: answer first; plain words by default; one idea per block; tradeoffs as tables, steps as numbered lists, caveats as callouts; no process narration ("let me check…"). Uses `keep-coding-instructions: true`. Install: `/plugin marketplace add t10ko/plainly` → `/plugin install plainly@plainly` → `/output-style plainly:Plainly`. Applies per project by default. 4 stars, last push 2026-12-11, created 2026-08-26. **Overlap: high with i-have-adhd (action-first). Closest match to the user's need.** — [plainly README](https://github.com/t10ko/plainly)
- **Claude Style Patch** (andrewroxby/claude-style-patch): a drop-in CLAUDE.md section that bans prose habits, for example announcing a point before making it and colon-hinged sentences. 167 stars, last push 2026-10-17. Install: paste into CLAUDE.md. — [GitHub](https://github.com/andrewroxby/claude-style-patch); listed in [awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code) "Writing & Prose Quality"
- **Avoid AI Writing** (conorbronsdon/avoid-ai-writing): skill that audits and rewrites prose to remove "AI-isms" (49+ pattern categories). It targets written documents more than chat replies. — [awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code)
- **visual-explainer** (nicobailon/visual-explainer): agent skill/plugin that generates rich HTML pages or slide decks for diagrams, diff reviews, plan audits, data tables and project recaps. 11,830 stars, last push 2026-11-25. **Overlap: partial with understand-anything (visual explanations) and cc-code-map (diff review).** — [GitHub](https://github.com/nicobailon/visual-explainer)
- **Archify** (tt-a1i/archify): skill generating interactive architecture/workflow/sequence/data-flow diagrams as standalone HTML. **Overlaps understand-anything.** — [awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code)
- **receipts** (official): generates a personal Claude Code impact report from your session transcripts (sessions, files and lines touched, commits, PRs). Install from `claude-plugins-official`. — [README](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/receipts)
- **project-artifact** (official): generates a "living status page" for a multi-workstream project as a tabbed HTML file, published as a private claude.ai artifact, with an always-visible "Next steps" strip. — [README](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/project-artifact)
- **theme-examples** (official): 38 animated backdrop scenes for the *desktop* app window; motion stops when the system asks for reduced motion. Not for the terminal. — [README](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/theme-examples)
- **hesreallyhim/awesome-claude-code-output-styles-that-i-really-like**: a separate output-style collection. A search summary flagged parts of it as written in a sensational tone, so read it critically. — [GitHub](https://github.com/hesreallyhim/awesome-claude-code-output-styles-that-i-really-like)
- **claude-code-hooks-mastery** (disler): hooks tutorial repo with an output-styles collection section. 4,015 stars, last push 2026-03-04 (possibly stale). — [GitHub](https://github.com/disler/claude-code-hooks-mastery)

### Inferences
- plainly is the most directly relevant install. It overlaps i-have-adhd, so try it alone for a week, not both together.
- Claude Style Patch is cheap to trial because it is just text in `~/.claude/CLAUDE.md`, and it would cut "throat-clearing" prose.

### Gaps
- I found no plugin aimed explicitly at dyslexia. A search for an accessibility-specific output style found none.
- I did not verify the session-report official plugin: its README returned 404, though it is listed in the plugins directory.

## What mods (ui.render, panes, band above the prompt) exist in the wild?

### Takeaway
There is now a reviewed mods directory, statuslin.es/mods, which you can add as a marketplace. Its listing and awesome-claude-code's "Mods" section show a handful of mods that improve readability or transparency. prismantis is the closest to cc-readable-transcript.

### Cited Findings
- **statuslin.es mods directory**: "Plugins that change how Claude Code looks and works, ranked by installs"; previews are recorded from real output; every version is reviewed and the install is pinned to the reviewed commit. Add with `/plugin marketplace add https://statuslin.es/marketplace.json`. — [statuslin.es/mods](https://statuslin.es/mods)
- **prismantis** (NahumLitvin/prismantis): redraws replies so that mermaid becomes real charts and flowcharts, tables get coloured headers and aligned numbers, code gets a language header and Prism highlighting, prompts and replies appear as chat bubbles, and tool rows are quiet ("Ran npm test", "Read src/app.ts"). 18 themes, copy buttons (tables as Markdown/HTML, diagrams as PNG). Requires CC ≥2.1.287. Install: `/plugin marketplace add NahumLitvin/prismantis` → `/plugin install prismantis@prismantis` → `/prismantis setup`. 574 stars, last push 2026-12-18. **Overlap: HIGH with cc-readable-transcript (both redraw replies and tool rows; the two would probably conflict over the same render sites).** — [GitHub](https://github.com/NahumLitvin/prismantis); [statuslin.es](https://statuslin.es/mods)
- **Filetree** (@data-goblin): "an IDE-style file tree for Claude Code that shows what Claude is doing and where in files", 30 installs. **Overlap: partial with cc-code-map.** — [statuslin.es/mods](https://statuslin.es/mods)
- **Flightdeck** (@scasella): live agent dashboard with main model vitals, every permission check, subagent cards and swimlanes, "a turn receipt and a session log", 20 installs. Transparency-oriented; no overlap with the user's tools apart from timestamps. — [statuslin.es/mods](https://statuslin.es/mods)
- **Context Bar** (@hamzafer): context window as a stacked colour bar above the prompt, 25 installs. — [statuslin.es/mods](https://statuslin.es/mods)
- **Better Prompt** (@bpstack): Haiku rewrites your draft prompt, shows it above the prompt, and you choose whether to use it, 27 installs. It helps on the input side (spelling and clarity of prompts), which may help a dyslexic writer. — [statuslin.es/mods](https://statuslin.es/mods)
- **Token Weather Usage**, **Deck**, **Sub Meter**: usage and limit meters in the band or status area (157/69/61 installs). **Overlap with the custom statusline.** — [statuslin.es/mods](https://statuslin.es/mods)
- **Review Inbox** (SummerRiversound/review-inbox): band above the prompt plus a drawer listing PRs awaiting review, "each summarized in plain language", plus your PRs and issues. 10 stars, last push 2026-12-18. — [GitHub](https://github.com/SummerRiversound/review-inbox); [awesome-claude-code Mods](https://github.com/hesreallyhim/awesome-claude-code)
- awesome-claude-code has dedicated "Mods" and "Status Lines" sections; its Mods section currently lists only prismantis and Review Inbox. — [awesome-claude-code README](https://github.com/hesreallyhim/awesome-claude-code)

### Inferences
- Flightdeck's "turn receipt" and Filetree are the most promising transparency additions not already covered. Both need checking for conflicts with cc-code-map's pane.
- prismantis is worth studying as a reference implementation (diagram and table rendering, copy buttons) even if the user keeps cc-readable-transcript.

### Gaps
- I only read the first part of the statuslin.es mods list (about 10 entries), so more mods may be listed further down.
- I did not verify install counts independently or read each mod's source.

## Hook-based ideas: turn summaries, notifications, text-to-speech

### Takeaway
Stop hooks now get `last_assistant_message` directly, which makes read-aloud and turn-summary hooks simple to build. Aloud is the most polished local TTS option for macOS. Claudio adds audio cues.

### Cited Findings
- Hooks that need the final assistant text should use `last_assistant_message` on Stop and SubagentStop. The transcript file is written asynchronously and may lag. — [Hooks docs](https://code.claude.com/docs/en/hooks.md)
- Command hooks cannot write to `/dev/tty`. To show a message, return `systemMessage`. For a desktop notification, window title or bell, return `terminalSequence`. — [Hooks docs](https://code.claude.com/docs/en/hooks.md)
- **Aloud** (softcane/aloud): local TTS for Claude Code and Codex on macOS using Kokoro. It speaks questions, approval requests, blocks and finished replies; gives "a short spoken summary, then request the full response when you need it"; keeps routine tool calls silent; a new prompt stops stale playback; no text is sent to a hosted service. Install: `brew install python@3.11 pipx` → `pipx install --python python3.11 git+https://github.com/softcane/aloud.git` → `aloud install` → `aloud doctor`; then type `aloud on` in a session. Uses Hammerspoon for shortcuts. 11 stars, last push 2026-07-18. **No overlap.** — [Aloud README](https://github.com/softcane/aloud)
- **Kokoro Stop-hook recipe**: passes `last_assistant_message` to Kokoro TTS locally on Apple Silicon and skips code blocks. — [Classmethod blog](https://dev.classmethod.jp/en/articles/claude-code-kokoro-tts-local-voice-response/)
- **DIY macOS `say` Stop hook** using jq; the post recommends stripping markdown first. — [DEV Community](https://dev.to/souliane/text-to-speech-for-claude-code-hear-what-the-agent-is-doing-3mom)
- **claude-speak** (PyPI / silverdolphin863): TTS hook, no API keys. 5 stars, last push 2026-03-09 (possibly stale). — [PyPI](https://pypi.org/project/claude-speak/); [GitHub](https://github.com/silverdolphin863/claude-speak)
- **claude-code-voice-hook** (praneybehl): now "Moved to vois-so/agent-voice", which speaks at the end of a task in a Vois Studio voice. — [GitHub](https://github.com/praneybehl/claude-code-voice-hook)
- **VoiceCode** (VeGETz): TTS via Gemini, Azure or local Kokoro; strips code and markdown. 0 stars. — [GitHub](https://github.com/VeGETz/VoiceCode)
- **Claudio** (ctoth/claudio): hook-based OS-native sounds for Claude Code and Codex. 124 stars, last push 2026-11-30. — [GitHub](https://github.com/ctoth/claudio)
- An open feature request asks for built-in TTS (anthropics/claude-code#2189). — [GitHub issue](https://github.com/anthropics/claude-code/issues/2189)
- Cost caveat: one review notes a plugin whose Stop hook sends each turn's diff to Opus by default, consuming plan limits. Turn-summary hooks that call a model cost tokens. — summarised from search results on [tech-insider](https://tech-insider.org/claude-code-plugins-official-mods-cloud-sessions-2026/) (not independently verified)

### Inferences
- For a dyslexic reader, Aloud's "short spoken summary, full reply on request" is the best fit and runs fully locally on macOS.
- A minimal custom option is a Stop hook that pipes `last_assistant_message`, with code blocks stripped, to `say`, toggled by an env var.
- A Stop hook that returns a `systemMessage` with a Haiku one-line "what I did" summary overlaps with cc-code-map's Haiku explanations and the built-in `/recap`.

### Gaps
- I found no maintained, popular (>100 stars) TTS hook. All TTS projects found have ≤11 stars.
- I did not test any hook against CC 2.1.352.
