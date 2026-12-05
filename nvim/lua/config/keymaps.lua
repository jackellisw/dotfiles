-- fulcrum's keymaps,
-- layered on top of LazyVim. Loaded on VeryLazy, after LazyVim's defaults.

-- LazyVim uses these leader prefixes as menus (<leader>sg, <leader>ff, <leader>xx, ...).
-- fulcrum binds the bare key, so clear LazyVim's mappings under them; otherwise
-- every press would wait `timeoutlen` before firing.
local leader = vim.g.mapleader or " "
local clear_prefixes = { "s", "f", "x", "u", "d", "t", "p", "y", "j", "k", "z", "v", "a" }
-- fulcrum's own plugin keys (lua/plugins/fulcrum.lua) live under those prefixes too: keep them.
local keep = {}
for _, k in ipairs({ "pf", "pws", "pWs", "ps", "vh", "a", "A", "u", "tt", "zz", "zZ" }) do
  keep[leader .. k] = true
end
for _, mode in ipairs({ "n", "v", "x" }) do
  for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
    local lhs = map.lhs:gsub("<Space>", " ")
    for _, p in ipairs(clear_prefixes) do
      if keep[lhs] then
        break
      end
      if lhs:sub(1, #leader + 1) == leader .. p then
        pcall(vim.keymap.del, mode, map.lhs)
        break
      end
    end
  end
end

local map = vim.keymap.set

map("n", "<leader>pv", vim.cmd.Ex)
map("n", "<leader>gs", vim.cmd.Git) -- fugitive (overrides LazyVim's git status picker)

map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

map("n", "J", "mzJ`z")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
map("n", "=ap", "ma=ap'a")
map("n", "<leader>zig", "<cmd>LspRestart<cr>")

-- greatest remap ever
map("x", "<leader>p", [["_dP]])

-- next greatest remap ever : asbjornHaland
map({ "n", "v" }, "<leader>y", [["+y]])
map("n", "<leader>Y", [["+Y]])

map({ "n", "v" }, "<leader>d", '"_d')

-- This is going to get me cancelled
map("i", "<C-c>", "<Esc>")

map("n", "Q", "<nop>")
map("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
map("n", "<M-h>", "<cmd>silent !tmux-sessionizer -s 0 --vsplit<CR>")
map("n", "<M-H>", "<cmd>silent !tmux neww tmux-sessionizer -s 0<CR>")

-- quickfix / location list
map("n", "<C-k>", "<cmd>cnext<CR>zz")
map("n", "<C-j>", "<cmd>cprev<CR>zz")
map("n", "<leader>k", "<cmd>lnext<CR>zz")
map("n", "<leader>j", "<cmd>lprev<CR>zz")

map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])
map("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

-- Go error handling snippets
map("n", "<leader>ee", "oif err != nil {<CR>}<Esc>Oreturn err<Esc>")
map("n", "<leader>ea", 'oassert.NoError(err, "")<Esc>F";a')
map("n", "<leader>ef", 'oif err != nil {<CR>}<Esc>Olog.Fatalf("error: %s\\n", err.Error())<Esc>jj')
map("n", "<leader>el", 'oif err != nil {<CR>}<Esc>O.logger.Error("error", "error", err)<Esc>F.;i')

map("n", "<leader>ca", function()
  require("cellular-automaton").start_animation("make_it_rain")
end)

map("n", "<leader><leader>", function()
  vim.cmd("so")
end)

-- conform format (his conform.lua)
map("n", "<leader>f", function()
  require("conform").format({ bufnr = 0 })
end)
