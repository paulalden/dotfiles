# Narrow the lines, hear the replies, review hunks

**TL;DR:** Your biggest wins are physical: cap Claude's line length, add line spacing, and listen to replies instead of reading them. For transparency, add a hunk-by-hunk review step in Neovim and a short "why" record for each approved plan.

- **Why these first:** they target your three stated problems: eyes fluttering on big blocks, jumping to the wrong line, and getting lost on long lines.
- **What you can skip:** dyslexia fonts, coloured overlays and bionic reading. Studies show no benefit.
- **Biggest conflict:** prismantis redraws the same things cc-readable-transcript redraws. Don't install both.
- **Long plans:** your plan-formatting rules aren't loaded outside the dotfiles repo. Fix that link first, then read plans in Neovim with `Ctrl+G` and cap their length with a hook.

============================================================
------------------------------------------------------------

## Your three reading problems, and what fixes each

**Done on 20 December 2026:** Kitty font 15, line height 125%, padding 30. On 21 December 2026 the line height was cut to 110%, as 125% made popups look odd, then to 105%, with the font back at 13. Replies capped at 90 columns by a new cc-readable-transcript option, `replyWidth`; the cap was dropped on 21 December 2026, once row tints marked the line starts. A lone pane can't be narrowed in tmux. Tool rows raised to 4.6:1, italics off in onenord, and stop signals added to CLAUDE.md.

**Done on 21 December 2026:** row tints. cc-readable-transcript 0.18.0 has a `rowTint` option that bands every other paragraph and bullet. It is set to Kitty slot `color22`, `#353b48`.

**Done on 21 December 2026:** `/replies`, in cc-readable-transcript 0.19.0: the replies popup as a pane inside Claude Code, with speech, so it works without tmux.

**Done on 22 December 2026:** in cc-readable-transcript 0.20.0, `/replies` reads a reply a heading, paragraph or bullet at a time, and tints the part being read, in Kitty slot `color35`. The `replyWidth` option no longer fails on plain replies.

**Done on 22 December 2026, later:** dim text in the nord-kitty theme raised from 1.4:1 to 4.8:1, so "Worked for 12s" and reply times are readable. The part read aloud in `/replies` moved to its own, stronger blue, Kitty slot `color36`.

### Eyes flutter around large blocks

- **Fix: short chunks.** Make replies short bullets with headings, and review code one hunk at a time (claude-inline-review.nvim, tuicr).
- **Fix: listen instead.** A Stop hook that reads the reply aloud skips the visual problem completely.
- **Fix: fewer distractions.** Turn on `prefersReducedMotion`, use zen-mode in Neovim, and lower the contrast of tool rows you don't need to read.
- **Evidence: weak (grade C).** Charity style guides and dyslexic engineers' own reports back chunking ([arXiv 2511.00706](https://arxiv.org/abs/2511.00706), [dev.to](https://dev.to/chadders13/im-a-dyslexic-developer-here-is-why-i-built-a-task-tracker-to-escape-the-wall-of-text-elp)). I found no controlled study.

### Jumping to the wrong line start

