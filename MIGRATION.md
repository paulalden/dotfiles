# Migration guide

For a Claude Code session moving a Mac onto my dotfiles and Claude setup. Work
from top to bottom, and tell me the result of each check.

## The four repos

All are public, and go in `~/Personal/repos/`.

| Repo | What it holds | Who fetches it |
| --- | --- | --- |
| [dotfiles](https://github.com/paulalden/dotfiles) | Kitty, tmux, Neovim, ZSH, git, Homebrew packages | You |
| [cc-setup](https://github.com/paulalden/cc-setup) | Claude Code's rules, settings, hooks and status line | dotfiles' `./install` |
| [cc-readable-transcript](https://github.com/paulalden/cc-readable-transcript) | Mod: readable replies | cc-setup's `install` |
| [cc-code-map](https://github.com/paulalden/cc-code-map) | Mod: what Claude changed | cc-setup's `install` |

Claude's setup used to be in dotfiles' `claude/` folder. It moved to cc-setup on
26 December 2026.

## Rules for the session

- **Secrets:** never print `~/secrets.sh`, `~/.ssh/`, `~/.claude.json` or any
  login. Ask me to copy them.
- **My jobs:** anything that needs a password, a login or `sudo`. Give me the
  command to run in my own terminal.
- **Ask first:** before deleting a file, dropping a stash, committing or pushing.
- **Existing files:** move them aside. Don't overwrite them.

## 1. Find out which Mac this is

```bash
uname -m
ls -d ~/Personal/repos/*/
readlink ~/.claude/settings.json ~/.zshenv ~/.config/kitty
```

| What you see | Go to |
| --- | --- |
| No dotfiles folder | 2A, a new Mac |
| `settings.json` links into `dotfiles/claude/` | 2B, the old layout |
| `settings.json` links into `cc-setup/claude/` | 2C, already moved |
| Dotfiles, and `settings.json` is a file | Run `git -C ~/Personal/repos/dotfiles log --oneline -3` and ask me |

`uname -m` must say `arm64`: the dotfiles expect Apple Silicon.

**Claude's setup only, without the dotfiles?** Follow
[cc-setup's README](https://github.com/paulalden/cc-setup#install) instead.

## 2A. A new Mac

1. **I install the basics,** in my own terminal: `xcode-select --install`, then
   [Homebrew](https://brew.sh).
2. **Install Claude Code,** if it isn't here yet. The Brewfile has it too:

   ```bash
   brew install --cask claude-code
   ```

3. **Look for files in the way.** `./install` stops at a real file where a link
   belongs:

   ```bash
   ls -ld ~/.zshenv ~/.gitconfig ~/.gitignore_global ~/.editorconfig ~/.irbrc \
     ~/.fzfrc ~/.asdfrc ~/.default-gems ~/.Brewfile ~/.bundle/config \
     ~/.config/{bat,htop,kitty,lazygit,nvim,ranger,tmux,zsh} 2>/dev/null
   ```

   Show me any that aren't links, then move them to a dated backup folder.

4. **Clone and install:**

   ```bash
   git clone https://github.com/paulalden/dotfiles.git ~/Personal/repos/dotfiles
   cd ~/Personal/repos/dotfiles
   ./install
   ```

   - **Best run by me,** in my own terminal: some packages ask for a password.
   - **Window management:** it asks about yabai and the rest. From Claude it
     can't ask, so it skips them.
   - **It also changes macOS settings,** such as key repeat, the Dock and Finder,
     and restarts the Dock and Finder.

5. Go to step 3.

## 2B. The old layout

Close other Claude sessions first. Between the pull and the install,
`~/.claude/` has links to files that have gone.

1. **Look for work that isn't pushed:**

   ```bash
   cd ~/Personal/repos/dotfiles
   git status --short
   git log --oneline @{u}..
   git diff -- claude/
   ```

2. **Keep local changes.** Claude Code writes to `settings.json` through its link,
   so it has often changed, and git then refuses to pull. Show me the diff, then:

   ```bash
   git stash push -m "before cc-setup"
   ```

3. **Pull, then install Claude's setup straight away:**

   ```bash
   git pull
   test -d ../cc-setup || git clone https://github.com/paulalden/cc-setup.git ../cc-setup
   ../cc-setup/install
   ```

4. **Pull the mods,** as `install` doesn't update ones already here:

   ```bash
   git -C ../cc-readable-transcript pull
   git -C ../cc-code-map pull
   ```

5. **Bring back what was stashed.** Don't pop the stash: `claude/` has gone, so it
   would conflict.
   - **See it:** `git stash show -p`
   - **Changes in `claude/`:** make the ones I want by hand, in the same file in
     `cc-setup/claude/`.
   - **Anything else:** `git checkout stash@{0} -- <file>`. This replaces the
     pulled version, so check it's what I want.
6. **Run `./install` in dotfiles** for new links and packages. The notes in 2A
   apply here too.
7. Go to step 3.

## 2C. Already moved

Check `git status --short` in each repo first. Then:

```bash
cd ~/Personal/repos
git -C dotfiles pull
git -C cc-setup pull
git -C cc-readable-transcript pull
git -C cc-code-map pull
cc-setup/install
```

Go to step 4.

## 3. What git doesn't carry

**From the old Mac, copied by me** (AirDrop or a password manager, never a repo):

- **`~/secrets.sh`:** API keys. Afterwards, run `chmod 600 ~/secrets.sh`.
- **`~/.ssh/`:** the shell loads `~/.ssh/id_rsa` if it's there.
- **Optional history:** `~/.config/zsh/.zsh_history`.
- **Optional Claude notes:** `~/.claude/decisions/`, and the memory folders in
  `~/.claude/projects/*/memory/`. A project folder is named after the project's
  path, so it only matches at the same path.

**Set up again, not copied:**

- **Claude Code:** start `claude` and sign in. Don't copy `~/.claude.json`.
- **GitHub:** `gh auth login`. The git config uses it for GitHub over https.
- **Claude's plugins:** `settings.json` lists them. If any are missing, see
  `/plugin`.
- **Ruby:** `asdf plugin add ruby`, then `asdf install` in the dotfiles folder.

**For ExamTrack work only,** with access to their GitHub:

```bash
# The skills: diagnose, examtrack-code-style, grill-me, iterate, pr-merge, rate-project
git clone git@github.com:ExamTrack/claude-shared.git ~/Personal/repos/claude-shared/main
~/Personal/repos/cc-setup/install

# wt, the worktree manager
git clone git@github.com:ExamTrack/wt.git ~/Personal/repos/wt/main
mkdir -p ~/.local/bin
ln -s ~/Personal/repos/wt/main/bin/wt ~/.local/bin/wt
```

Never commit those skills to cc-setup: it's public, and they're private.

## 4. Check it

```bash
# Prints nothing if every Claude link works
find ~/.claude -maxdepth 2 -type l ! -name latest ! -exec test -e {} \; -print

# Each should point into dotfiles or cc-setup
readlink ~/.zshenv ~/.config/kitty ~/.config/tmux ~/.config/nvim ~/.claude/CLAUDE.md

# Valid settings, and every mod folder exists
jq -r '.env.CLAUDE_CODE_PLUGIN_DIRS' ~/.claude/settings.json | tr ':' '\n' |
  sed "s|^~|$HOME|" | while read -r dir; do ls -d "$dir"; done

# Both end with "0 failed"
bash ~/Personal/repos/cc-setup/tests/install.test.sh | tail -1
bash ~/Personal/repos/cc-setup/tests/claude.test.sh | tail -1
```

**`settings.json` can be a link or a copy.** It's a link only with my username,
my Kitty colours and cc-setup in `~/Personal/repos`. Otherwise it's a copy, so
make changes in `cc-setup/claude/settings.json` and run `install` again.

**Then I check, after restarting Kitty, tmux and Claude Code:**

- **Claude Code:** replies have frames, and `/timestamps` shows a timeline.
- **tmux:** `Ctrl+Space`, `a`, `m` opens the code map.
- **Neovim:** it installs its plugins the first time it opens.

## If something goes wrong

- **"dotbot failed":** a real file is where a link belongs. Move it, then run
  `./install` again.
- **One package fails:** the rest still install. Fix it, then run
  `brew bundle --file=homebrew/Brewfile`.
- **Strange colours in Claude Code:** see
  [cc-setup's notes](https://github.com/paulalden/cc-setup#without-my-dotfiles).
- **Old Claude files:** cc-setup moves what it replaces to `~/.claude/backups/`.
- **Undo:** dotfiles' `./uninstall` removes the links and asks before the rest.
  cc-setup's README covers Claude's part.
