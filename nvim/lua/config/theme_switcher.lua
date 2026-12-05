-- Theme switcher: every Omarchy theme, your own additions from
-- lua/config/themes.lua, and an "Omarchy (follow system)" mode that tracks
-- `omarchy theme set` live. The choice is saved across restarts.
local M = {}

local OMARCHY = (vim.env.OMARCHY_PATH or "/usr/share/omarchy") .. "/themes"
local USER_OMARCHY = vim.fn.expand("~/.config/omarchy/themes")
local CURRENT = vim.fn.expand("~/.local/state/omarchy/current")
local SAVE = vim.fn.stdpath("state") .. "/theme-switcher"
local FOLLOW = "omarchy"

local AETHER = { "omacom/aether.nvim", branch = "v3", name = "aether", lazy = true }

local function title(s)
  return (s:gsub("-", " "):gsub("(%w)(%w*)", function(a, b) return a:upper() .. b end))
end

local function readable(p) return vim.uv.fs_stat(p) ~= nil end

local function parse_colors(path)
  local c = {}
  for line in io.lines(path) do
    local k, v = line:match('^%s*([%w_]+)%s*=%s*"([^"]*)"')
    if k then c[k] = v end
  end
  return c
end

-- Same palette mapping as Omarchy's default/themed/neovim.lua.tpl.
local function aether_colors(c)
  local fg, bg = c.foreground, c.background
  return {
    bg = bg, dark_bg = c.dark_background or bg, darker_bg = c.darker_background or bg,
    lighter_bg = c.lighter_background or bg,
    fg = fg, dark_fg = c.dark_foreground or fg, light_fg = c.light_foreground or fg,
    bright_fg = c.bright_foreground or fg, muted = c.muted or c.dark_foreground or fg,
    red = c.red, yellow = c.yellow, orange = c.orange or c.yellow, green = c.green,
    cyan = c.cyan, blue = c.blue, magenta = c.magenta, brown = c.brown or c.orange or c.yellow,
    bright_red = c.bright_red or c.red, bright_yellow = c.bright_yellow or c.yellow,
    bright_green = c.bright_green or c.green, bright_cyan = c.bright_cyan or c.cyan,
    bright_blue = c.bright_blue or c.blue, bright_magenta = c.bright_magenta or c.magenta,
    accent = c.accent or c.blue, cursor = c.bright_foreground or fg, foreground = fg, background = bg,
    selection = c.selection, selection_foreground = c.selection_foreground or fg,
    selection_background = c.selection_background or c.selection,
  }
end

local function mode_of(colors_path)
  if not readable(colors_path) then return nil end
  return parse_colors(colors_path).mode
end

local function aether_theme(id, name, colors_path)
  return {
    id = id, name = name, colorscheme = "aether", plugin = AETHER, background = mode_of(colors_path),
    setup = function()
      local ok, aether = pcall(require, "aether")
      if ok then aether.setup({ colors = aether_colors(parse_colors(colors_path)) }) end
    end,
  }
end

-- Packaged themes ship a neovim.lua (a lazy spec). Those are trusted package
-- files, so we read the plugin + colorscheme straight out of them.
local function from_neovim_lua(id, path)
  local ok, spec = pcall(dofile, path)
  if not ok or type(spec) ~= "table" then return nil end
  local plugins, colorscheme = {}, nil
  for _, s in ipairs(spec) do
    if s[1] == "LazyVim/LazyVim" then
      colorscheme = s.opts and s.opts.colorscheme
    else
      local p = vim.tbl_extend("force", s, { lazy = true })
      -- Use one aether.nvim for everything (hackerman pulls a fork of it).
      if p.dependencies then
        p.dependencies = vim.tbl_map(function(d)
          return (type(d) == "string" and d:match("aether")) and "aether" or d
        end, p.dependencies)
      end
      table.insert(plugins, p)
    end
  end
  if not colorscheme then return nil end
  if colorscheme == "aether" then return aether_theme(id, title(id), vim.fs.dirname(path) .. "/colors.toml") end
  return {
    id = id, name = title(id), colorscheme = colorscheme, plugins = plugins,
    background = mode_of(vim.fs.dirname(path) .. "/colors.toml"),
  }
end

