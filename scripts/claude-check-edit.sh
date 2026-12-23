#!/usr/bin/env bash

# PostToolUse hook on Edit and Write, for this repo only (.claude/settings.json):
# runs CI's checks on the file Claude just changed, so a failure shows up
# while Claude is working, not after a push. On a failure it exits 2, which
# hands the output back to Claude to fix.
#
# - Shell outside zsh/, install and uninstall: bash -n and ShellCheck errors.
# - zsh/ config: zsh -n.
# - neovim/lua/: stylua --check.
# - install*.yaml: yamllint.
#
# The palette check takes seconds, so it stays in CI.

set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 0

file=$(jq -r '.tool_input.file_path // empty')
[ -n "$file" ] || exit 0
rel=${file#"$PWD"/}
[ "$rel" != "$file" ] && [ -f "$rel" ] || exit 0

case "$rel" in
  zsh/plugins/*) exit 0 ;;
  zsh/*.sh | zsh/.zshrc | zsh/.zshenv) out=$(zsh -n "$rel" 2>&1) ;;
  *.sh | install | uninstall) out=$(bash -n "$rel" 2>&1 && shellcheck --severity=error "$rel" 2>&1) ;;
  neovim/lua/*.lua) out=$(stylua --check "$rel" 2>&1) ;;
  install*.yaml) out=$(yamllint --strict "$rel" 2>&1) ;;
  *) exit 0 ;;
esac || {
  printf 'CI would fail on %s:\n%s\n' "$rel" "$out" >&2
  exit 2
}
