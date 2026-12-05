-- Highlight and search TODO/FIX/HACK/WARN/PERF/NOTE/TEST comments.
-- LazyVim already ships this plugin; this spec merges with its defaults,
-- so put any customisations in `opts` below.
-- https://github.com/folke/todo-comments.nvim
return {
  "folke/todo-comments.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  event = "LazyFile",
  opts = {},
}
