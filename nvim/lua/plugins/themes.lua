-- Theme switcher. Logic lives in lua/config/theme_switcher.lua,
-- your extra themes go in lua/config/themes.lua.
local switcher = require("config.theme_switcher")

vim.api.nvim_create_user_command("Theme", function(o)
  if o.args == "" then switcher.pick() else switcher.set(o.args) end
end, { nargs = "?", complete = switcher.complete, desc = "Switch theme" })

return vim.list_extend(switcher.specs(), {
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = switcher.load },
  },
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>th", function() switcher.pick() end, desc = "Theme switcher" },
    },
  },
})
