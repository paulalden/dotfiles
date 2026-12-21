-- claude-inline-review: step through Claude Code's edits hunk by hunk in the
-- real buffers, and accept or reject each. Its Claude Code mod
-- (nvim-inline-review) records each file before Claude's first edit.
-- Pinned to the commit that was read before installing. Keys under
-- <leader>v (re[v]iew), as kulala holds <leader>r.
return {
  "rohitsrao/claude-inline-review.nvim",
  commit = "0b76382",
  -- At startup, not on a key: it watches for Claude's edits from the start.
  lazy = false,
  opts = {
    keymaps = {
      start = "<leader>vv",
      next_hunk = "]h",
      prev_hunk = "[h",
      next_file = "<leader>vn",
      accept = "<leader>va",
      reject = "<leader>vx",
      accept_file = "<leader>vA",
      reject_file = "<leader>vX",
      list = "<leader>vl",
      quit = "<leader>vq",
    },
  },
  keys = {
    { "<leader>v", "", desc = "+Re[v]iew Claude's edits" },
  },
}
