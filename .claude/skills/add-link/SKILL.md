---
name: add-link
description: Add a dotbot symlink to this repo, with its uninstall entry and the yamllint check. Use as /add-link <target> <source>, such as /add-link ~/.config/foo foo.
disable-model-invocation: true
---

# Add a symlink

Arguments: `$ARGUMENTS`, the link in your home folder, then the file or
folder in this repo it points at. Ask for whichever is missing.

1. **Check the source exists** in the repo. If not, stop and say so.
2. **Pick the file:** `install.wm.yaml` for yabai, skhd, sketchybar or
   borders; `install.conf.yaml` for anything else.
3. **Add the link** under `- link:`, as `    <target>: <source>`, with
   exactly 4 spaces of indent, or dotbot fails.
4. **Add the target to `uninstall`**, in its `SYMLINKS=(` list, in the
   same place in the order.
5. **Run `yamllint` on the YAML file** you changed. Fix anything it finds.
6. **Make the link** with `ln -s "$PWD/<source>" <target>`. If something
   is already at the target, stop and ask: don't move or delete it. Don't
   run `./install`, which also installs packages.
7. **Report** the line added to each file, and the yamllint result.
