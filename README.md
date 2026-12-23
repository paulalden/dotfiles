# dotfiles

My macOS development setup: Kitty, tmux, Neovim, ZSH, yabai and Claude Code,
in Nord colours.

## Install

```bash
# 1. Clone the repo
git clone https://github.com/YOUR_USER/dotfiles.git ~/Personal/repos/dotfiles
cd ~/Personal/repos/dotfiles

# 2. Install: Homebrew, links, packages, tmux plugins and macOS defaults
./install

# 3. Clone the two Claude Code mods, which settings.json and the tmux keys
#    point at
git clone https://github.com/paulalden/cc-readable-transcript ~/Personal/repos/cc-readable-transcript
git clone https://github.com/paulalden/cc-code-map ~/Personal/repos/cc-code-map
```

- **Window management is optional:** `./install` asks before setting up
  yabai, skhd, sketchybar and borders, which need SIP partly disabled.
- **Afterwards:** open a new terminal. Neovim installs its plugins on first
  launch.
- **Needs:** Apple Silicon macOS and Xcode Command Line Tools.
- **Optional:** an SSH key at `~/.ssh/id_rsa`, and private variables in
  `~/secrets.sh`.

## Screenshots

![Desktop](https://github.com/user-attachments/assets/998e7a07-f164-481c-9533-9565f5396203)
![Neovim](https://github.com/user-attachments/assets/a7d33132-b177-4d1d-aeff-708ebf29c481)
![Tmux](https://github.com/user-attachments/assets/f547c5f2-7582-4d98-8db1-11e7ac666b34)
![Lazygit](https://github.com/user-attachments/assets/cc4fbde6-da74-4a3a-b668-edab709f1abb)
![Tmux Sessions](https://github.com/user-attachments/assets/97508672-318c-43bc-8088-a1cf721093ad)
![Tmux Search](https://github.com/user-attachments/assets/8adc86ee-50fb-41fe-b7cd-74aa724aae50)

## tmux keys

The prefix is `Ctrl+Space`.

**Popups**

| Key          | Opens                 |
| ------------ | --------------------- |
| `prefix + f` | Ranger                |
| `prefix + d` | LazySQL               |
| `prefix + h` | Htop                  |
| `prefix + i` | IRB                   |
| `prefix + v` | Cloudflare speed test |

**Find** (`prefix + t`, then a key)

| Key            | Does                                                |
| -------------- | --------------------------------------------------- |
| `prefix + t f` | find and edit a file (Ctrl-S opens it in the pane)  |
| `prefix + t g` | live ripgrep search (Ctrl-S opens it in the pane)   |
| `prefix + t p` | switch to any pane                                  |
| `prefix + t e` | open a project as a tmux session                    |
| `prefix + t t` | toggle the status bar                               |

**Git** (`prefix + g`, then a key)

| Key            | Does                                   |
| -------------- | -------------------------------------- |
| `prefix + g g` | Lazygit                                |
| `prefix + g b` | switch branch                          |
| `prefix + g l` | browse the log (Ctrl-O checks out)     |
| `prefix + g s` | browse stashes (Ctrl-D drops)          |

**System**

| Key          | Does                            |
| ------------ | ------------------------------- |
| `prefix + K` | find and kill a process         |
| `prefix + N` | kill whatever holds a port      |

**Claude** (`prefix + a`, then a key)

| Key            | Does                                              |
| -------------- | ------------------------------------------------- |
| `prefix + a a` | switch between Claude sessions                    |
| `prefix + a s` | toggle the Claude sessions sidebar                |
| `prefix + a A` | jump to the oldest session waiting on you         |
| `prefix + a d` | dismiss Claude notifications                      |
| `prefix + a m` | code map: what Claude changed, with each diff     |
| `prefix + a r` | read Claude's replies in a popup                  |
| `prefix + a k` | jump between replies in copy mode                 |
| `prefix + a v` | review Claude's changes in tuicr                  |

- **In the replies popup:** `Tab` / `Shift-Tab` older and newer, `Space` /
  `b` page, `s` read aloud, `q` close.
- **After `prefix + a k`:** `Tab` / `Shift-Tab` move between replies, `s`
  reads one aloud, `q` leaves.
- **In tuicr:** `c` comments, `y` exports, `:q` pastes the review into
  Claude's prompt.
- **Where these live:** in the two mod repos' `bin/` folders, cloned in
  step 3.

## Shell

| Command / key | Does                                   |
| ------------- | -------------------------------------- |
| `fe [query]`  | find and edit a file                   |
| `fo [query]`  | find a file; Ctrl-O opens it           |
| `fcd`         | cd into a folder                       |
| `Ctrl+R`      | search history (Ctrl-Y copies)         |
| `Ctrl+T`      | find files with a preview              |

- **Config:** `.zshrc` loads `zsh/config/*.sh`.
- **Plugins:** cloned into `zsh/plugins/` on first start. Update one with
  `git -C zsh/plugins/<name> pull`.
- **Prompt:** `zsh/user/prompt.sh`.
- **Secrets:** `~/secrets.sh`, outside the repo.

## Neovim

Ruby-focused, with the built-in LSP, Treesitter and Snacks.

**Debugging** (`nvim-dap` with `rdbg`, from the `debug` gem)

| Key          | Does                          |
| ------------ | ----------------------------- |
| `<leader>db` | toggle a breakpoint           |
| `<leader>dc` | start or continue             |
| `<leader>di` | step into                     |
| `<leader>do` | step over                     |
| `<leader>dO` | step out                      |
| `<leader>du` | toggle the multi-panel UI     |
| `<leader>dv` | toggle the single-window view |
| `<leader>dw` | add a watch                   |

- **Files and specs:** `<leader>dc`, then "Run current file" or "RSpec -
  current file".
- **A Rails server:** start it with
  `bundle exec rdbg --open --port 12345 --nonstop -c -- bin/rails server`,
  then `<leader>dc` and "Attach to Rails server".

**Tests** (Neotest)

| Key          | Runs                 |
| ------------ | -------------------- |
| `<leader>tn` | the nearest test     |
| `<leader>tf` | the file             |
| `<leader>ts` | the suite            |
| `<leader>to` | shows the output     |
| `<leader>tS` | toggles the summary  |

**Rails:** `vim-rails` adds `:Emodel`, `:Econtroller`, `:Eview`,
`:Emigration`, `:A` for the test and `:R` for the related file.

**Reviewing Claude's edits** (`claude-inline-review.nvim`)

| Key           | Does                       |
| ------------- | -------------------------- |
| `<leader>vv`  | start or resume            |
| `]h` / `[h`   | next / previous hunk       |
| `<leader>va`  | accept the hunk            |
| `<leader>vx`  | reject the hunk            |
| `<leader>vA`  | accept the file            |
| `<leader>vX`  | reject the file            |
| `<leader>vn`  | next file                  |
| `<leader>vl`  | list the files             |
| `<leader>vq`  | quit                       |

Set `/config diffTool=terminal` in Claude Code so edits don't also open a
diff.

## Window management

yabai needs [SIP partly disabled](https://github.com/koekeishiya/yabai/wiki/Disabling-System-Integrity-Protection)
and its [scripting addition](https://github.com/koekeishiya/yabai/wiki/Installing-yabai-(latest-release)).
Redo the [update steps](https://github.com/koekeishiya/yabai/wiki/Installing-yabai-(latest-release)#updating-to-the-latest-release)
after each upgrade.

**skhd keys**

| Key                            | Does                              |
| ------------------------------ | --------------------------------- |
| `ctrl + 1-9`                   | focus space N                     |
| `alt + 0`                      | focus the last space              |
| `alt + h/j/k/l`                | focus a window                    |
| `shift + alt + h/j/k/l`        | swap windows                      |
| `shift + alt + ctrl + h/j/k/l` | move a window                     |
| `shift + alt + 1-9`            | send a window to space N          |
| `shift + alt + n/p`            | send a window to the next display |
| `alt + ctrl + h/j/k/l`         | resize                            |
| `alt + r`                      | rotate the layout                 |
| `alt + f`                      | zoom                              |
| `alt + e`                      | toggle the split direction        |
| `alt + t`                      | float and centre                  |
| `alt + g`                      | toggle gaps                       |
| `alt + b`                      | toggle borders                    |
| `shift + alt + 0`              | balance sizes                     |

**Sketchybar** shows spaces, the front app, the time, battery, wifi, volume,
CPU, memory, outdated Homebrew packages and a camera-in-use light.
`sketchybar/scripts/theme_switcher.sh toggle` switches the theme across
Sketchybar, Kitty, tmux and Neovim.

## Claude Code

`claude/settings.json`, `claude/CLAUDE.md` and the status line are linked
into `~/.claude/`. This repo is public, so keep work details out of them:
private instructions go in `~/.claude/rules/`, and private settings in a file
outside the repo, loaded with `claude --settings <file>`.

**Plugins:** cc-readable-transcript and cc-code-map, cloned in step 3, plus
context-mode, i-have-adhd, understand-anything, nvim-inline-review,
claude-code-setup, the LSP plugins and the local `timestamps` plugin in
`claude/plugins/`.

**Plans:** the rules are in `claude/CLAUDE.md`. Two cc-code-map hooks back
them up:

- **`plan-length-guard.sh`:** sends back a plan over 40 lines above its
  `## Appendix`.
- **`plan-decision-note.sh`:** after you approve a plan, asks for a "why"
  note in `~/.claude/decisions/`.
- **`Ctrl+G`** at the approval prompt opens the plan in Neovim.

**Commit per turn:** commits Claude's changes each turn, with your prompt as
the message. Off unless a repo opts in:

```bash
git config claude.commitPerTurn true
```

**In this repo:**

- **A check hook** runs CI's checks on each file Claude edits:
  `scripts/claude-check-edit.sh`.
- **`/add-link <target> <source>`** adds a symlink to `install.conf.yaml`
  and `uninstall`, then runs yamllint.

### Session status in tmux

Each tmux window shows what its Claude session is doing.

| Dot | In lists   | Means                          |
| --- | ---------- | ------------------------------ |
| 🔴  | `●` red    | waiting on you                 |
| 🟡  | `●` yellow | working                        |
| 🔵  | `●` blue   | done, waiting for your message |
| -   | `z` grey   | silenced until it changes      |

- **Switcher (`prefix + a a`):** `Enter` goes there, `ctrl-s` silences,
  `ctrl-x` clears the mark.
- **Sidebar (`prefix + a s`):** `Enter` or `1`-`9` jumps, `o` peeks, `s`
  silences, `/` opens the switcher, `?` shows help.
- **Jump (`prefix + a A`):** to the oldest session waiting on you.
- **Banner:** bottom right while a session waits. After 60s off screen, a
  macOS notification.
- **Scripts:** `tmux/scripts/claude-*.sh`, called by hooks in
  `claude/settings.json`. Restart Claude sessions after changing them.
