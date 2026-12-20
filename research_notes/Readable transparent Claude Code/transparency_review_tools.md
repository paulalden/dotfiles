# Making Claude Code less of a black box: review, observability, narration and verification tools (Dec 2026)

Scope note: the user already has cc-code-map (a pane listing changed files, classes and methods with a one-line Haiku explanation of each, plus a /walkthrough tour), understand-anything (knowledge graphs, including `/understand-diff`), cc-readable-transcript and a timestamps plugin. Overlap with these is flagged as **[Overlap]** below. Most tools listed are small community projects. I fetched and read the READMEs where marked "(README read)"; the others come from search snippets only and are less certain.

## 1. Diff review tools that pair well with Claude Code (Neovim, terminal, built-in)

### Takeaway
By late 2026 there is a crowded field of hunk-by-hunk review tools that put Claude's edits into Neovim buffers or a vim-keyed TUI and send your comments back to the agent. For a Kitty + tmux + Neovim user, the strongest fits are claude-inline-review.nvim (accept or reject per hunk in real buffers) and tuicr, hunk or lumen (a PR-style review TUI in a tmux split whose comments go straight back as Claude's next prompt). Claude Code's own `/rewind` covers undo, but only for edits made through its file tools.

### Cited Findings
**Neovim, intercept or review each edit**
- **claude-inline-review.nvim** (README read). Two parts: a Claude Code mod and a Neovim plugin. The mod snapshots each file into git's object store (`git hash-object -w`, so nothing is committed or staged) just before Claude's first Edit, Write or NotebookEdit of that file. It also records files Claude creates through Bash and skips generated files. When the turn ends you get a notice ("Claude changed 4 files (11 hunks) — <leader>rr to review"). You then step through hunks with `]h`/`[h` and accept or reject each one (`<leader>ra`/`<leader>rx`) or a whole file. Reject restores the old lines and `u` undoes a reject. LSP, treesitter and gitsigns keep working. Requires Neovim 0.11+ and a Claude Code mod at v2.1.310+ — [GitHub](https://github.com/rohitsrao/claude-inline-review.nvim)
- **code-preview.nvim** (README read). Shows a live native Neovim diff of each proposed edit *before* you accept it. For Claude Code, `:CodePreviewInstallClaudeCodeHooks` writes shell hooks into `.claude/settings.local.json` and needs `jq`. Also supports OpenCode, Copilot CLI and Codex CLI. Neovim >= 0.10 — [GitHub](https://github.com/Cannon07/code-preview.nvim)
- **claudecode.nvim (coder)** (README read). The de facto Claude Code IDE bridge for Neovim. It uses the same WebSocket/MCP protocol as the VS Code extension and starts a loopback server. Claude's proposed edits open as Neovim diffs, with `:ClaudeCodeDiffAccept`/`:ClaudeCodeDiffDeny` and `:ClaudeCodeCloseAllDiffs`. It can also send a visual selection or a file and line range into context (`:ClaudeCodeSend`, `:ClaudeCodeAdd`) — [GitHub](https://github.com/coder/claudecode.nvim). Issue #136 reports diffs sometimes not appearing — [issue](https://github.com/coder/claudecode.nvim/issues/136)
- **claude-reviewer.nvim**. Intercepts Claude Code terminal edits via a hook and shows a side-by-side diff before the write. If you edit the proposed content during review, your version is what gets written (search snippet) — [GitHub](https://github.com/JohnKingKong/claude-reviewer.nvim)
- **ai-inline-diff.nvim**. Inline (not side-by-side) review of edits from Claude Code, OpenCode and Antigravity. Depends on claudecode.nvim and snacks.nvim (search snippet) — [GitHub](https://github.com/VitorHolandaI/ai-inline-diff.nvim)
- **annodiff.nvim**. A Claude Code marketplace plugin. You review a branch diff in Neovim and the annotations are sent back to the session. Requires Claude Code >= 2.1.275 (search snippet) — [awesomeclaudeplugins](https://awesomeclaudeplugins.com/andycmaj/annodiff.nvim)
- **review.nvim**. Annotate diffs in Neovim and paste the comments into Claude Code as markdown. Does not intercept edits — [blog](https://georgeguimaraes.com/review-nvim-code-review-annotations-ai/)
- A guide checked in Oct 2026 says Anthropic's official IDE integrations cover only VS Code and JetBrains, so Neovim relies on community plugins — [Claude Code Club](https://www.claudecodeclub.ai/blog/claude-code-neovim)

**Terminal review TUIs, comments sent back to the agent**
- **tuicr** (README read). A Rust TUI with vim keybindings that shows a GitHub-style continuous diff of all changed files in one scroll. You write file or line comments. `y`/`:clip` copies a numbered markdown review to paste into Claude, and `tuicr --stdout` prints it. A bundled skill (`tuicr skill export .agents/skills/tuicr`) lets the agent open tuicr in a **tmux** split pane and read your comments when you finish. Can push inline reviews to GitHub, GitLab, Gitea, Bitbucket, Azure DevOps and Gerrit. Supports git, jj and hg. `tuicr review` lets scripts add or read comments — [GitHub](https://github.com/agavra/tuicr); [docs.rs 0.21.0](https://docs.rs/crate/tuicr/0.21.0)
- **hunk** (README read). A "review-first" terminal diff viewer for agent-authored changesets, built on OpenTUI. It has a multi-file stream with a sidebar. Its distinctive feature is **inline agent annotations next to the code**. Install the skill (`npx skills add modem-dev/hunk -g --skill hunk-review`), run `hunk diff` in another terminal, and ask Claude to use the skill. The agent then jumps to hunks and adds notes explaining its changes, which you toggle with `a`. Install with `npm i -g hunkdiff` or Homebrew — [README](https://raw.githubusercontent.com/modem-dev/hunk/main/README.md); [agent docs](https://hunk.dev/docs/agents/review-with-an-agent/); listed on [Thoughtworks Radar](https://www.thoughtworks.com/en-cn/radar/tools/hunk)
- **lumen** (README read). A Rust side-by-side diff TUI. You annotate a selection, hunk or whole file with `i`. Run it from Claude Code with `!lumen diff`, press `s`, and the annotations go to stdout as Claude's next prompt, with no plugin needed. It has a watch mode (`w`), mark-file-as-viewed (`space`) and stacked-commit navigation. It also does AI commit messages and an "explain" mode for changes — [GitHub](https://github.com/jnsahaj/lumen)
- **[Overlap]** hunk's agent annotations work much like cc-code-map's per-change Haiku explanations. The difference is that hunk puts the notes *beside the diff lines*, while cc-code-map puts them in a separate pane listing symbols.
- Classic diff renderers. **delta** gives syntax-highlighted, side-by-side git diffs ([GitHub](https://github.com/dandavison/delta)). **difftastic** is a structural, AST-aware diff that ignores formatting-only changes ([GitHub](https://github.com/Wilfred/difftastic)). **diffview.nvim** shows a tabbed diff and file history in Neovim ([GitHub](https://github.com/sindrets/diffview.nvim)). **lazygit** is a TUI for hunk staging ([GitHub](https://github.com/jesseduffield/lazygit)). These are long-established tools, not re-verified for 2026.

**Built into Claude Code**
- Checkpointing: Claude Code tracks file edits made by its edit tools. `/rewind` (alias `/undo`) or Esc-Esc opens a menu of past prompts, with options to restore code and conversation, conversation only or code only, plus "Summarize from here" or "Summarize up to here". Bash-made file changes are **not** tracked. Snapshots are kept about 30 days — [Checkpointing docs](https://code.claude.com/docs/en/checkpointing)
- Plan mode (`claude --permission-mode plan` or Shift+Tab; the status bar shows "⏸ plan mode on"). Claude reads files and proposes a plan before editing, and you can edit the plan in your text editor — [Common workflows](https://code.claude.com/docs/en/common-workflows); [Permission modes](https://code.claude.com/docs/en/permission-modes)

### Inferences
- Users who want to see each change before it lands should pick a pre-write tool (code-preview.nvim, claudecode.nvim diffs). Users who want to let Claude finish a turn and then review it like a PR should pick a post-turn tool (claude-inline-review.nvim, tuicr, hunk, lumen). The post-turn style is likely kinder to attention, because it batches review instead of interrupting every few seconds.
- For a dyslexic reader, difftastic (fewer noise lines) and hunk-by-hunk navigation (one small chunk at a time) both cut the amount of text on screen at once.
- tuicr and lumen close the loop: comments go back to Claude as structured, numbered markdown. That is a review step the user currently lacks; cc-code-map explains changes but has no comment-back channel.

### Gaps
- I did not verify the maintenance status, star counts or security of the community Neovim plugins.
- I did not find the current state of Claude Code's own in-terminal diff dialog (DiffDialog) documented beyond plan mode and checkpointing.
- mini.diff, avante and codecompanion's diff UI were not researched in depth. The user already has CodeCompanion configured.

## 2. Session observability: transcript viewers, OTel, hooks activity logs, decision logs

### Takeaway
Claude Code's JSONL transcripts in `~/.claude/projects/` support many viewers. These range from claude-code-log (HTML, Markdown and a TUI) to live-tail TUIs and single-file offline HTML viewers. Official OpenTelemetry export now carries per-edit accept/reject decisions and tool events that you can join to hooks by `tool_use_id`. Decision records (ADRs) written by the agent are the main lasting "why" log.

### Cited Findings
- **claude-code-log** (README read). A Python CLI that converts Claude Code JSONL transcripts into readable HTML or Markdown. Its features include hierarchical session structure, message excerpts in section titles, a TUI with a built-in Markdown viewer and table of contents, and `--depth agent|assistant` with `--compact` to strip tool noise — [GitHub](https://github.com/daaain/claude-code-log). **[Overlap]** partly with cc-readable-transcript.
- **claude-code-trace**. A desktop, web and TUI viewer that live-tails sessions and shows tool calls, thinking, tokens and sub-agents (search snippet) — [GitHub](https://github.com/delexw/claude-code-trace)
- **claude-code-transcript-viewer**. A single offline HTML file with search, filters, diffs, subagent reports and Markdown export that hides API keys (search snippet) — [GitHub](https://github.com/hitmman55/claude-code-transcript-viewer)
- **transcript-viewer (juckele)**. A live local viewer that also shows token spend — [GitHub](https://github.com/juckele/transcript-viewer); **claude-log-viewer** (PyPI) is a web viewer with git integration — [PyPI](https://pypi.org/project/claude-log-viewer/)
- Browser-only timeline and waterfall viewers that read files client-side (search snippets): [tracehouse](https://tracehouse.ai/claude-code-session-viewer), [claudelogs.com](https://claudelogs.com/tools/log-viewer/)
- **OpenTelemetry (official)**. Claude Code exports metrics, logs/events and optional traces, configured via env vars (repo-level settings can't turn telemetry on). There is a code-edit decision metric with `tool_name`, `decision` (accept or reject), `source` (config, hook, user_permanent, user_temporary, user_abort, user_reject) and `language`. The `claude_code.tool_result` event carries `tool_use_id`, which "matches the tool_use_id passed to hooks, allowing correlation between OTel events and hook-captured data", plus `duration_ms` and `success`. Full error text is included only with `OTEL_LOG_TOOL_DETAILS=1` — [Monitoring docs](https://code.claude.com/docs/en/monitoring-usage)
- **Decision records**. Duncan Davidson (O'Reilly Radar, 2 Oct 2026) keeps ADRs in `docs/decisions`, and his AGENTS.md tells the agent to treat accepted ADRs as binding and to *stop and discuss* when a task conflicts with one. The agent proposes new ADRs when a change introduces a durable decision. Each ADR is kept short, with git as the changelog — [O'Reilly](https://oreilly.com/radar/coding-agents-love-decision-records/)
- The goat-flow skill uses a hook on ExitPlanMode that injects context prompting the agent to write an ADR, so every approved plan leaves a decision record (search snippet) — [unpkg](https://app.unpkg.com/@blundergoat/goat-flow@1.12.1/files/workflow/setup/reference/decisions-readme.md). Other ADR skills and agents: [adr-kit](https://awesome.ecosyste.ms/projects/github.com%2Frvdbreemen%2Fadr-kit), [ECC ADR skill](https://raw.githubusercontent.com/affaan-m/ECC/main/skills/architecture-decision-records/SKILL.md), [decision-log skill](https://skills.sh/bonkey/skills/decision-log)

### Inferences
- An "ExitPlanMode → write ADR" hook would give the user a short, durable, human-readable record of *why* for each approved plan. cc-code-map's per-change explanations don't provide this: they say what changed, not why.
- OTel decision events could drive a personal dashboard (for example, how often edits get rejected, broken down by language) with no new instrumentation, but it needs a collector. That is probably overkill for one developer unless one already runs.

### Gaps
- I didn't find whether rewind or checkpoint actions emit their own OTel events.
- ccusage (token and cost reporting) was not fetched. It is cost-focused, not transparency-focused — [GitHub](https://github.com/ryoppippi/ccusage) (not re-verified).

## 3. Change narration: explanations, output styles, commit-per-step, provenance

### Takeaway
Three approaches stand out: (a) built-in Explanatory and Learning output styles that add "Insight" blocks or hand design decisions back to you, (b) agent-written annotations attached to diffs (hunk) or to commits (Stop-hook auto-commit with the prompt as the message), and (c) git-ai, which records line-level AI attribution and the originating prompt in git notes.

### Cited Findings
- **Output styles (official)**. The Explanatory style adds `Insight` blocks explaining choices. The Learning style also leaves `TODO(human)` spots for real design decisions (error handling, data structures, business logic) and waits for you to write them. Both produce longer output; the Concise style does the opposite — [Output styles docs](https://code.claude.com/docs/en/output-styles)
- **git-ai** (README read). An open-source Git extension. Supported agents report the lines they wrote as checkpoints, and on commit the attribution is stored as git notes (`refs/notes/ai`). `git ai blame` is a drop-in `git blame` that marks lines by agent, and there are community IDE plugins that colour lines by agent session and show the prompt on hover. `git ai stats` reports the AI share across commits. CI actions keep attribution through rebase and squash merges — [GitHub](https://github.com/git-ai-project/git-ai); [mechanism summary](https://repowise.dev/blog/engineering/ai-code-provenance-which-code-agents-wrote). It only tracks code written after installation — [repowise](https://repowise.dev/blog/engineering/ai-code-provenance-which-code-agents-wrote)
- **Commit per turn or step**. Scott Chacon (GitButler) published a Stop-hook gist that auto-commits with the prompt as the message — [gist](https://gist.github.com/schacon/a3683d51175f0240b900d4c224dbc676); [GitButler blog](https://blog.gitbutler.com/automate-your-ai-workflows-with-claude-code-hooks). The `rins_hooks` package offers a per-edit auto-commit hook (`rins_hooks install auto-commit`, unverified) — [GitHub](https://github.com/maker95/rins_hooks). Official hooks guide: [hooks-guide](https://code.claude.com/docs/en/hooks-guide)
- **lumen** can generate commit messages and summaries of changes from the CLI — [GitHub](https://github.com/jnsahaj/lumen)
- **[Overlap]** understand-anything's `/understand-diff` and cc-code-map's `/walkthrough` already cover "explain the diff".

### Inferences
- Auto-commit per turn with the prompt as the message turns `git log` (and lazygit or tuicr ranges like `main..HEAD`) into a step-by-step narration of the session that can be reviewed one turn at a time. This pairs well with cc-code-map.
- git-ai is the only tool found that ties *each line* back to the prompt that produced it. This is useful months later ("why is this here?") and complements the timestamps plugin.
- The Learning output style matches the Anthropic finding (section 5) that asking questions and writing some of the code yourself preserves understanding.

### Gaps
- I did not verify a git-ai Neovim plugin. The README mentions IDE plugins in general, with VS Code shown.
- I found no rigorous comparison of PR-description generators.

## 4. Review-in-the-loop: plan approval, spec-driven development, test-first

### Takeaway
The verification-first view (Willison: "eyeballing every line... has never been the most effective way to validate a change") favours plan approval, specs and tests over line reading. Spec Kit is the mainstream spec-driven toolkit with Claude Code support, and test-first assistants have measured cognitive-load benefits.

### Cited Findings
- Simon Willison (22 Aug 2026): "The key skill... is being able to confidently instruct them... and then confidently verify that those changes have been applied in the correct way. Sometimes this involves reviewing every line... but there are other ways" — [simonwillison.net](https://simonwillison.net/2026/Aug/22/more-than-just-code-review/). His Pragmatic Summit talk (Mar 2026) covered when to trust agent output without reading every line (snippet) — [post](https://simonwillison.net/2026/Mar/14/pragmatic-summit/). He also wrote "Don't file pull requests with code you haven't reviewed yourself" (Mar 2026, snippet) — [tag page](https://feeds.simonwillison.net/tags/coding-agents/?page=4)
- **GitHub Spec Kit**. A spec-driven development toolkit (launched Sept 2025, so an older source) supporting Claude Code, Copilot and Gemini CLI. The flow is constitution → spec → plan → tasks → implement, through slash commands such as `/speckit.constitution`. A guide reports v1.0.6 stable on 10 Sep 2026 (unverified) — [Spec Kit](https://github.github.com/spec-kit/); [GitHub blog 2025](https://github.blog/ai-and-ml/generative-ai/spec-driven-development-with-ai-get-started-with-a-new-open-source-toolkit/); [DataCamp tutorial](https://www.datacamp.com/tutorial/spec-driven-development-with-claude-code). Named alternatives include Kiro, OpenSpec, cc-sdd, Superpowers and BMAD-METHOD — [DEV 2026 overview](https://dev.to/krlz/spec-driven-development-in-2026-what-it-is-the-tooling-and-how-teams-actually-use-it-2fk2)
- Plan mode lets you approve the plan before any edit — [docs](https://code.claude.com/docs/en/common-workflows)
- Per-edit approval: the OTel decision `source` values (user_temporary, user_permanent, user_reject) show that Claude Code's permission prompts are the native approve-each-edit gate — [Monitoring docs](https://code.claude.com/docs/en/monitoring-usage)
- Test-first evidence: in a user study of TiCoder (test-driven interactive LLM code generation), participants reported significantly less task-induced cognitive load while evaluating AI-generated code (2024, older source) — [arXiv 2404.10100](https://arxiv.org/pdf/2404.10100)

### Inferences
- For a reader who finds large blocks of text tiring, a short reviewed spec or plan plus passing tests is a lower-load way to verify than reading a large diff. Spec files also leave lasting, readable artifacts.

### Gaps
- I found no head-to-head study of spec-driven development vs plain plan mode for review quality.

## 5. Evidence on the cognitive load of reviewing AI code

### Takeaway
Recent studies agree that AI help raises real cognitive effort while people *feel* it is easier. Using AI to *understand* code (asking questions after generating it) preserves skill. Pure delegation does not.

### Cited Findings
- White et al., "Feeling Easier, Working Harder" (arXiv, 9 Nov 2026): a 3x2 within-subjects study of 20 novice CS students reading Java. AI assistance raised objective workload (detection-response reaction times up 11.2%) while perceived workload (NASA-TLX) stayed the same. It brought no comprehension gain, and a ceiling effect limited the study's power to detect one. Some participants shifted to skimming or reading the AI's explanation *in place of the code*. The authors call this a "dual-task penalty" — [arXiv 2611.12019](https://arxiv.org/abs/2611.12019)
- Anthropic research, "AI assistance and coding skills" (date not confirmed): the AI group scored 50% vs 67% on a follow-up quiz (Cohen's d = 0.738, p = 0.01), with the biggest gap on *debugging* questions, and the speed gain was not significant. High-scoring patterns were generation-then-comprehension (86%), hybrid code-explanation (68%) and conceptual inquiry (65%). Low-scoring patterns were AI delegation (39%), progressive reliance (35%) and iterative AI debugging (24%) — [Anthropic](https://www.anthropic.com/research/AI-assistance-coding-skills)
- Other studies (search snippets): developers' main effort goes into understanding and validating AI code — [arXiv 2501.02684](https://arxiv.org/pdf/2501.02684). A field study found higher reported cognitive load during AI tasks alongside feeling more productive — [arXiv 2512.19926](https://arxiv.org/pdf/2512.19926). A longitudinal study found reviewers needed sustained vigilance — [arXiv 2605.23135](https://arxiv.org/html/2605.23135v1)

### Inferences
- Explanations can *replace* reading rather than support it (White et al.). Tools like cc-code-map should therefore link each explanation to the exact lines, as hunk's inline notes and cc-code-map's walkthrough do, so the user still looks at the code.
- The Anthropic results support "generate, then ask about it" habits: the Learning output style, the walkthrough, and asking Claude questions about the diff.

### Gaps
- I found no studies specific to dyslexic developers reviewing AI code. The evidence comes from neurotypical or unspecified samples, mostly students.
- Most of these studies are small (n of about 20 to 50), so the findings are suggestive.