- **Fix: more line spacing.** Kitty `modify_font cell_height` at 120–130%. Yours is 103% now.
- **Fix: mark where lines start.** Use coloured left bars, like your cc-readable-transcript frames, alternating row tint, or a current-line highlight.
- **Fix: shorter lines.** Short lines make the jump back to the next line start shorter.
- **Evidence: mixed.** Charities recommend 1.5× line spacing (grade C) ([Dyslexia Scotland](https://dyslexiascotland.org.uk/dyslexia-friendly-typed-formats)). Rello's study of 28 dyslexic readers found that line spacing had **no significant effect** (grade B) ([Make it Big](https://www.slideshare.net/slideshow/make-it-big-the-effect-of-font-size-and-line-spacing-on-online-readability-62004998/62004998)).
- **Not researched:** left bars and row tint are my own inference. No source tested them. Your own experience is the best test.

### Long lines make your eyes wander

- **Fix: a narrow Claude pane.** Use about 80–100 columns in tmux, with `resize-pane -x 100` or a fixed layout.
- **Fix: Kitty padding.** Set a wider horizontal `window_padding_width`. Yours is 15 now.
- **Fix: a width cap in Neovim.** Use zen-mode `window.width = 90` when reading plans or markdown.
- **Fix: a bigger font.** In a fixed-width pane, a bigger font also means fewer characters per line.
- **Evidence: weak and mixed.** I found no primary dyslexia study that isolates line length. One PhD thesis found *fewer* fixations with longer lines ([White Rose](https://etheses.whiterose.ac.uk/id/eprint/24697/7/ili%20single%20sided%20thesis%20DIGITAL%20TEXT%20PRESENTATION%20AND%20NAVIGATION%20TO%20SUPPORT%20PEOPLE%20WITH%20DYSLEXIA.pdf)). Treat 80–100 columns as a typographic convention and trust your own report.

============================================================
------------------------------------------------------------

## What the research supports for type and colour

- **Bigger font: grade B.** Readability improved up to about 18pt, and 10–12pt should be avoided ([Make it Big](https://www.slideshare.net/slideshow/make-it-big-the-effect-of-font-size-and-line-spacing-on-online-readability-62004998/62004998)). Your Kitty font is 13.
- **No italics: grade B.** Italic was the worst style for dyslexic readers ([UMich summary of Rello 2013](https://dyslexiahelp.umich.edu/latest/which-fonts-are-best-dyslexics/)). Your onenord config sets comments and diagnostics to italic.
- **Dyslexia fonts: grade A, no effect.** A meta-analysis of 15 studies found g = -0.04 ([Strathprints](https://strathprints.strath.ac.uk/97732/)).
- **Bionic reading and coloured overlays: grade D.** They show no speed benefit, or effects similar to placebo ([PubMed 38723450](https://pubmed.ncbi.nlm.nih.gov/38723450/), [Griffiths review](https://eprints.whiterose.ac.uk/104441)).
- **Code is not the main problem: grade B, small samples.** Dyslexic programmers read code differently from prose ([McChesney & Bond](https://link.springer.com/article/10.1007/s10664-018-9649-y)). So fix Claude's prose first.

### Nord contrast check (my calculation, not from a source)

- **Nord body text is fine:** `#D8DEE9` on `#2E3440` is about 9.3:1, which passes AAA.
- **Nord comment grey is too faint:** `#616E88` on `#2E3440` is about 2.4:1. That is below the 4.5:1 minimum ([WCAG](https://www.w3.org/TR/WCAG21/#contrast-minimum)).
- **Action:** check the grey that cc-readable-transcript uses for quiet tool rows. If you ever need to read them, raise it to at least 4.5:1.

============================================================
------------------------------------------------------------

## Transparency gaps your current setup leaves open

**Done on 21 December 2026:** claude-inline-review.nvim, under `<leader>v` and pinned to the commit that was read first. tuicr on `prefix a v`, which pastes your review into Claude's prompt. vibe-wise removed. Decision notes: `plan-decision-note.sh` asks for a short "why" note in `~/.claude/decisions/<repo>/` on each approved plan. Commit per turn: `commit-per-turn.sh`, opt-in per repo with `git config claude.commitPerTurn true`.

### Review with a reply channel

- **What's missing:** cc-code-map explains changes, but you can't comment on a hunk and send the comment back to Claude.
- **claude-inline-review.nvim:** after each turn, step through hunks in real Neovim buffers and accept or reject each one ([GitHub](https://github.com/rohitsrao/claude-inline-review.nvim)).
- **tuicr / lumen:** review TUIs with vim keys in a tmux split. Your comments go back to Claude as its next prompt ([tuicr](https://github.com/agavra/tuicr), [lumen](https://github.com/jnsahaj/lumen)).
- **Review after the turn, not during it:** reviewing a finished turn interrupts you less than approving every edit as it happens (inference).

### Recording why, not just what

- **A decision record on plan approval:** a hook on ExitPlanMode asks Claude to write a short decision record (ADR) ([goat-flow](https://app.unpkg.com/@blundergoat/goat-flow@1.12.1/files/workflow/setup/reference/decisions-readme.md), [O'Reilly](https://oreilly.com/radar/coding-agents-love-decision-records/)).
- **A commit per turn:** a Stop hook that commits with your prompt as the message turns `git log` into a step-by-step story of the session ([Chacon gist](https://gist.github.com/schacon/a3683d51175f0240b900d4c224dbc676)).

### Staying in control

- **Understand what Claude generated:** people who asked about AI-written code after it was generated scored 86%. Pure delegators scored 39% ([Anthropic study](https://www.anthropic.com/research/AI-assistance-coding-skills)).
- **Explanations can replace reading:** in one study, some readers read the AI's explanation *instead of* the code ([arXiv 2611.12019](https://arxiv.org/abs/2611.12019)). Explanations should point to exact lines.
- **Beck's stop signals:** tell Claude to stop when it loops, adds features you didn't ask for, or deletes tests ([Kent Beck](https://tidyfirst.substack.com/p/augmented-coding-beyond-the-vibes)).
- **Give Claude a check:** a test command or `/goal` lets you verify by pass/fail instead of reading the whole diff ([Best practices](https://code.claude.com/docs/en/best-practices)).

============================================================
------------------------------------------------------------

## Long plans are hard to digest

**Done on 19 December 2026:** the CLAUDE.md link, the plan shape rules, the length guard hook, plans opening in a 90-column zen window via `Ctrl+G`, and plans in `prefix a r`. Plannotator and the cc-code-map pane are not done.

### Your plan rules aren't reaching most sessions

- **What I found:** `~/.claude/CLAUDE.md` is a plain file, not the link to `claude/CLAUDE.md` that `install.conf.yaml` asks for. Dotbot doesn't replace a file that's already there.
- **What that means:** your TL;DR, Structure and formatting rules for plans load only when Claude reads a file in this repo's `claude/` folder. In other projects, plans get none of them.
- **The fix:** merge the "Behavioral guidelines" now in `~/.claude/CLAUDE.md` into `claude/CLAUDE.md`, then replace the file with the link.

### Make plans shorter before they reach you

- **Ask for a reading budget:** have the part you must read fit one screen, about 40 lines. Put details below a heavy separator as an appendix you can skip.
- **Lead with what needs you:** a "Decisions for you" section after the TL;DR, then Structure. You read the choices, not the whole route.
- **Plan in phases:** for big work, plan and approve phase 1 only. Each plan then stays short ([Best practices](https://code.claude.com/docs/en/best-practices)).
- **Enforce it with a hook:** a `PreToolUse` hook on `ExitPlanMode` receives the full plan text as `tool_input.plan`. If the plan is over budget, the hook denies it with a message, and Claude rewrites it shorter ([Hooks docs](https://code.claude.com/docs/en/hooks.md)).
- **Evidence:** dyslexia style guides advise bullets, short paragraphs and short sentences over dense prose (grade C) ([Dyslexia Scotland](https://dyslexiascotland.org.uk/dyslexia-friendly-typed-formats), [QMUL guidelines](https://dds.qmul.ac.uk/media/disability-and-dyslexia-service-/documents/Guidelines-for-inclusive-writing-and-formatting-of-documents-and-presentations-v7-12-12-2019.pdf)).

### Read plans somewhere better than the prompt

- **`Ctrl+G` at the approval prompt:** this opens the plan in Neovim today, and you can edit it before approving ([Plan mode docs](https://code.claude.com/docs/en/permission-modes.md)). render-markdown is already installed. Adding zen-mode at 90 columns would cap the line length, and folds let you close the sections you've read.
- **Plans in your reply reader:** `prefix a r` currently skips plans. It could show each plan as its own entry, one section per stop, with `s` to hear it.
- **Plannotator:** a hook opens the plan in a browser, where you mark up lines and send them back as feedback. When Claude revises the plan, the next review shows only **what changed**, so you don't reread the whole plan ([GitHub](https://github.com/backnotprop/plannotator)).
- **A plan pane in cc-code-map:** mods have no plan render site, but they see tool calls. Your mod could catch the plan and show it in its pane one section at a time, like `/walkthrough`. This is untested.

### Built-in options that don't suit you

- **Plan sidebar:** `/plan` can show the plan in a sidebar where you comment on lines. It needs fullscreen mode and a terminal at least 110 columns wide ([Plan mode docs](https://code.claude.com/docs/en/permission-modes.md)). Fullscreen takes replies out of tmux's scrollback, which breaks `prefix a k`.
- **Ultraplan:** browser plan review with inline comments, but Anthropic has removed it. A cloud session is the suggested replacement ([Ultraplan docs](https://code.claude.com/docs/en/ultraplan.md)).

============================================================
------------------------------------------------------------

## Conflicts and cautions

- **prismantis: high conflict.** It redraws replies, tool rows and the spinner, the same render sites cc-readable-transcript uses ([GitHub](https://github.com/NahumLitvin/prismantis)). Only use it as a reference implementation.
- **Filetree and Flightdeck: possible conflict.** Both are panes, and cc-code-map already uses the pane ([statuslin.es](https://statuslin.es/mods)). I haven't tested them.
- **Output styles: stacking risk.** plainly, Concise or a custom style would stack on i-have-adhd and your CLAUDE.md rules. Pick one source of formatting rules, because conflicting instructions get resolved "arbitrarily" ([Memory docs](https://code.claude.com/docs/en/memory)).
- **plainly uses tables:** it formats tradeoffs as tables. That clashes with your no-tables rule and makes lines wider.
- **Kitty cell height: possible TUI breakage.** A large `cell_height` may stretch Claude's box-drawing lines. This is untested.
- **Screen reader mode: not for you.** It turns the UI into plain linear text and would work against your mods ([Accessibility docs](https://code.claude.com/docs/en/accessibility)).

============================================================
------------------------------------------------------------

## Rating table

Ratings are weighted towards your three problems, line length most of all. Effort scale: Trivial (one line) / Low (under 1 hour) / Medium (an evening) / High.

| Item | Category | What it adds | Overlap with current setup | Rating | Effort | Source |
|---|---|---|---|---|---|---|
| Narrow Claude pane (80–100 cols) | tmux | Shorter lines and a shorter jump back to the next line start | None. Watch the width of the cc-code-map pane | ★★★★★ 5. Directly fixes long lines | Trivial | Typographic convention, no study |
| Kitty line height 120–130% + wider padding | Kitty | More space between lines, narrower text area | Partial. You have 103% and 15pt padding | ★★★★★ 5. Targets wrong-line jumps. Evidence is mixed | Trivial | [Kitty docs](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.modify_font) |
| Read-aloud Stop hook (`say`) or Aloud | Hook / TTS | Listen instead of read. Sidesteps all three problems | None. The kitty bell only signals | ★★★★★ 5. No line tracking needed. Evidence grade C | Low (`say`) / Medium (Aloud) | [Aloud](https://github.com/softcane/aloud), [Hooks docs](https://code.claude.com/docs/en/hooks.md) |
| claude-inline-review.nvim | Review | Accept or reject each hunk in real Neovim buffers | Partial with cc-code-map, which explains but can't reject | ★★★★★ 5. Small chunks, control, fits Neovim. Unverified | Low | [GitHub](https://github.com/rohitsrao/claude-inline-review.nvim) |
| Link `~/.claude/CLAUDE.md` to the dotfiles copy | CLAUDE.md | Your plan and formatting rules load in every project | Fixes your own setup: they load only in this repo now | ★★★★★ 5. Every plan gets TL;DR, Structure and short bullets | Trivial | Local check of `~/.claude` |
| `Ctrl+G` plans into Neovim + zen-mode | Plan / Neovim | Read and edit the plan in your editor at 90 columns, with folds | Partial. render-markdown is installed; zen-mode isn't | ★★★★★ 5. Narrow lines and close what you've read | Trivial | [Plan mode docs](https://code.claude.com/docs/en/permission-modes.md) |
| Plan length guard hook | Hook | Plans over budget go back to Claude to shorten | None | ★★★★☆ 4. Enforces the rules instead of hoping. Untested | Low | [Hooks docs](https://code.claude.com/docs/en/hooks.md) |
| Plan shape rules: budget, decisions first, phases | CLAUDE.md | One screen to read, choices up front, detail in an appendix | Extends your Structure rule | ★★★★☆ 4. Less to read per plan | Trivial | [Best practices](https://code.claude.com/docs/en/best-practices), [Dyslexia Scotland](https://dyslexiascotland.org.uk/dyslexia-friendly-typed-formats) |
| Plans in the reply reader (`prefix a r`) | Own tool | Each plan one section at a time, with `s` to hear it | Extends the reader built this session | ★★★★☆ 4. Small chunks plus audio | Low | Own design |
| Plannotator | Plan review | Mark up plan lines in a browser; see only what changed in a revision | None | ★★★★☆ 4. The change view saves rereading. Browser pages can be wide | Low | [GitHub](https://github.com/backnotprop/plannotator) |
| Width cap and row marks in cc-readable-transcript | Own mod | Wrap replies at about 80 cols; tint alternate rows or paragraphs | Extends your own mod | ★★★★☆ 4. Fixes lines inside wide panes. Feasibility untested | Medium | Inference, no source |
| Bigger Kitty font (13 → 15+) | Kitty | Easier letters, fewer characters per line | Replaces your current 13 | ★★★★☆ 4. Grade B evidence on size | Trivial | [Make it Big](https://www.slideshare.net/slideshow/make-it-big-the-effect-of-font-size-and-line-spacing-on-online-readability-62004998/62004998) |
| zen-mode.nvim (`width = 90`) | Neovim | Centred, width-capped reading view for plans and markdown | Partial. render-markdown is already installed | ★★★★☆ 4. Caps line length in the editor | Low | [GitHub](https://github.com/folke/zen-mode.nvim) |
| Turn off italics in onenord | Neovim | Upright comments and diagnostics | None. Italics are on now | ★★★★☆ 4. Grade B evidence, one-line change | Trivial | [UMich](https://dyslexiahelp.umich.edu/latest/which-fonts-are-best-dyslexics/) |
| Raise the dim grey to 4.5:1 or more | Own theme | Quiet tool rows that are still readable | Tunes cc-readable-transcript | ★★★★☆ 4. Nord comment grey is about 2.4:1 (my calculation) | Trivial | [WCAG](https://www.w3.org/TR/WCAG21/#contrast-minimum) |
| tuicr or lumen in a tmux split | Review | Comment on lines and send the comments back to Claude | None. Adds the missing comment channel | ★★★★☆ 4. Control and transparency, uses vim keys | Low | [tuicr](https://github.com/agavra/tuicr), [lumen](https://github.com/jnsahaj/lumen) |
| ADR hook on ExitPlanMode | Hook | A short "why" record for each approved plan | Partial with plan Structure sections | ★★★★☆ 4. Records the reasons cc-code-map doesn't | Low | [O'Reilly](https://oreilly.com/radar/coding-agents-love-decision-records/) |
| Commit per turn + Tidy First split | Hook / git | Reviewable step-by-step history in lazygit or diffview | None | ★★★★☆ 4. Small diffs to read. Squash before pushing | Low | [Chacon gist](https://gist.github.com/schacon/a3683d51175f0240b900d4c224dbc676), [Beck](https://tidyfirst.substack.com/p/augmented-coding-beyond-the-vibes) |
| Comprehension-check output style | Output style | After each change: 3 bullets plus one question to check you understood | High with i-have-adhd and CLAUDE.md. Replace them, don't stack | ★★★★☆ 4. Backed by the 86% pattern | Low | [Anthropic study](https://www.anthropic.com/research/AI-assistance-coding-skills), [Output styles](https://code.claude.com/docs/en/output-styles.md) |
| Beck stop signals in CLAUDE.md | CLAUDE.md | Claude stops on loops, unrequested features or deleted tests | Partial with your "simplicity" rules | ★★★★☆ 4. Control at no cost | Trivial | [Kent Beck](https://tidyfirst.substack.com/p/augmented-coding-beyond-the-vibes) |
| Give Claude a check (test command, `/goal`) | Workflow | Verify by pass/fail, not by reading | Possibly already in project CLAUDE.md files | ★★★★☆ 4. Less to read, more trust | Low | [Best practices](https://code.claude.com/docs/en/best-practices) |
| Plan pane in cc-code-map | Own mod | Plan shown one section per step in the pane | Extends cc-code-map | ★★★☆☆ 3. Good fit, but the most work. Untested | High | [Mods reference](https://code.claude.com/docs/en/plugins/mods/reference.md) |
| `prefersReducedMotion: true` | Setting | Fewer spinners and shimmer | Low. Your mod redraws the spinner | ★★★☆☆ 3. Less visual noise | Trivial | [Accessibility docs](https://code.claude.com/docs/en/accessibility.md) |
| `/voice` dictation | Built-in | Speak your prompts | None | ★★★☆☆ 3. Helps typing and spelling, not reading | Trivial | [Voice docs](https://code.claude.com/docs/en/voice-dictation) |
| Better Prompt mod | Mod (band) | Haiku tidies your draft prompt | Possible conflict with the band | ★★★☆☆ 3. Input side only; costs tokens | Low | [statuslin.es](https://statuslin.es/mods) |
| `/recap` after breaks | Built-in | One-line "where was I" summary | Likely already on by default | ★★★☆☆ 3. Short. Check `/config` | Trivial | [Interactive mode](https://code.claude.com/docs/en/interactive-mode.md) |
| Interview → SPEC.md | Workflow | Multiple-choice questions before planning | Partial with your plan habit | ★★★☆☆ 3. Short answers, low reading | Trivial | [Best practices](https://code.claude.com/docs/en/best-practices) |
| Read-only reviewer subagent | Workflow | Fresh-eyes check of the diff against the plan | None | ★★★☆☆ 3. More transparency, more text, more tokens | Low | [Best practices](https://code.claude.com/docs/en/best-practices) |
| claudecode.nvim | Neovim | Send a selection to Claude; review diffs in Neovim | Partial with claude-inline-review | ★★★☆☆ 3. Good "ask about this code" path | Medium | [GitHub](https://github.com/coder/claudecode.nvim) |
| hunk | Review | Claude's notes beside each diff hunk | High with cc-code-map's explanations | ★★★☆☆ 3. Notes sit next to the code | Low | [hunk](https://raw.githubusercontent.com/modem-dev/hunk/main/README.md) |
| difftastic as difftool | Git | Hides formatting-only diff noise | Partial with diffview | ★★★☆☆ 3. Fewer lines to read | Low | [GitHub](https://github.com/Wilfred/difftastic) |
| Learning style (practice only) | Output style | `TODO(human)`: you write the design decisions | None | ★★★☆☆ 3. Strong for control, but longer replies | Trivial | [Output styles](https://code.claude.com/docs/en/output-styles) |
| Claude Style Patch | CLAUDE.md | Bans prose padding and throat-clearing | Partial with your CLAUDE.md rules | ★★★☆☆ 3. Cheap. Keep CLAUDE.md under 200 lines | Trivial | [GitHub](https://github.com/andrewroxby/claude-style-patch) |
| Flightdeck mod | Mod (pane) | A receipt for each turn, permission checks, subagent cards | Pane conflict with cc-code-map | ★★★☆☆ 3. Good transparency, only 20 installs, untested | Low | [statuslin.es](https://statuslin.es/mods) |
| Plan sidebar (`/plan`) | Built-in | Comment on plan lines in a sidebar | **Conflict:** needs fullscreen, which breaks `prefix a k` | ★★☆☆☆ 2. Needs 110+ columns and fullscreen | Trivial | [Plan mode docs](https://code.claude.com/docs/en/permission-modes.md) |
| visual-explainer | Skill | HTML diagrams, `/diff-review`, `/project-recap` | Partial with understand-anything | ★★☆☆☆ 2. Visual, but wide browser pages and tables | Low | [GitHub](https://github.com/nicobailon/visual-explainer) |
| plainly output style | Output style | Answer-first, scannable replies | High with i-have-adhd and CLAUDE.md | ★★☆☆☆ 2. Uses tables, which make lines wider | Low | [GitHub](https://github.com/t10ko/plainly) |
| Explanatory / Concise styles | Output style | Insight blocks / shorter replies | High with i-have-adhd | ★★☆☆☆ 2. Explanatory adds text; Concise duplicates your rules | Trivial | [Output styles](https://code.claude.com/docs/en/output-styles.md) |
| git-ai | Git | Line-level record of which prompt wrote which lines | Partial with timestamps | ★★☆☆☆ 2. Long-term "why is this here" | Medium | [GitHub](https://github.com/git-ai-project/git-ai) |
| Filetree mod | Mod (pane) | IDE-style tree of where Claude is working | High with cc-code-map | ★★☆☆☆ 2. Duplicates cc-code-map | Low | [statuslin.es](https://statuslin.es/mods) |
| Intel One Mono / Atkinson Mono | Font | Distinct letterforms | Replaces JetBrains Mono | ★★☆☆☆ 2. Comfort only, grade C | Low | [Intel](https://intel.com/content/www/us/en/company-overview/one-monospace-font.html) |
| claude-code-log | Transcript | HTML/Markdown transcript with tool noise stripped | High with cc-readable-transcript | ★★☆☆☆ 2. Long documents to read | Low | [GitHub](https://github.com/daaain/claude-code-log) |
| Spec Kit | Workflow | Spec → plan → tasks pipeline | High with your plan habit | ★★☆☆☆ 2. More documents to read | Medium | [Spec Kit](https://github.github.com/spec-kit/) |
| Ultraplan | Built-in (removed) | Browser plan review with comments | None | ★☆☆☆☆ 1. Removed by Anthropic | n/a | [Ultraplan docs](https://code.claude.com/docs/en/ultraplan.md) |
| prismantis | Mod (render) | Charts, coloured tables, chat bubbles | **Conflict:** same render sites as cc-readable-transcript | ★☆☆☆☆ 1. Clashes with your mod, and its tables are wide | Low | [GitHub](https://github.com/NahumLitvin/prismantis) |
| Usage meters (Context Bar etc.) | Mod (band) | Context and usage bars | High with your statusline | ★☆☆☆☆ 1. Already covered | Low | [statuslin.es](https://statuslin.es/mods) |
| OpenTelemetry export | Observability | Logs of accept/reject decisions | None | ★☆☆☆☆ 1. Needs a collector; overkill for one developer | High | [Monitoring docs](https://code.claude.com/docs/en/monitoring-usage) |
| Screen reader mode | Setting | Plain linear text UI | Conflicts with your mods | ★☆☆☆☆ 1. Built for VoiceOver users | Trivial | [Accessibility docs](https://code.claude.com/docs/en/accessibility) |
| Bionic reading.nvim | Neovim | Bolded word starts | None | ★☆☆☆☆ 1. Evidence points against it | Low | [PubMed](https://pubmed.ncbi.nlm.nih.gov/38723450/) |
| OpenDyslexic / overlays / tints | Font / colour | "Dyslexia" font or coloured tint | Replaces Nord | ★☆☆☆☆ 1. Grade A/D: no effect | Low | [Strathprints](https://strathprints.strath.ac.uk/97732/) |

============================================================
------------------------------------------------------------

## Top 5 to try first

- **1. Narrow the Claude pane and add line spacing.** Use 80–100 columns in tmux, Kitty `cell_height` around 125% and wider padding. It takes 5 minutes and you can undo it easily.
- **2. Read-aloud Stop hook.** Pipe the reply to `say` with code blocks removed and `"async": true`, and toggle it with an env var.
- **3. claude-inline-review.nvim.** Review each turn one hunk at a time in Neovim.
- **4. Kitty and Neovim type fixes.** Font 15+, italics off, and the dim grey raised to 4.5:1.
- **5. ADR hook on ExitPlanMode.** Get a short "why" for every plan you approve.

============================================================
------------------------------------------------------------

## Evidence notes and unverified claims

- **`last_assistant_message`:** one note cites the official hooks docs for this field. Another found it only in a [third-party article](https://dev.classmethod.jp/en/articles/claude-code-kokoro-tts-local-voice-response/). Test it on 2.1.352 before relying on it.
- **Nord contrast ratios:** I calculated these myself with the WCAG formula. They don't come from a source.
- **Community plugins and mods:** I read their READMEs but didn't test any against your mods. Star and install counts are small.
- **Line length for dyslexic readers:** I found no primary dyslexia study. Your own report is the strongest evidence here.
- **Left bars, row tint and width cap in your mod:** these are design ideas, not tested fixes.
- **No dyslexic-developer AI study:** the review and cognitive-load studies used mostly students without dyslexia.
- **Plan hooks and Plannotator:** the `tool_input.plan` field comes from the official hooks docs. I haven't run a length guard or Plannotator on 2.1.352. A hook matching `ExitPlanMode` also turns off the plan sidebar.
- **Plan budget of 40 lines:** this is my suggestion, sized to one screen, not a figure from a study.

============================================================
------------------------------------------------------------

## Conclusion

- **Space before style:** your problems are about where the eye goes on the page. Pane width, line spacing and audio do more for that than any font or colour.
- **Your mods are well placed:** cc-readable-transcript is the natural place to add a reply width cap and line-start marks. No outside tool does this.
- **Plans: shorter, then narrower:** fix the CLAUDE.md link so your plan rules load everywhere, cap plan length with a hook, and read plans in Neovim with `Ctrl+G`.
- **Transparency next step:** move from "Claude explains" to "I accept, reject and comment". That's the control you don't have yet.
