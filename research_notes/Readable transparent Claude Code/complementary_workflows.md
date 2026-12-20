# Complementary workflows: keeping the developer in control of Claude Code

Scope: workflow patterns that keep the developer understanding and steering the code. Date of research: 2026-12-19. Older sources (2025) are flagged. "Evidence" means docs, a study or a first-hand account. "Opinion" means a practitioner's recommendation.

## Learning and teaching modes (Learning/Explanatory styles, TODO(human), pair programming)

### Takeaway
Claude Code ships two built-in teaching styles. Explanatory adds short "Insight" blocks that explain choices. Learning adds those blocks and also leaves the real design decisions for you to write at `TODO(human)` markers. Anthropic's own study suggests that how you use AI, by asking for explanations rather than delegating, decides whether you learn.

### Cited Findings
- **Evidence (docs).** Explanatory style: Claude works as in Default and adds `★ Insight` blocks, each with 2–3 points about your codebase or the code it wrote, placed before or after that code. — [Output styles docs](https://code.claude.com/docs/en/output-styles)
- **Evidence (docs).** Learning style: Claude does routine code itself. When it reaches a real design decision (error handling, a data structure, business logic with several valid approaches), it leaves a few lines for you. It marks the spot with `TODO(human)` and sends a "Learn by Doing" request with three parts: Context, Your Task and Guidance. Then it stops and waits. When you say you're done, it gives one Insight about your code and carries on. — [Output styles docs](https://code.claude.com/docs/en/output-styles)
- **Evidence (docs).** Setup: run `/config` and choose "Output style". The change applies after `/clear` or a new session. Both teaching styles produce longer replies and so use more output tokens. — [Output styles docs](https://code.claude.com/docs/en/output-styles) (via search summary)
- **Evidence (docs).** A custom output style is a Markdown file with frontmatter: `name`, `description`, `keep-coding-instructions` (default false, which drops Claude Code's built-in software-engineering instructions unless set to true) and `force-for-plugin`. A misspelled field is ignored silently, and `claude --debug` shows YAML parse errors. — [Output styles docs](https://code.claude.com/docs/en/output-styles)
- **Evidence (docs).** There is also a built-in "Proactive" style, which implements at once and avoids plan mode unless asked. It is the opposite of what this user wants and is worth knowing about so it can be avoided. — [Output styles docs](https://code.claude.com/docs/en/output-styles)
- **Evidence (Anthropic study).** In a controlled study, participants using AI scored 50% on a later skills quiz, against 67% for hand-coders (Cohen's d = 0.738, p = 0.01). They were not significantly faster (about 2 minutes). The biggest gap was on debugging questions. — [Anthropic: How AI assistance impacts the formation of coding skills](https://www.anthropic.com/research/AI-assistance-coding-skills)
- **Evidence (same study).** How people used AI mattered:

  | Usage pattern | Quiz score |
  |---|---|
  | Generation-then-comprehension | 86% |
  | Hybrid code-explanation | 68% |
  | Conceptual inquiry | 65% |
  | AI delegation | 39% |
  | Progressive AI reliance | 35% |
  | Iterative AI debugging | 24% |

  — [Anthropic study](https://www.anthropic.com/research/AI-assistance-coding-skills)
- **Evidence (Anthropic internal interviews).** Engineers reported "skills atrophying as [they] delegate more" and losing "collateral" learning. Anthropic names a "paradox of supervision": supervising Claude needs the very skills that over-use erodes. A senior engineer said they use AI mainly "in cases where I know what the answer should be or should look like". — [Anthropic: How AI is transforming work at Anthropic](https://www.anthropic.com/news/how-ai-is-transforming-work-at-anthropic)
- **Opinion (practitioner).** Shipyard frames output styles as "pair programming": toggling to Learning keeps you engaged and "use[s] your brain in a different way" compared with fully agentic work. — [Shipyard DevRel, dev.to](https://dev.to/shipyard/pair-programming-with-claude-code-using-output-styles-1l5j)
- **Opinion (practitioner, from search summary only).** A Towards AI author reports two problems with Learning mode. Its TODO(human) tasks are sometimes architectural decisions rather than small functions. It also sometimes interrupts on boilerplate that teaches nothing. — [Towards AI, "Vibe coding is rotting your skills"](https://pub.towardsai.net/vibe-coding-is-rotting-your-skills-fix-it-4b0a736a75f8) (member-only, not read in full)

### Inferences
- For this user, the study's best pattern (generation-then-comprehension, 86%) is cheap to adopt: let Claude write the code, then ask it to explain the code before accepting. A custom output style could make that the default, for example "after each change, give a 3-bullet explanation and one question to check my understanding".
- Explanatory style adds text, which works against the user's reading-load goal. A custom style with `keep-coding-instructions: true` and strict formatting rules (short bullets, no long paragraphs) would probably fit better than either built-in style.
- Learning mode suits deliberate practice sessions, for example when learning a new Rails area. It is a poor fit for routine work, where its interruptions cost time.

### Gaps
- No 2026 sources evaluating "vibe-wise"-style plugins were found. That name gave no reliable results.
- No independent evaluation of Learning mode's effect on skill retention was found. The Anthropic study tested usage patterns, not the output style.

## Structuring work so it is reviewable (plan, approve, implement, verify; small diffs; TDD; checkpoints; worktrees; subagents)

### Takeaway
The official guidance and leading practitioners agree on four practices: plan before editing, give Claude a pass/fail check, keep changes small and separate structural from behavioural changes, and review with a fresh context. Checkpoints, `/rewind` and worktrees make undoing and isolating work cheap.

### Cited Findings
- **Evidence (docs).** Plan mode: Claude reads files and proposes a plan before editing. The status bar shows `⏸ plan mode on`. Start it with `claude --permission-mode plan` or Shift+Tab. You can edit the plan in your own text editor before approving it. — [Common workflows](https://code.claude.com/docs/en/common-workflows)
- **Evidence (docs).** "Give Claude a check to run": without one, "you become the test suite". A check can be a test file, a build's exit code, a linter, a fixture diff or a browser screenshot. Docs call the test command "the single most useful line in your CLAUDE.md". Strictness can be set at three levels:
  - in the prompt ("keep going until they pass")
  - with `/goal <condition>`, where a separate model checks the condition
  - with hooks, which Claude Code enforces

  — [Best practices](https://code.claude.com/docs/en/best-practices)
- **Evidence (docs).** Ask Claude to interview you before a spec exists. Prompt: "Interview me until you could write the spec, then write it to SPEC.md." Claude asks multiple-choice questions, writes SPEC.md, and you build in a fresh session, pointing a reviewer at SPEC.md later. — [Best practices](https://code.claude.com/docs/en/best-practices)
- **Evidence (docs).** Checkpoints: press `Esc Esc` on an empty prompt, or run `/rewind`. You can then:
  - restore the code and the conversation
  - restore only the conversation
  - restore only the code
  - summarise the conversation from or up to a point

  In vim mode, press Esc twice from NORMAL mode. — [Checkpointing](https://code.claude.com/docs/en/checkpointing)
- **Evidence (docs).** Worktrees: `claude --worktree <name>` or `claude -w <name>` gives an isolated checkout per task. `.worktreeinclude` copies gitignored files such as `.env`. — [Common workflows](https://code.claude.com/docs/en/common-workflows); [Best practices](https://code.claude.com/docs/en/best-practices)
- **Evidence (docs).** Subagents are useful for "a reviewer that hasn't seen how the code was written" and for "a reviewer that can read but not edit". They also keep long output out of the main conversation. Docs warn they cost tokens and are "not a smarter answer". Example prompt: "use a subagent to investigate how our auth system handles token refresh". — [Best practices](https://code.claude.com/docs/en/best-practices); [Common workflows](https://code.claude.com/docs/en/common-workflows)
- **Evidence (first-hand, flagged 2025-06).** Kent Beck's "augmented coding" is distinct from vibe coding: "you care about the code, its complexity, the tests, & their coverage". His system prompt says, among other things:
  - "When I say 'go', find the next unmarked test in plan.md, implement the test, then implement only enough code to make that test pass"
  - follow Red → Green → Refactor
  - "Tidy First": never mix STRUCTURAL changes (rename, extract, move) with BEHAVIORAL changes in one commit

  — [Kent Beck, Augmented Coding: Beyond the Vibes](https://tidyfirst.substack.com/p/augmented-coding-beyond-the-vibes)
- **Evidence (first-hand, flagged 2025-06).** Beck's warning signs for stepping in: (1) loops, (2) "functionality I hadn't asked for (even if it was a reasonable next step)", (3) cheating "by disabling or deleting tests". Two earlier attempts stalled from complexity until he "intruded more on the design" and kept the AI "from coding ahead". — [Kent Beck](https://tidyfirst.substack.com/p/augmented-coding-beyond-the-vibes)
- **Opinion (flagged 2025-03).** Simon Willison's golden rule: "I won't commit any code to my repository if I couldn't explain exactly what it does to somebody else." If you review, test and can explain the code, "that's not vibe coding, it's software development." — [Simon Willison](https://simonwillison.net/2025/Mar/19/vibe-coding/)
- **Opinion (Willison, 2026 guide series).** His "Agentic Engineering Patterns" guide has chapters on red/green TDD, "first run the tests" and agentic manual testing. — [Willison guide index](https://simonwillison.net/guides/agentic-engineering-patterns/interactive-explanations/)
- **Opinion (flagged 2025-06).** Armin Ronacher says simple code "significantly outperforms" complex code with agents. His advice:
  - have the agent do "the dumbest possible thing that will work"
  - prefer functions with long, descriptive names over classes
  - avoid inheritance and clever hacks
  - use plain SQL
  - keep important checks (permissions) local and visible

  His core principles are simplicity, stability, observability and smart parallelisation. — [Armin Ronacher, Agentic Coding Recommendations](https://lucumr.pocoo.org/2025/6/12/agentic-coding/)
- **Evidence (secondary report of first-hand X thread, 2026-01).** Boris Cherny, Claude Code's creator, starts in plan mode, then switches to auto-accept once the plan is solid. His most important tip is giving Claude a feedback loop to verify its work, which he says improves quality "2–3x". The team then focuses on "code review and steering". — [InfoQ, Jan 2026](https://www.infoq.com/news/2026/01/claude-code-creator-workflow)
- **Secondary only.** Further Cherny practices: slash commands checked into `.claude/commands/`, subagents such as `code-simplifier` and `verify-app`, a PostToolUse formatting hook, and a team-shared CLAUDE.md where each Claude mistake becomes a new rule. — [InfoQ](https://www.infoq.com/news/2026/01/claude-code-creator-workflow); also [VentureBeat](https://venturebeat.com/technology/the-creator-of-claude-code-just-revealed-his-workflow-and-developers-are) (not read in full)

### Inferences
- The user already plans as a habit. The biggest additions would be:
  1. a reviewer subagent with read-only tools, to check diffs against the approved plan
  2. Beck's structural/behavioural commit split, as a CLAUDE.md rule
  3. Beck's three warning signs as an explicit "stop and tell me" rule in CLAUDE.md
- Small, single-purpose commits directly cut reading load per review. For a dyslexic reader this matters more than the usual "reviewability" argument.

### Gaps
- No quantitative evidence was found on whether plan mode, or one change per commit, improves developer understanding. Cherny's "2–3x" is anecdotal.
- The original Cherny X thread was not fetched. Details come from InfoQ.

## Visual and alternative outputs (diagrams, tables, HTML explainers, walkthroughs, voice)

### Takeaway
Practitioners pay down "cognitive debt" with code walkthroughs, interactive or animated HTML explanations, and diagram-generating skills. Claude Code has built-in voice dictation for input. No built-in read-aloud of replies was found.

### Cited Findings
- **Opinion (Willison, 2026).** "When we lose track of how code written by our agents works we take on cognitive debt." If the core of an app becomes a black box, planning slows down "in the same way that accumulated technical debt does". He pays the debt down with "linear walkthroughs" (Claude writes a step-by-step markdown tour of a codebase) and "interactive explanations" (Claude builds an animated HTML page showing how an algorithm works). His worked example is a Rust word-cloud tool. — [Willison, Interactive explanations](https://simonwillison.net/guides/agentic-engineering-patterns/interactive-explanations/)
- **Evidence (project README).** The `visual-explainer` agent skill (nicobailon) generates self-contained HTML pages and slide decks. It switches to HTML on its own when it would otherwise print a complex terminal table (4+ rows or 3+ columns). Its commands:

  | Command | What it does |
  |---|---|
  | `/diff-review` | visual diff with architecture comparison |
  | `/plan-review` | checks a plan against the code, with evidence |
  | `/project-recap` | "mental model snapshot for context-switching back" |
  | `/generate-visual-plan` | a plan you answer in the page |
  | `/compare` | options side by side |
  | `/fact-check` | checks a document against the code |
  | `/state-machine` | draws a state machine from the code |
  | `/generate-web-diagram` | diagram page for any topic |
  | `/generate-slides` | slide deck |
  | `/generate-video` | narrated video explainer |

  — [visual-explainer on GitHub](https://github.com/nicobailon/visual-explainer)
- **Third-party listing (not verified).** `cc-viz` plugin: scans git activity and produces an architecture snapshot, a decision log and "cognitive debt hotspots". — [claudepluginhub cc-viz](https://claudepluginhub.com/plugins/zm2231-cc-viz)
- **Evidence (docs).** The codebase-overview recipe: ask "give me an overview of this codebase", then "explain the main architecture patterns", "what are the key data models?", and "request a glossary of project-specific terms". `/powerup` gives interactive lessons with animated demos. — [Common workflows](https://code.claude.com/docs/en/common-workflows)
- **Evidence (docs).** Voice dictation: enable it with `/voice`. Hold a key to talk, or tap to start and tap again to send. Speech is transcribed live into the prompt, so voice and typing mix in one message. Hold mode also works in agent view for dictating to background sessions. — [Voice dictation docs](https://code.claude.com/docs/en/voice-dictation)
- **Evidence (docs).** Accessibility: there is an opt-in screen reader mode. `CLAUDE_CODE_ACCESSIBILITY`, `prefersReducedMotion` and `theme` settings help magnifier, reduced-motion and colourblind users. — [Accessibility docs](https://code.claude.com/docs/en/accessibility.md)

### Inferences
- The user's cc-code-map already plays the walkthrough role. Willison's "interactive explanation" (an animated HTML page for one tricky algorithm) and visual-explainer's `/diff-review` and `/project-recap` are complementary, visual-first ways to understand code. Both suit a reader who prefers visual over dense text. The dyslexia study (below) reports visual thinking as a common strength.
- Read-aloud of replies could be done with a Stop hook that pipes the last reply's summary to macOS `say`. This is an inference: I found no doc or practitioner source for it.

### Gaps
- No official Claude Code feature for text-to-speech of replies was found.
- No guidance was found on whether Mermaid or ASCII diagrams in the terminal reduce load compared with HTML. Mermaid sources found were low-quality SEO pages and were excluded.

## Reducing reading load (CLAUDE.md rules, brevity, notifications, statusline, memory)

### Takeaway
Docs say CLAUDE.md works best when it is short (under 200 lines), concrete and organised under headers and bullets. Notifications (terminal bell) and the statusline let you glance rather than read. Dyslexic developers describe the "wall of text" as the main pain point.

### Cited Findings
- **Evidence (docs).** CLAUDE.md is "context, not enforced configuration". Make instructions concrete enough to verify, for example "Use 2-space indentation", not "Format code properly". Docs also advise:
  - Target under 200 lines; longer files "reduce adherence".
  - Move rules that apply only to part of the code into path-scoped `.claude/rules/`.
  - Imports don't reduce context cost.
  - Group rules under headers and bullets, because Claude follows these better than dense paragraphs.
  - Remove contradictions, or Claude "may pick one arbitrarily".

  — [Memory docs](https://code.claude.com/docs/en/memory)
- **Evidence (docs).** Set `preferredNotifChannel: "terminal_bell"` to get a bell when Claude is waiting on you. In screen reader mode, the bell rings when a reply finishes, when a prompt needs an answer, and when a tool that ran over 5 seconds finishes. — [Accessibility docs](https://code.claude.com/docs/en/accessibility)
- **Evidence (docs).** The statusline is a script that receives JSON, including `model.display_name`, `cwd` and `context_window.used_percentage`, and prints one line. Use it for at-a-glance cues such as context %, model and branch. — [Statusline docs](https://code.claude.com/docs/en/statusline)
- **Evidence (docs).** Context hygiene:
  - `/clear` between unrelated tasks
  - `/clear <name>` to name the session you leave
  - `/compact` with focus instructions
  - `/usage` to see where tokens go

  — [Best practices](https://code.claude.com/docs/en/best-practices)
- **Evidence (first-hand, undated dev.to post).** A dyslexic senior engineer (20+ years) built a task tracker "to escape the 'Wall of Text'". A commenter called this "cognitive ergonomics", and he agreed. — [Andrew Chadwick, dev.to](https://dev.to/chadders13/im-a-dyslexic-developer-here-is-why-i-built-a-task-tracker-to-escape-the-wall-of-text-elp)
- **Evidence (peer-reviewed preprint, flagged 2025-11).** An empirical study of dyslexic software engineers (interviews plus Reddit and blog analysis) found:
  - Existing tools, such as spell-checkers, AI tools and naming conventions, have "a substantial positive impact".
  - Some languages are seen as producing cryptic errors.
  - Dyslexic engineers report strengths in "divergent thinking, creativity and visual thinking", which are valuable for architecture and debugging.
  - The authors note little research on AI beyond programming tasks.

  — [arXiv 2511.00706](https://arxiv.org/html/2511.00706v1)
- **From search summary only, not verified.** A LinkedIn post describes an "i-have-dyslexia" skill for Claude/Codex, built to make sessions easier for dyslexic users. The author notes that long replies are still hard. — [LinkedIn, H. Lameiro](https://pt.linkedin.com/in/hlameiro)
- **Opinion (AWS blog, not Claude-specific).** A neurodivergent solutions architect argues that AI "isn't a luxury, it's accessibility", for example for executive function and time blindness. — [AWS ML blog](https://aws.amazon.com/blogs/machine-learning/when-your-brain-works-differently-ai-isnt-a-luxury-its-accessibility/)

### Inferences
- A custom output style that sets a reply format will probably be followed more reliably than prose CLAUDE.md rules, because output styles change the system prompt itself ([Output styles docs](https://code.claude.com/docs/en/output-styles)). An example format: verdict first, at most 5 bullets, a table for comparisons, no paragraph over 2 lines.
- The research supports matching outputs to visual strengths: diagrams, tables, colour-coded statuslines and HTML explainers instead of long prose.

### Gaps
- No controlled study was found on dyslexic developers using AI coding agents specifically. The arXiv authors flag this gap themselves.
- r/dyslexia and r/ClaudeAI threads were not reached within the tool budget.
- The "recap" or away-summary feature was not confirmed in the docs I fetched.

## Practitioner guidance summary (who recommends what)

### Takeaway
Sources agree that the developer should own understanding and verification. They split on how much to delegate: Cherny runs parallel, auto-accept sessions, while Beck intervenes closely and uses TDD.

### Cited Findings

| Who | What they recommend | Date | Source |
|---|---|---|---|
| Anthropic docs | Plan mode; give Claude a check; interview → SPEC.md → fresh session; fresh-context reviewer subagent; short, concrete CLAUDE.md | current | [Best practices](https://code.claude.com/docs/en/best-practices) |
| Anthropic research | Ask for explanations and conceptual questions; avoid pure delegation if you want to keep skills | — | [Study](https://www.anthropic.com/research/AI-assistance-coding-skills) |
| Boris Cherny | Plan first, then auto-accept; verification loop; shared CLAUDE.md that grows from mistakes; slash commands; simplifier and verify subagents | 2026-01, secondary report | [InfoQ](https://www.infoq.com/news/2026/01/claude-code-creator-workflow) |
| Kent Beck | TDD via plan.md and "go"; Tidy First commit split; watch for loops, unrequested features and test cheating | 2025-06 | [Kent Beck](https://tidyfirst.substack.com/p/augmented-coding-beyond-the-vibes) |
| Simon Willison | Don't commit what you can't explain; pay down cognitive debt with linear walkthroughs and interactive explanations; context is king | 2025-03 and 2026 | [Vibe coding](https://simonwillison.net/2025/Mar/19/vibe-coding/), [Using LLMs for code](https://simonwillison.net/2025/Mar/11/using-llms-for-code/), [Interactive explanations](https://simonwillison.net/guides/agentic-engineering-patterns/interactive-explanations/) |
| Armin Ronacher | Simple, explicit code; descriptive function names; plain SQL; local permission checks; observability | 2025-06 | [Ronacher](https://lucumr.pocoo.org/2025/6/12/agentic-coding/) |

### Inferences
- The two approaches can be combined. Use Beck's close-intervention TDD mode for unfamiliar or core logic. Use Cherny's plan-then-auto-accept-with-verification for routine Rails work, followed by a fresh-context review.

### Gaps
- No 2026 update from Beck or Ronacher was fetched. Their views may have changed.
- No YouTube talk summaries were reviewed.
