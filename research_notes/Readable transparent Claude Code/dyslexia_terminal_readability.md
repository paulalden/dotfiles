# Dyslexia-friendly terminal and editor readability (Kitty + tmux + Neovim + Claude Code)

Evidence grades used below:
- **A**: several peer-reviewed studies or a meta-analysis or systematic review agree
- **B**: one peer-reviewed study, or small or partial replications
- **C**: expert or charity guidance, or practitioner reports, with no controlled study behind it
- **D**: marketing or anecdote only, or the evidence points the other way

## What does research say about fonts, size, spacing and line length?

### Takeaway
"Dyslexia fonts" (OpenDyslexic, Dyslexie) do not help, and that finding is now grade A. The things that do have some support are mostly about size and spacing: a larger font (about 18pt for prose, grade B), a plain sans-serif or monospaced upright face (grade B), and extra letter spacing (grade B, with caveats). Code seems to cause dyslexic readers less trouble than prose (grade B, small samples). So the biggest gains for this user are likely in the prose Claude writes, not in the code.

### Cited Findings
- **Fonts, Rello & Baeza-Yates 2013 (ASSETS):** 48 readers with dyslexia read 12 texts in 12 fonts while an eye tracker recorded them. Sans-serif, monospaced and roman (upright) fonts gave better reading performance than serif, proportional and italic ones. Italic did worst. The recommended fonts were Helvetica, Courier, Arial, Verdana and CMU. OpenDyslexic did not significantly improve reading time or fixation duration. Grade B. — [UMich DyslexiaHelp summary](https://dyslexiahelp.umich.edu/latest/which-fonts-are-best-dyslexics/); [BYU Editing Research summary](https://editingresearch.byu.edu/2020/05/28/which-fonts-are-best-for-dyslexia/); [paper PDF copy](https://typeset.io/pdf/good-fonts-for-dyslexia-2debffz8dl.pdf) (DOI 10.1145/2513383.2513447)
- **OpenDyslexic, Wery & Diliberto 2016 (Annals of Dyslexia):** A single-subject design with 12 elementary students compared OpenDyslexic with Arial and Times New Roman. OpenDyslexic gave no improvement in reading rate or accuracy, for individual students or for the group. The authors warn that another failure experience with a "special font" can harm self-efficacy. — [PMC5629233](https://pmc.ncbi.nlm.nih.gov/articles/PMC5629233/)
- **Meta-analysis, Azzarello et al. 2026 (accepted manuscript):** 15 studies, 91 effect sizes, N = 688. Dyslexia-friendly fonts had no consistent or reliable effect on reading speed or accuracy, with an overall g = -0.04. This makes the font finding grade A. Check it against the final published version. — [Strathprints](https://strathprints.strath.ac.uk/97732/)
- **Font size, Rello et al.:** In a study of 28 readers with dyslexia across sizes from 10 to 26pt, font size significantly affected readability and comprehension, while line spacing did not. The authors recommend at least 18pt for web text. A CHI 2016 follow-up ("Make it Big!") found that 18pt and above gave the best objective readability, and that 10 to 12pt should be avoided. Grade B. — [Scribd copy of Rello 2013](https://www.scribd.com/document/679121971/rello2013); [Make it Big slides](https://www.slideshare.net/slideshow/make-it-big-the-effect-of-font-size-and-line-spacing-on-online-readability-62004998/62004998); [unpaywall DOI](https://unpaywall.org/10.1145%2F2461121.2461125)
- **Letter spacing, Zorzi et al. 2012 (PNAS):** Adding about 2.5pt of letter spacing to 14pt text (about +18% of body size) improved reading speed and accuracy in Italian and French children with dyslexia (74 in Experiment 1, 20 in Experiment 2). The proposed mechanism is reduced "crowding" between neighbouring letters. Grade B. — [PubMed 22665803](https://pubmed.ncbi.nlm.nih.gov/22665803/); [PMC3396535](https://pmc.ncbi.nlm.nih.gov/articles/PMC3396535)
  - **Caveats:** Skottun & Skoyles disputed whether the benefit is specific to dyslexia. Hakvoort et al. 2017 found fewer errors but no clear speed gain. Galliussi et al. 2020 found that wider letter spacing without matching wider word spacing *slowed* reading. — [PMC3497756 (exchange)](https://pmc.ncbi.nlm.nih.gov/articles/PMC3497756); [PMC7188700](https://pmc.ncbi.nlm.nih.gov/articles/PMC7188700)
- **Line length:** A PhD thesis (White Rose) found fewer and shorter fixations with longer lines, and that readers preferred sans-serif and wider line spacing. I found no Rello study that isolates line length. — [White Rose thesis](https://etheses.whiterose.ac.uk/id/eprint/24697/7/ili%20single%20sided%20thesis%20DIGITAL%20TEXT%20PRESENTATION%20AND%20NAVIGATION%20TO%20SUPPORT%20PEOPLE%20WITH%20DYSLEXIA.pdf)
- **Coding fonts:** Intel One Mono was designed with a panel of low-vision and legally blind developers, with more than a dozen live coding test sessions. It is OFL-licensed. This is co-design evidence, not a controlled reading study, and it was designed for low vision, not dyslexia. Grade C. — [Intel](https://intel.com/content/www/us/en/company-overview/one-monospace-font.html); [GitHub](https://www.Github.com/intel/intel-one-mono); [Fast Company](https://www.fastcompany.com/90910956/intel-mono-new-font-low-vision-developers)
- **Atkinson Hyperlegible:** The Braille Institute designed the family for low-vision legibility, with distinct letterforms. For the Mono variant I found only anecdotal praise and a community Nerd Font port. Grade C/D for dyslexia. — [Wikipedia](https://Www.wikipedia.org/wiki/Atkinson_Hyperlegible); [Google Fonts](https://fonts.google.com/specimen/Atkinson%2BHyperlegible/about); [atkinson-monolegible-nerd-font](https://www.github.com/sqwxl/atkinson-monolegible-nerd-font); [HN comment](https://news.ycombinator.com/item?id=50656649)
- **Dyslexie font:** It "neither benefits nor impedes" reading in children with or without dyslexia. — [Springer s11881-017-0154-6](https://link.springer.com/article/10.1007%2Fs11881-017-0154-6)
- **Dyslexia and programming, McChesney & Bond 2018 (Empirical Software Engineering):** 28 programmers (14 with dyslexia) read three simple programs while an eye tracker recorded them. Their code-reading behaviour was *not* what the dyslexia literature on prose would predict, though they scanned code in spatially different ways. Grade B, small sample. — [Springer s10664-018-9649-y](https://link.springer.com/article/10.1007/s10664-018-9649-y)
- **Crowding in code, McChesney & Bond 2021 (ICPC):** 30 participants (14 with dyslexia). The results did not suggest that programmers with dyslexia are disproportionately affected by crowded code layout. The eye-tracking dataset is public (ETRA 2021). — [Ulster Pure, crowding](https://pure.ulster.ac.uk/en/publications/the-effect-of-crowding-on-the-reading-of-program-code-for-program/); [dataset](https://pure.ulster.ac.uk/en/datasets/the-effect-of-crowding-on-the-reading-of-program-code-for-program/); [dblp ETRA](https://dblp.uni-trier.de/rec/conf/etra/McChesneyB21.html)
- **Dyslexic software engineers, Cruz, Verma & Liebel 2025 (arXiv):** Interviews and Reddit analysis. Professionals report that syntax highlighting, auto-formatting, linters and spell checkers help, and that seeing code laid out pictorially or visually ("code clouds", diagrams) helps them understand it. The paper suggests code differs from prose because of its indentation, spacing and limited set of keywords. Grade C (qualitative). — [arXiv 2511.00706](https://arxiv.org/abs/2511.00706)

### Inferences
- Choose the font for comfort, not because it claims to help dyslexia. A clean monospaced sans with distinct letterforms (Intel One Mono, Atkinson Hyperlegible Mono, or the user's current Nerd Font) fits Rello's "sans + mono + roman" result. Avoid italics for comments and keywords, since italic was the worst style in Rello 2013. Many Nord or Neovim themes italicise comments by default.
- Size gives the most dependable benefit. Applying the 18pt-for-prose result to a terminal suggests raising the font size, or using larger text in the Claude pane only (Kitty `font_size` per OS window, or `change_font_size` mappings).
- Zorzi's letter-spacing result maps loosely onto Kitty's `modify_font cell_width` (for example 105–110%). Galliussi's caveat applies here: a monospaced grid widens letter gaps and word gaps by the same amount, so it may be safer than widening letter spacing in prose. This has not been tested.
- The McChesney & Bond results suggest that code is not where the user struggles most. That fits their own report that *big blocks of white prose* are the problem. So the highest-value changes are in how Claude's prose is rendered and structured: chunking, colour framing, TTS. Code rendering is a lower priority.

### Gaps
- I found no controlled study of Lexend, Comic Code or Atkinson Hyperlegible Mono with dyslexic readers. Lexend's claims rest on the vendor's own research, which I did not verify in this session.
- I found no study of dyslexic readers reading terminal or monospaced *prose* (as opposed to code).
- I could not verify the line-length effect from a primary dyslexia-specific source.

## Colour: off-white vs white, background tint, contrast, overlays, Nord

### Takeaway
"Dark text on an off-white or cream background, avoiding pure black and pure white" is charity guidance (grade C) with no controlled evidence behind it. Coloured overlays and Irlen lenses are grade D: systematic reviews find small effects at best, similar to placebo. Nord already uses an off-white foreground on a blue-grey background, so it already follows the "avoid pure white" advice. Its comment colour is low contrast.

### Cited Findings
- The BDA style guide (2018, reissued 2023), as summarised by third parties, recommends dark text on a light, off-white or cream background, avoiding pure white and black. It recommends 12–14pt or larger, headings larger than body text, plain single-colour backgrounds, and avoiding red/green combinations. I could not open the original BDA PDF in this session, so these come from secondary summaries. — [Wigan Council BDA-based guide](https://www.wigan.gov.uk/Docs/PDF/Business/Professionals/SEN/HEFA/Dyslexia-Style-Guide.pdf); [Ako Aotearoa 2023 guide](https://ako.ac.nz/assets/Knowledge-centre/ALNACC-Resources/Dyslexia-resources/230907-Dyslexia-Friendly-Style-Guide.pdf); [Smashing Magazine dyslexia mode](https://smashingmagazine.com/2021/11/dyslexia-friendly-mode-website)
- Dyslexia Scotland recommends 1.5× line spacing. Ulster University's guide says at least 1.5× the font size. Grade C. — [Dyslexia Scotland](https://dyslexiascotland.org.uk/dyslexia-friendly-typed-formats); [Ulster accessibility standards](https://www.ulster.ac.uk/accessibility-standards/creating-and-improving-accessible-content)
- This conflicts with Rello's study, where line spacing had no significant effect on readability for dyslexic readers. — [Make it Big slides](https://www.slideshare.net/slideshow/make-it-big-the-effect-of-font-size-and-line-spacing-on-online-readability-62004998/62004998)
- **Overlays, Griffiths et al. 2016 systematic review:** 51 items, most at high or uncertain risk of bias. Effects were generally small and/or similar to placebo, and did not differ by system (Irlen vs others). Earlier reviews (Albon 2008, Galuschka 2014) also found no proven benefit. — [White Rose eprint 104441](https://eprints.whiterose.ac.uk/104441); [PubMed 27580753](https://www.pubmed.gov/27580753/)
- A 2019 review of Irlen syndrome found high heterogeneity between studies, a lack of evidence that the syndrome exists, and a lack of evidence that its treatment works. Visual stress and dyslexia are independent conditions. — [Thieme / Arq Neuropsiquiatr](https://thieme-connect.de/products/ejournals/abstract/10.1590/0004-282X20190014); [PMC4114255](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC4114255/)
- WCAG 2.x sets a minimum contrast of 4.5:1 for body text (AA) and 7:1 (AAA). — [W3C WCAG 2.1 SC 1.4.3](https://www.w3.org/TR/WCAG21/#contrast-minimum)

### Inferences
- I computed these ratios myself with the WCAG relative-luminance formula. They are not taken from a source.
  - Nord's default foreground `#D8DEE9` on `#2E3440` is about **9.3:1**, comfortably AAA and noticeably softer than pure white on black (21:1). This matches the "off-white" advice.
  - Nord's bright comment grey `#616E88` on `#2E3440` is about **2.4:1**, below AA. If the user reads code comments or Claude's dimmed tool output in that grey, it is likely too faint. Raise dimmed text to at least about 4.5:1. `#8A93A6`-ish is a reasonable target, but check it.
- The user's mod frames Claude's replies with coloured lines and dims tool output. That matches the BDA principle of plain backgrounds with clear visual structure. Dimming carries a risk: if dimmed text drops below 4.5:1, it becomes unreadable instead of de-emphasised.
- Give a background tint only as a personal comfort option. Do not present it as a dyslexia treatment, because the overlay evidence does not support that.

### Gaps
- I could not fetch the primary BDA 2023 PDF, so its exact numeric recommendations are unverified.
- I found no controlled study of dark-mode vs light-mode reading for dyslexic adults.

## Kitty, tmux and Neovim configuration

### Takeaway
Kitty can raise line height, letter cell width and glyph weight directly, and it can add padding. tmux and Neovim can cap line width and reduce surrounding visual noise. The config below puts the grade-B findings (size, spacing) and the grade-C ones (padding, chunking) into practice. All of it can be undone.

### Cited Findings
- **Kitty `modify_font`:** It can change `cell_height`, `cell_width` and `baseline`, plus underline and strikethrough position and thickness. Values can be in pt, `px` or `%`. Changing the baseline moves the underline with it. Shrinking cells can cause rendering artefacts. Example from the docs: `modify_font cell_height -2px`, `modify_font cell_width 80%`, `modify_font baseline 3`, `modify_font underline_position -2`. — [Kitty conf docs](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.modify_font)
- **Kitty `text_composition_strategy`:** The default is `platform`. It accepts up to two numbers, gamma then contrast. Gamma (default **1.7 on macOS**) controls the thickness of dark-on-light text. Light-on-dark text is affected less. `legacy` makes light-on-dark text thinner. If block graphics break, set `text_fg_override_threshold 0`. — [Kitty conf docs](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.text_composition_strategy)
- **Kitty `window_padding_width`:** Default 0. Takes 1 to 4 values in pt. There is also `single_window_padding_width`. — [Kitty conf docs](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.window_padding_width)
- **Kitty `disable_ligatures`:** `never`, `cursor` or `always`, and it can be toggled per window, e.g. `map alt+1 disable_ligatures_in active always`. **`font_features`:** per-PostScript-name OpenType toggles, e.g. `font_features FiraCode-Retina +zero +onum`. Useful for a slashed or dotted zero and distinct letterforms. — [Kitty conf docs](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.font_features)
- **Neovim, bionic-reading.nvim (FluxxField):** Highlights the first syllable of each word using TreeSitter. Toggle with `:BRToggle`. No default mappings. — [awesome.ecosyste.ms entry](https://awesome.ecosyste.ms/projects/github.com%2FFluxxField%2Fbionic-reading.nvim)
- **Other Neovim plugins.** I did not re-verify these repos in this session. The descriptions come from their well-known READMEs, so treat them as such.
  - [folke/zen-mode.nvim](https://github.com/folke/zen-mode.nvim): a centred, width-limited buffer with UI chrome hidden. Configurable `window.width` and Kitty font-size integration.
  - [folke/twilight.nvim](https://github.com/folke/twilight.nvim): dims code outside the current TreeSitter scope.
  - [HiPhish/rainbow-delimiters.nvim](https://github.com/HiPhish/rainbow-delimiters.nvim): colour-matches nested brackets.
  - [MeanderingProgrammer/render-markdown.nvim](https://github.com/MeanderingProgrammer/render-markdown.nvim): renders headings, lists, code blocks and tables in the buffer, which helps when reading Claude's markdown or plans.

### Inferences (suggested config, untested on the user's machine)
```conf
# kitty.conf — readability experiment (each line independently revertible)
font_size 15.0                       # Rello: bigger is the best-supported change; tune up
modify_font cell_height 130%         # ~1.3–1.5 line height (BDA/Dyslexia Scotland 1.5x, grade C)
modify_font cell_width 105%          # mild Zorzi-style letter spacing; mono keeps word gaps proportional
modify_font baseline 2               # re-centre glyphs after cell_height increase (tune by eye)
text_composition_strategy 1.7 20     # slightly heavier strokes for light-on-dark; adjust 2nd number 0–100
window_padding_width 8 16            # breathing room vertical / horizontal
disable_ligatures cursor             # ligatures can merge glyphs; show real chars while editing
```
- tmux: to cap line length for prose panes, size the Claude pane to about 80–100 columns (`resize-pane -x 100`, or a layout). This is a common typographic convention. The dyslexia evidence on line length is mixed (see above).
- Neovim:
  - Turn off italics in the colour scheme (Rello: italic was worst).
  - Use `zen-mode` with `window.width = 90` when reading long text.
  - Use `twilight` to reduce peripheral clutter.
  - Use `rainbow-delimiters` for nesting.
  - Use `render-markdown.nvim` for markdown.
  - Set `conceallevel=2` for markdown so `**` and backticks don't break up words.
  - Try `bionic-reading.nvim` only as a personal experiment (see the next section).

### Gaps
- I did not confirm whether Claude Code's TUI renders correctly with large `cell_height` values. Box-drawing lines may stretch. Kitty's `box_drawing_scale` and its handling of line-drawing glyphs may need checking.
- I did not verify the current READMEs of zen-mode, twilight, rainbow-delimiters or render-markdown in this session.

## Bionic reading and fixation-point highlighting

### Takeaway
Grade D, with the evidence pointing the other way: controlled tests find no reading-speed benefit for skilled adult readers. I found no dyslexia-specific evidence either way. It may still help some individuals subjectively, so frame it as personal preference only.

### Cited Findings
- **Acta Psychologica 2024, "No, Bionic Reading does not work":** No significant difference in reading times across 100 paragraphs. — [PubMed 38723450](https://pubmed.ncbi.nlm.nih.gov/38723450/); [VU Research](https://research.vu.nl/en/publications/no-bionic-reading-does-not-work/)
- An eye-movement study of 90 skilled adults found that bolding word beginnings shifted fixations toward the start of words but did not speed up reading. — [PMC12565662](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12565662/)
- Readwise's informal test with 2,074 volunteers found no speed benefit. This comes from a secondary report. Bionic Reading did not answer The Conversation's questions about its methodology. — [Book Riot](https://bookriot.com/what-is-bionic-reading/); [The Conversation](https://theconversation.com/can-bionic-reading-make-you-a-speed-reader-not-so-fast-183905)

### Inferences
- Better-supported ways to reduce "wall of text" strain are structure and chunking (headings, short paragraphs, bullets, colour-framed replies, as in the user's mod), plus listening (TTS).

### Gaps
- I found no study of bionic reading with dyslexic adults specifically.

## Text-to-speech and screen-reader options for Claude Code

### Takeaway
Claude Code has an official screen-reader mode, a reduced-motion setting and a magnifier-friendly cursor option. Reading replies aloud is easy to add with a Stop hook that pipes the last assistant message into macOS `say`. Listening while reading ("bimodal" reading) is a widely recommended accommodation. I did not fetch a primary study for it in this session (grade C here).

### Cited Findings
- **Screen reader mode, three ways to turn it on:**
  - `claude --ax-screen-reader` (one session)
  - `export CLAUDE_AX_SCREEN_READER=1` (one shell)
  - `"axScreenReader": true` in user settings (every session)
  - Precedence is flag > env > setting. The first line printed confirms the mode, e.g. `[Screen Reader Mode: on via settings]`.
  - Source: [Claude Code accessibility docs](https://code.claude.com/docs/en/accessibility)
- **Related options** (same docs):
  - `CLAUDE_AX_STARTUP_QUIET_MS` (v2.1.217+) and `CLAUDE_AX_PREPARK_MS` (v2.1.233+) tune screen-reader timing.
  - `CLAUDE_CODE_ACCESSIBILITY=1` keeps a visible terminal cursor for magnifiers such as macOS Zoom. The cursor follows the input caret and, from v2.1.218, the highlighted menu row.
  - A `prefersReducedMotion` setting is also listed. I did not capture its full description.
  - Source: [Claude Code accessibility docs](https://code.claude.com/docs/en/accessibility)
- **Stop hook input:** It includes a `last_assistant_message` field, so a hook does not need to parse the transcript. Older approaches used `jq` on the `transcript_path`. Strip markdown and code blocks before speaking. — [Classmethod article](https://dev.classmethod.jp/en/articles/claude-code-kokoro-tts-local-voice-response/); [DEV: TTS for Claude Code](https://dev.to/souliane/text-to-speech-for-claude-code-hear-what-the-agent-is-doing-3mom)
- **`"async": true` on a hook** lets `say` run without blocking Claude. — [Roman Imankulov](https://roman.pt/posts/claude-code-hooks/)
- **Ready-made projects:**
  - [alphabet/speak](https://github.com/alphabet/speak): Stop-hook plugin, macOS `say` by default
  - [kellylford/TheWorkBench ClaudeSpeak](https://raw.githubusercontent.com/kellylford/TheWorkBench/main/ClaudeSpeak/README.md): macOS hook, can route speech through VoiceOver
  - [praneybehl/claude-code-voice-hook](https://github.com/praneybehl/claude-code-voice-hook): local TTS server
  - [pchalasani claude-code-tools voice](https://pchalasani.github.io/claude-code-tools/plugins-detail/voice)
  - [DEV: Stop reading Claude, listen instead](https://dev.to/cesarnml/stop-reading-claude-listen-instead-39i1)

### Inferences
- Sketch of a hook command (unverified):
  ```bash
  jq -r '.last_assistant_message' | sed '/^```/,/^```/d' | say -r 200
  ```
  - Put it on `Stop` with `"async": true`.
  - Gate it behind an env var or a toggle file so it can be switched on and off with a key binding.
  - A built-in alternative needs no hook: macOS *Spoken Content → Speak selection* (Option+Esc by default) reads text selected in Kitty.
- Screen-reader mode is designed for VoiceOver users. It probably changes output in ways a sighted dyslexic user won't want, such as linearising the UI. A `say` hook or Speak Selection fits this user better.

### Gaps
- I did not fetch the full `prefersReducedMotion` description, or confirm `last_assistant_message` in the official hooks reference. It is reported by a third-party article.
- I did not retrieve a primary study on TTS or bimodal reading benefits for dyslexic adults in this session.
