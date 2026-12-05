-- Plugins + plugin keymaps from fulcrum's config
return {
  -- Telescope (telescope.lua)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<leader>pf", function() require("telescope.builtin").find_files() end },
      { "<C-p>", function() require("telescope.builtin").git_files() end },
      {
        "<leader>pws",
        function()
          local word = vim.fn.expand("<cword>")
          require("telescope.builtin").grep_string({ search = word })
        end,
      },
      {
        "<leader>pWs",
        function()
          local word = vim.fn.expand("<cWORD>")
          require("telescope.builtin").grep_string({ search = word })
        end,
      },
      {
        "<leader>ps",
        function()
          require("telescope.builtin").grep_string({ search = vim.fn.input("Grep > ") })
        end,
      },
      { "<leader>vh", function() require("telescope.builtin").help_tags() end },
    },
    opts = {},
  },

  -- Harpoon 2 (local.lua)
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>A", function() require("harpoon"):list():prepend() end },
      { "<leader>a", function() require("harpoon"):list():add() end },
      {
        "<C-e>",
        function()
          local harpoon = require("harpoon")
          harpoon.ui:toggle_quick_menu(harpoon:list())
        end,
      },
      { "<M-1>", function() require("harpoon"):list():select(1) end },
      { "<M-2>", function() require("harpoon"):list():select(2) end },
      { "<M-3>", function() require("harpoon"):list():select(3) end },
      { "<M-4>", function() require("harpoon"):list():select(4) end },
    },
    config = function()
      require("harpoon"):setup()
    end,
  },

  -- Undotree (undotree.lua)
  {
    "mbbill/undotree",
    keys = { { "<leader>u", vim.cmd.UndotreeToggle } },
  },

  -- Fugitive (fugitive.lua)
  {
    "tpope/vim-fugitive",
    lazy = false,
    config = function()
      local group = vim.api.nvim_create_augroup("Fulcrum_Fugitive", {})
      vim.api.nvim_create_autocmd("BufWinEnter", {
        group = group,
        pattern = "*",
        callback = function()
          if vim.bo.ft ~= "fugitive" then
            return
          end
          local opts = { buffer = vim.api.nvim_get_current_buf(), remap = false }
          vim.keymap.set("n", "<leader>p", function() vim.cmd.Git("push") end, opts)
          -- rebase always
          vim.keymap.set("n", "<leader>P", function() vim.cmd.Git({ "pull", "--rebase" }) end, opts)
          -- NOTE: lets you easily set the branch to push to
          vim.keymap.set("n", "<leader>t", ":Git push -u origin ", opts)
        end,
      })

      vim.keymap.set("n", "gu", "<cmd>diffget //2<CR>")
      vim.keymap.set("n", "gh", "<cmd>diffget //3<CR>")
    end,
  },

  -- Trouble (trouble.lua) - already part of LazyVim, just add his keys
  {
    "folke/trouble.nvim",
    keys = {
      { "<leader>tt", function() require("trouble").toggle("diagnostics") end },
      { "[t", function() require("trouble").next({ skip_groups = true, jump = true }) end },
      { "]t", function() require("trouble").previous({ skip_groups = true, jump = true }) end },
    },
  },

  -- Zen mode (zenmode.lua)
  {
    "folke/zen-mode.nvim",
    keys = {
      {
        "<leader>zz",
        function()
          require("zen-mode").setup({ window = { width = 90, options = {} } })
          require("zen-mode").toggle()
          vim.wo.wrap = false
          vim.wo.number = true
          vim.wo.rnu = true
        end,
      },
      {
        "<leader>zZ",
        function()
          require("zen-mode").setup({ window = { width = 80, options = {} } })
          require("zen-mode").toggle()
          vim.wo.wrap = false
          vim.wo.number = false
          vim.wo.rnu = false
          vim.opt.colorcolumn = "0"
        end,
      },
    },
  },

  -- <leader>ca make_it_rain
  { "eandrju/cellular-automaton.nvim", cmd = "CellularAutomaton" },

  -- Completion: his cmp maps (<C-p>/<C-n> select, <C-y> confirm, <C-Space> complete).
  -- blink's "default" preset is exactly that (and Enter no longer accepts).
  {
    "saghen/blink.cmp",
    opts = {
      keymap = { preset = "default" },
    },
  },

  -- Keep netrw for <leader>pv / :Ex instead of the snacks explorer hijacking it
  {
    "folke/snacks.nvim",
    opts = { explorer = { replace_netrw = false } },
  },
}