local cache
function M.themes()
  if cache then return cache end
  local list, seen = {}, {}
  local function add(t)
    if t and not seen[t.id] then seen[t.id] = true; table.insert(list, t) end
  end

  -- User Omarchy themes first so they override stock ones of the same name.
  -- Their .lua is never run (Omarchy doesn't either); colours come from colors.toml.
  for _, dir in ipairs({ USER_OMARCHY, OMARCHY }) do
    for name, kind in vim.fs.dir(dir) do
      if kind == "directory" or kind == "link" then
        local base = dir .. "/" .. name
        if dir == OMARCHY and readable(base .. "/neovim.lua") then
          add(from_neovim_lua(name, base .. "/neovim.lua"))
        elseif readable(base .. "/colors.toml") then
          add(aether_theme(name, title(name), base .. "/colors.toml"))
        end
      end
    end
  end
  table.sort(list, function(a, b) return a.name < b.name end)

  local ok, extra = pcall(require, "config.themes")
  for _, t in ipairs(ok and extra or {}) do
    add(vim.tbl_extend("keep", { id = "extra:" .. t.name, plugins = t.plugin and { t.plugin } or {} }, t))
  end
  cache = list
  return list
end

-- lazy.nvim specs for every theme plugin (all lazy; loaded on first use).
function M.specs()
  local specs, seen = { AETHER }, { aether = true }
  for _, t in ipairs(M.themes()) do
    for _, p in ipairs(t.plugins or {}) do
      local key = p.name or p[1]
      if not seen[key] then seen[key] = true; table.insert(specs, vim.tbl_extend("force", p, { lazy = true })) end
    end
  end
  return specs
end

local function find(id)
  for _, t in ipairs(M.themes()) do
    if t.id == id or t.name:lower() == tostring(id):lower() then return t end
  end
end

local function omarchy_current()
  local f = io.open(CURRENT .. "/theme.name")
  if not f then return nil end
  local name = vim.trim(f:read("*a")); f:close()
  return find(name) or aether_theme(name, title(name), CURRENT .. "/theme/colors.toml")
end

local function apply(t)
  if not t then return false end
  vim.o.background = t.background == "light" and "light" or "dark"
  if t.setup then pcall(t.setup) end
  local ok, err = pcall(vim.cmd.colorscheme, t.colorscheme)
  if not ok then vim.notify("Theme " .. t.name .. ": " .. err, vim.log.levels.ERROR) end
  return ok
end

function M.saved()
  local f = io.open(SAVE)
  if not f then return FOLLOW end
  local v = vim.trim(f:read("*a")); f:close()
  return v ~= "" and v or FOLLOW
end

local function save(id)
  local f = io.open(SAVE, "w")
  if f then f:write(id); f:close() end
end

local watcher
local function watch_omarchy(enable)
  if watcher then watcher:stop(); watcher = nil end
  if not enable then return end
  watcher = vim.uv.new_fs_event()
  local timer = vim.uv.new_timer()
  watcher:start(CURRENT, {}, function()
    -- debounce: theme-set rewrites several files
    timer:start(300, 0, vim.schedule_wrap(function()
      if M.saved() == FOLLOW then apply(omarchy_current()) end
    end))
  end)
end

function M.set(id, opts)
  opts = opts or {}
  local follow = id == FOLLOW
  local ok = apply(follow and omarchy_current() or find(id))
  if ok and not opts.preview then
    save(id)
    watch_omarchy(follow)
  end
  return ok
end

-- Called by LazyVim as its `colorscheme` at startup.
function M.load()
  if not M.set(M.saved()) then M.set(FOLLOW) end
end

function M.pick()
  local before = M.saved()
  local items = { { text = "Omarchy (follow system theme)", id = FOLLOW } }
  for _, t in ipairs(M.themes()) do
    table.insert(items, { text = t.name .. "  [" .. t.colorscheme .. "]", id = t.id })
  end
  local confirmed = false
  Snacks.picker({
    title = "Theme",
    items = items,
    format = "text",
    layout = { preset = "select" },
    on_change = function(_, item)
      if item then M.set(item.id, { preview = true }) end
    end,
    confirm = function(picker, item)
      confirmed = true
      picker:close()
      if item then
        M.set(item.id)
        vim.notify("Theme: " .. item.text)
      end
    end,
    on_close = function()
      if not confirmed then vim.schedule(function() M.set(before) end) end
    end,
  })
end

function M.complete()
  local names = { FOLLOW }
  for _, t in ipairs(M.themes()) do table.insert(names, t.id) end
  return names
end

return M
