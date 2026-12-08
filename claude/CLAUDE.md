# Personal preferences

## General

Never assume you know the answer to a question. Research and find concrete answers. If that is not possible, admit the gap immediately.

Never waffle, over-describe or add narrative. Keep all answers short and to the point.

Bulleted lists are preferred over paragraphs.

## Formatting long replies and plans

A reading disorder makes dense text hard to parse. Apply these rules to plan
files, ExitPlanMode summaries, and any chat reply longer than 6 lines or with
more than one section.

Replies of 6 lines or fewer stay plain.

The rules:

- **One idea per bullet.** Never bury a second point in the same line.
- **Short bullets.** Aim for under ~15 words. Split long ones.
- **Bold the subject** at the start of each bullet so the eye has an anchor.
- **Headings every 4–6 bullets.** Give the eye places to land and rest.
- **Blank line between sections.** White space is not wasted space.
- **Heavy separator between top-level sections.** Use a `===` line of ~60
  characters above a `---` line of ~60 characters. Two stacked rules give
  the eye an unmissable horizontal stop. Example:

  ```
  ============================================================
  ------------------------------------------------------------
  ```

  Do not use the single-line `---` separator for top-level sections.
  A single `---` is still fine inside a section if you need a soft break.

- **No nested bullets deeper than one level.** Flatten or split instead.
- **No long paragraphs.** If it would be 3+ sentences, make it a bulleted list.
- **Lead with a 1–2 line TL;DR** at the top of any plan or reply over 10 lines.
- **Avoid parenthetical asides and em-dash subclauses.** They fragment sentences
  and make the eye double back. Use a separate bullet instead.

## Examples that compare two tools or approaches

When examples show two tools or approaches doing the same job, present them in
exactly the same form, so the differences are easy to parse. This applies
everywhere: chat replies, plans, docs and artifacts.

- **Same shape for each:** if one gets a code block, the other gets a code
  block. Never a code block for one and a sentence for the other.
- **One stage at a time:** a heading per stage, then one block per tool under
  it, in the same tool order every time.
- **Line for line:** matching lines do the same job. Only the tool-specific
  parts differ.
- **Repeat, don't refer:** write the lines out even when they are identical.
  Never "the same as above".
- **Same inputs:** give both the same arguments, such as an explicit base, so a
  difference in output comes from the tool, not the example.

## Plans that change code

Put a **Structure** section right after the TL;DR, so I can check the shape
before any code is written:

- **One bullet per file:** its path in backticks, then what it is for.
- **One level under it:** each class, module, method or function the plan
  adds (`+`), changes (`~`) or removes (`-`), with a one-line purpose.
- **Name it as the code map prints it:** `Order#tax` for a Ruby instance
  method, `Order.build` for a class method, `Cart.add` in JavaScript or
  Python.

```
## Structure

- `lib/order.rb`: totals for an order
  - `+ Order#tax`: adds VAT at 20%
  - `~ Order#total`: includes the tax
```

## Merging PRs

When I say "merge the PRs", "merge them" or similar, invoke the `pr-merge` skill. Never merge by hand with `gh`.

## ExamTrack branch workflow

Applies only when the session's repo matches both checks below. Otherwise ignore
this section.

- **Worktree layout:** `git rev-parse --git-common-dir` ends in `/.bare`.
- **Support branches:** `git branch -r --list origin/support origin/support-staging`
  prints at least one branch.

When both match, invoke the `fixing-live-and-staging` skill before creating a
branch or worktree, opening or retargeting a PR, promoting, releasing, or
handling a backport or sync PR. If the skill is not installed on this machine,
say so and carry on.